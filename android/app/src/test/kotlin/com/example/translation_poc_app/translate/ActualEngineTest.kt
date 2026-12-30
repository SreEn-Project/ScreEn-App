package com.example.translation_poc_app.translate

import com.example.translation_poc_app.capture.CaptureResult
import com.example.translation_poc_app.data.history.HistoryRepository
import com.example.translation_poc_app.data.settings.AiTone
import com.example.translation_poc_app.data.settings.Settings
import com.example.translation_poc_app.ocr.OcrBlock
import com.example.translation_poc_app.ocr.OcrLine
import kotlinx.coroutines.test.runTest
import org.junit.Assert.assertEquals
import org.junit.Test

/** AI를 켰어도 ML Kit이 번역했으면 결과 · 기록 · 캐시에 ML Kit으로 남는다 (NA-27, Q07). */
class ActualEngineTest {
    private class Runtime(var reply: String = "AI", var fail: Boolean = false) : HyMtRuntime {
        var calls = 0
        var model = "1"
        override fun isModelReady() = true
        override fun modelStamp() = model
        override suspend fun generate(prompt: String, maxTokens: Int): String {
            calls++
            if (fail) throw HyMtException("일시 실패")
            return reply
        }
        override fun unload() = Unit
    }

    private class MlKit : TranslationEngine {
        var calls = 0
        override val id = EngineId.ML_KIT
        override fun supports(language: String) = true
        override suspend fun translate(request: TranslationRequest): EngineResult<TranslationResult> {
            calls++
            return EngineResult.Ok(TranslationResult("ML", request.source, request.target, id))
        }
        override suspend fun isLanguageAvailable(language: String) = EngineResult.Ok(true)
        override suspend fun downloadLanguage(language: String, policy: ModelDownloadPolicy) = EngineResult.Ok(Unit)
        override suspend fun deleteLanguage(language: String) = EngineResult.Ok(Unit)
        override fun close() = Unit
    }

    private val runtime = Runtime()
    private val mlKit = MlKit()
    private val engine = FallbackTranslationEngine(HyMtTranslationEngine(runtime), mlKit)
    private val pipeline = TranslationPipeline(
        capture = { CaptureResult.Failed("unused") },
        recognize = { _, _, _, _, _ -> error("unused") },
        detect = { _, _ -> error("unused") },
        engineFor = { error("unused") },
        settings = { Settings() },
    )
    private val style = AiStyle(AiTone.entries.first { it != AiTone.STANDARD })
    private val english = TranslationRequest("Hello", "en", "ko", style)
    private val korean = TranslationRequest("안녕", "ko", "en", style)

    private suspend fun translate(engine: TranslationEngine, request: TranslationRequest): Pair<EngineId, Int> {
        var hits = 0
        val result = pipeline.translateAll(engine, listOf(request)) { hits++ }.single()
        return (result as EngineResult.Ok).value.engine to hits
    }

    private fun detected(request: TranslationRequest) = DetectedBlock(
        OcrBlock(request.text, null, listOf(OcrLine(request.text, null, 1f)), "und"),
        BlockDecision(request.source, BlockAction.TRANSLATE),
    )

    @Test
    fun `항목과 기록에 실제로 번역한 엔진이 남는다`() = runTest {
        val requests = listOf(english, korean)
        val results = pipeline.translateAll(engine, requests) {}
        val mixed = TranslationAssembler.assemble(requests.map(::detected), results, engine.id, "en") as TranslationOutcome.Translated
        assertEquals(listOf(EngineId.ML_KIT, EngineId.HYMT), mixed.items.map { it.engine })
        assertEquals(listOf("ML_KIT", "HYMT"), HistoryRepository.recordsOf(mixed, now = 0).map { it.engine })

        val only = TranslationAssembler.assemble(listOf(detected(english)), results.take(1), engine.id, "ko") as TranslationOutcome.Translated
        assertEquals(EngineId.ML_KIT, only.engine)
    }

    @Test
    fun `엔진만 다르면 같은 결과로 본다`() {
        fun items(id: EngineId) = (TranslationAssembler.assemble(
            listOf(detected(english)), listOf(EngineResult.Ok(TranslationResult("x", "en", "ko", id))), id, "ko",
        ) as TranslationOutcome.Translated).items
        assertEquals(items(EngineId.ML_KIT), items(EngineId.HYMT))
    }

    @Test
    fun `AI가 못 하는 언어쌍은 ML Kit 캐시를 같이 쓴다`() = runTest {
        // 미리 보기나 AI를 끈 때의 ML Kit 번역 (말투 없음)
        translate(mlKit, english.copy(style = AiStyle.NONE))
        assertEquals(EngineId.ML_KIT to 1, translate(engine, english))
        assertEquals(1, mlKit.calls)
        assertEquals(0, runtime.calls)
    }

    @Test
    fun `AI가 잠깐 실패해 ML Kit이 대신한 글은 다음에 AI로 다시 번역한다`() = runTest {
        runtime.fail = true
        assertEquals(EngineId.ML_KIT to 0, translate(engine, korean))
        assertEquals(EngineId.ML_KIT to 1, translate(mlKit, korean.copy(style = AiStyle.NONE)))
        runtime.fail = false
        assertEquals(EngineId.HYMT to 0, translate(engine, korean))
        assertEquals(EngineId.HYMT to 1, translate(engine, korean))
        assertEquals(2, runtime.calls)
    }

    @Test
    fun `AI가 빈 답을 준 글은 다시 묻지 않는다`() = runTest {
        runtime.reply = " "
        assertEquals(EngineId.ML_KIT to 0, translate(engine, korean))
        assertEquals(EngineId.ML_KIT, translate(engine, korean).first)
        assertEquals(1, runtime.calls)

        // 모델을 바꾸면 전의 빈 답을 잊는다.
        runtime.model = "2"
        runtime.reply = "AI"
        assertEquals(EngineId.HYMT to 0, translate(engine, korean))
    }
}
