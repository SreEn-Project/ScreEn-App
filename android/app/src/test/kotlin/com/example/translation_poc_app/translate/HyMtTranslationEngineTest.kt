package com.example.translation_poc_app.translate

import kotlinx.coroutines.test.runTest
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class HyMtTranslationEngineTest {

    private class FakeRuntime(var ready: Boolean = true, var reply: String = "Hello", var fail: Exception? = null) : HyMtRuntime {
        val prompts = mutableListOf<String>()
        override fun isModelReady() = ready
        override suspend fun generate(prompt: String, maxTokens: Int): String {
            prompts += prompt
            fail?.let { throw it }
            return reply
        }
        override fun unload() = Unit
    }

    private fun req(text: String = "안녕", source: String = "ko", target: String = "en") =
        TranslationRequest(text, source, target)

    @Test
    fun `한국어를 영어로 번역하고 프롬프트는 측정에 쓴 형식이다`() = runTest {
        val rt = FakeRuntime(reply = "Would you like to save the changes? [end of text]")
        val r = HyMtTranslationEngine(rt).translate(req("변경 사항을 저장하시겠습니까?"))
        assertEquals("Would you like to save the changes?", (r as EngineResult.Ok).value.text)
        assertEquals(EngineId.HYMT, r.value.engine)
        assertEquals(
            "<｜hy_begin▁of▁sentence｜><｜hy_User｜>Translate the following text into English.\n" +
                "Output only the translation without any additional explanation.\n\n변경 사항을 저장하시겠습니까?<｜hy_Assistant｜>",
            rt.prompts.single(),
        )
    }

    @Test
    fun `일본어 대상도 된다`() = runTest {
        val rt = FakeRuntime(reply = "変更内容を保存しますか？")
        val r = HyMtTranslationEngine(rt).translate(req(target = "ja"))
        assertTrue(rt.prompts.single().contains("into Japanese."))
        assertEquals("変更内容を保存しますか？", (r as EngineResult.Ok).value.text)
    }

    @Test
    fun `지원하지 않는 언어는 모델을 부르지 않고 UnsupportedLanguage`() = runTest {
        val rt = FakeRuntime()
        val engine = HyMtTranslationEngine(rt)
        assertEquals(EngineResult.Err(TranslationError.UnsupportedLanguage("fr")), engine.translate(req(target = "fr")))
        assertEquals(EngineResult.Err(TranslationError.UnsupportedLanguage("en")), engine.translate(req(source = "en", target = "ko")))
        assertTrue(rt.prompts.isEmpty())
    }

    @Test
    fun `모델이 없으면 ModelNotDownloaded`() = runTest {
        val r = HyMtTranslationEngine(FakeRuntime(ready = false)).translate(req())
        assertEquals(EngineResult.Err(TranslationError.ModelNotDownloaded(listOf("hymt3-1.8b"))), r)
    }

    @Test
    fun `실행 실패는 Unavailable이라 ML Kit으로 넘어간다`() = runTest {
        val r = HyMtTranslationEngine(FakeRuntime(fail = HyMtException("모델 읽기 실패(1)"))).translate(req())
        assertEquals(EngineResult.Err(TranslationError.Unavailable("모델 읽기 실패(1)")), r)
    }

    @Test
    fun `빈 응답은 실패로 본다`() = runTest {
        val r = HyMtTranslationEngine(FakeRuntime(reply = "  [end of text]")).translate(req())
        assertTrue(r is EngineResult.Err)
    }
}

class HyMtFallbackTest {
    private class Rt(val ready: Boolean) : HyMtRuntime {
        override fun isModelReady() = ready
        override suspend fun generate(prompt: String, maxTokens: Int) = "AI"
        override fun unload() = Unit
    }

    private class Fake(override val id: EngineId) : TranslationEngine {
        override fun supports(language: String) = true
        override suspend fun translate(request: TranslationRequest) =
            EngineResult.Ok(TranslationResult("MLKIT", request.source, request.target, id))
        override suspend fun isLanguageAvailable(language: String) = EngineResult.Ok(true)
        override suspend fun downloadLanguage(language: String, policy: ModelDownloadPolicy) = EngineResult.Ok(Unit)
        override suspend fun deleteLanguage(language: String) = EngineResult.Ok(Unit)
        override fun close() = Unit
    }

    @Test
    fun `모델이 없거나 지원 밖 언어면 ML Kit으로 대체된다`() = kotlinx.coroutines.test.runTest {
        val mlKit = Fake(EngineId.ML_KIT)
        val noModel = FallbackTranslationEngine(HyMtTranslationEngine(Rt(false)), mlKit)
        val r1 = noModel.translate(TranslationRequest("안녕", "ko", "en")) as EngineResult.Ok
        assertEquals(EngineId.ML_KIT, r1.value.engine)

        val ready = FallbackTranslationEngine(HyMtTranslationEngine(Rt(true)), mlKit)
        val r2 = ready.translate(TranslationRequest("안녕", "ko", "fr")) as EngineResult.Ok
        assertEquals(EngineId.ML_KIT, r2.value.engine)
        val r3 = ready.translate(TranslationRequest("안녕", "ko", "en")) as EngineResult.Ok
        assertEquals(EngineId.HYMT, r3.value.engine)
    }
}
