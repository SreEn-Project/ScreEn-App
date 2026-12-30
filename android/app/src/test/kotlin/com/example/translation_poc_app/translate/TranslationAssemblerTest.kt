package com.example.translation_poc_app.translate

import com.example.translation_poc_app.ocr.Box
import com.example.translation_poc_app.ocr.OcrBlock
import com.example.translation_poc_app.ocr.OcrLine
import org.junit.Assert.assertEquals
import org.junit.Test

class TranslationAssemblerTest {

    private fun block(vararg lines: String) = OcrBlock(
        text = lines.joinToString("\n"),
        bounds = null,
        lines = lines.map { OcrLine(it, null, 1f) },
        language = "und",
    )

    private fun detected(action: BlockAction, language: String, vararg lines: String) =
        DetectedBlock(block(*lines), BlockDecision(language, action))

    private fun ok(text: String, source: String) =
        EngineResult.Ok(TranslationResult(text, source, "ko", EngineId.ML_KIT))

    @Test
    fun `줄을 한 문단으로 잇고 띄어쓰기 없는 언어는 붙인다`() {
        assertEquals("Hello world again", TranslationAssembler.sourceText(block("Hello world", " again "), "en"))
        assertEquals("今日は晴れです", TranslationAssembler.sourceText(block("今日は", "晴れです"), "ja"))
    }

    @Test
    fun `줄 끝 하이픈으로 잘린 낱말은 이어 붙인다`() {
        assertEquals("a translation here", TranslationAssembler.sourceText(block("a trans-", "lation here"), "en"))
        assertEquals("a - b", TranslationAssembler.sourceText(block("a -", "b"), "en"))
    }

    @Test
    fun `번역할 블록만 감지한 원문 언어로 요청한다`() {
        val requests = TranslationAssembler.requests(
            listOf(
                detected(BlockAction.TRANSLATE, "en", "Hello"),
                detected(BlockAction.SKIP_SAME_AS_TARGET, "ko", "안녕"),
                detected(BlockAction.UNSUPPORTED, "xx", "???"),
                detected(BlockAction.TRANSLATE, "ja", "こんにちは"),
            ),
            "ko",
        )
        assertEquals(
            listOf(TranslationRequest("Hello", "en", "ko"), TranslationRequest("こんにちは", "ja", "ko")),
            requests,
        )
    }

    @Test
    fun `번역문을 화면 순서대로 붙이고 미지원 · 실패 블록은 원문만`() {
        val outcome = TranslationAssembler.assemble(
            listOf(
                detected(BlockAction.TRANSLATE, "en", "Hello"),
                detected(BlockAction.UNSUPPORTED, "la", "Salve"),
                detected(BlockAction.SKIP_SAME_AS_TARGET, "ko", "안녕"),
                detected(BlockAction.UNKNOWN, "und", "123"),
                detected(BlockAction.TRANSLATE, "ja", "ありがとう"),
                detected(BlockAction.TRANSLATE, "fr", "Merci"),
            ),
            listOf(
                ok("안녕하세요", "en"),
                ok("고마워요", "ja"),
                EngineResult.Err(TranslationError.Unknown("x")),
            ),
            EngineId.ML_KIT,
            "ko",
        )
        assertEquals(
            TranslationOutcome.Translated(
                items = listOf(
                    TranslatedItem("Hello", "안녕하세요", "en"),
                    TranslatedItem("Salve", null, "la", ItemStatus.UNSUPPORTED),
                    TranslatedItem("ありがとう", "고마워요", "ja"),
                    TranslatedItem("Merci", null, "fr", ItemStatus.FAILED),
                ),
                engine = EngineId.ML_KIT,
                targetLanguage = "ko",
                skipped = 1,
            ),
            outcome,
        )
    }

    @Test
    fun `모두 실패하면 엔진 이유로 실패, 미지원만이면 목록`() {
        val blocks = listOf(detected(BlockAction.TRANSLATE, "en", "Hello"), detected(BlockAction.TRANSLATE, "fr", "Salut"))
        assertEquals(
            TranslationOutcome.Failed("번역 실패", TranslationError.Network),
            TranslationAssembler.assemble(
                blocks,
                listOf(EngineResult.Err(TranslationError.Network), EngineResult.Err(TranslationError.Network)),
                EngineId.ML_KIT,
                "ko",
            ),
        )
        val unsupported = TranslationAssembler.assemble(
            blocks.take(1),
            listOf(EngineResult.Err(TranslationError.UnsupportedLanguage("en"))),
            EngineId.ML_KIT,
            "ko",
        )
        assertEquals(
            listOf(TranslatedItem("Hello", null, "en", ItemStatus.UNSUPPORTED)),
            (unsupported as TranslationOutcome.Translated).items,
        )
    }

    @Test
    fun `모두 대상 언어면 AlreadyInTarget, 알 수 없는 것뿐이면 NoText`() {
        assertEquals(
            TranslationOutcome.AlreadyInTarget("ko"),
            TranslationAssembler.assemble(
                listOf(detected(BlockAction.SKIP_SAME_AS_TARGET, "ko", "안녕"), detected(BlockAction.UNKNOWN, "und", "1")),
                emptyList(),
                EngineId.ML_KIT,
                "ko",
            ),
        )
        assertEquals(
            TranslationOutcome.NoText,
            TranslationAssembler.assemble(listOf(detected(BlockAction.UNKNOWN, "und", "1")), emptyList(), EngineId.ML_KIT, "ko"),
        )
    }

    @Test
    fun `엔진 결과 수가 다르면 실패`() {
        val outcome = TranslationAssembler.assemble(
            listOf(detected(BlockAction.TRANSLATE, "en", "Hello")),
            emptyList(),
            EngineId.ML_KIT,
            "ko",
        )
        assertEquals(TranslationOutcome.Failed("번역 결과 수가 맞지 않음 (1 → 0)"), outcome)
    }

    @Test
    fun `중간 결과는 끝난 블록만 화면 순서대로 담고 아직 없으면 null`() {
        val blocks = listOf(
            detected(BlockAction.TRANSLATE, "en", "Hello"),
            detected(BlockAction.SKIP_SAME_AS_TARGET, "ko", "안녕"),
            detected(BlockAction.TRANSLATE, "ja", "ありがとう"),
        )
        assertEquals(null, TranslationAssembler.assemblePartial(blocks, listOf(null, null), EngineId.ML_KIT, "ko"))
        val partial = TranslationAssembler.assemblePartial(blocks, listOf(null, ok("고마워", "ja")), EngineId.ML_KIT, "ko")!!
        assertEquals(listOf("ありがとう"), partial.items.map { it.original })
        assertEquals(1, partial.skipped)
    }

    @Test
    fun `세로쓰기는 세 글자 이상이면서 긴 줄이 과반일 때`() {
        assertEquals(true, isVertical(listOf(Box(651, 332, 697, 1064) to 15)))
        // 한 글자 "l"은 폭보다 길어도 세로쓰기가 아니다
        assertEquals(false, isVertical(listOf(Box(0, 0, 10, 40) to 1)))
        assertEquals(false, isVertical(listOf(Box(103, 1174, 973, 1212) to 21)))
        assertEquals(false, isVertical(emptyList()))
    }

    @Test
    fun `한 줄이 두 조각으로 읽혀도 한 줄로 센다`() {
        val rows = visualLines(listOf(Box(500, 102, 900, 140), Box(100, 100, 480, 141), Box(100, 163, 600, 200)), vertical = false)
        assertEquals(listOf(Box(100, 100, 900, 141), Box(100, 163, 600, 200)), rows)
        assertEquals(2, visualLines(listOf(Box(651, 332, 697, 1064), Box(559, 326, 609, 1067)), vertical = true).size)
    }

    @Test
    fun `가운데 정렬은 가운데가 맞고 왼쪽이 어긋난 여러 줄`() {
        // 자료 ja_body-b의 가운데 정렬 문단
        assertEquals(true, isCentered(listOf(Box(103, 1174, 973, 1212), Box(148, 1237, 907, 1275))))
        assertEquals(false, isCentered(listOf(Box(44, 1174, 973, 1212), Box(44, 1237, 500, 1275))))
        assertEquals(false, isCentered(listOf(Box(44, 1174, 973, 1212), Box(44, 1237, 975, 1275))))
        assertEquals(false, isCentered(listOf(Box(44, 1174, 973, 1212))))
    }
}
