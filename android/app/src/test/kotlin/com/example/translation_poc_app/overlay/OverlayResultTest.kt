package com.example.translation_poc_app.overlay

import com.example.translation_poc_app.data.settings.NormalizedRegion
import com.example.translation_poc_app.ocr.OcrBlock
import com.example.translation_poc_app.ocr.OcrLine
import com.example.translation_poc_app.translate.BlockAction
import com.example.translation_poc_app.translate.BlockDecision
import com.example.translation_poc_app.translate.DetectedBlock
import com.example.translation_poc_app.translate.EngineId
import com.example.translation_poc_app.translate.EngineResult
import com.example.translation_poc_app.translate.ItemStatus
import com.example.translation_poc_app.translate.TranslatedItem
import com.example.translation_poc_app.translate.TranslationAssembler
import com.example.translation_poc_app.translate.TranslationOutcome
import com.example.translation_poc_app.translate.TranslationResult
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

/** 원문 위에 덮기 (NA-22): 자리 정보 전달과 막 상자 계산. */
class OverlayResultTest {

    private val region = NormalizedRegion(0.1f, 0.2f, 0.5f, 0.3f)

    private fun item(translated: String?, bounds: NormalizedRegion?) =
        TranslatedItem("원문", translated, "en", if (translated == null) ItemStatus.FAILED else ItemStatus.TRANSLATED, bounds)

    @Test
    fun `번역됐고 자리를 아는 항목만 막으로 그린다`() {
        val items = listOf(
            item("안녕", region),
            item("자리 없음", null),
            item(null, region),
            item("  ", region),
        )
        assertEquals(listOf(items[0]), overlayItems(items))
    }

    @Test
    fun `같은 자리에 겹쳐 읽힌 항목은 하나만 그린다`() {
        val a = TranslatedItem("Octopuses", "문어", "en", bounds = region)
        val b = TranslatedItem("Octopuses g", "문어 g", "en", bounds = region)
        val other = TranslatedItem("다른 줄", "다른 줄", "en", bounds = NormalizedRegion(0.5f, 0.5f, 0.9f, 0.6f))
        // 더 긴 원문을 남기고 순서는 처음 등장한 자리를 지킨다.
        assertEquals(listOf(b, other), overlayItems(listOf(a, other, b)))
    }

    @Test
    fun `세로쓰기 열을 가로질러 잘못 읽은 글은 그리지 않는다`() {
        fun at(text: String, l: Float, t: Float, r: Float, b: Float, vertical: Boolean) =
            TranslatedItem(text, text, "ja", bounds = NormalizedRegion(l / 1080, t / 2424, r / 1080, b / 2424), vertical = vertical)
        // 자료 ja_body-b에서 읽힌 자리
        val columns = listOf(at("一", 559f, 326f, 609f, 1067f, true), at("二", 377f, 328f, 433f, 839f, true), at("三", 468f, 335f, 520f, 1038f, true))
        val cross = at("熱い朝", 384f, 327f, 606f, 374f, false)
        val below = at("本文", 103f, 1174f, 973f, 1275f, false)
        assertEquals(columns + below, overlayItems(columns + cross + below))
    }

    @Test
    fun `바탕색만 다르면 같은 항목이다`() {
        // 자동 번역은 items가 같으면 다시 그리거나 기록하지 않는다 (OverlayController.autoTranslateOnce).
        val a = TranslationOutcome.Translated(listOf(item("안녕", region)), EngineId.ML_KIT, "ko", 0, backgrounds = mapOf(region to 1))
        val b = a.copy(backgrounds = mapOf(region to 2))
        assertEquals(a.items, b.items)
    }

    @Test
    fun `조립 때 블록 자리를 항목에 붙인다`() {
        val block = OcrBlock("Hello", null, listOf(OcrLine("Hello", null, 1f)), "en")
        val outcome = TranslationAssembler.assemble(
            listOf(DetectedBlock(block, BlockDecision("en", BlockAction.TRANSLATE))),
            listOf(EngineResult.Ok(TranslationResult("안녕", "en", "ko", EngineId.ML_KIT))),
            EngineId.ML_KIT,
            "ko",
        ) { region } as TranslationOutcome.Translated
        assertEquals(region, outcome.items.single().bounds)
    }

    @Test
    fun `막 상자는 여백만큼 넓히고 화면 밖으로 나가지 않는다`() {
        val box = paddedBox(NormalizedRegion(0.1f, 0.2f, 0.5f, 0.3f), 1000f, 2000f, 4f)
        assertEquals(96f, box.left, 0.01f)
        assertEquals(396f, box.top, 0.01f)
        assertEquals(408f, box.width, 0.01f)
        assertEquals(208f, box.height, 0.01f)

        val edge = paddedBox(NormalizedRegion(0f, 0f, 1f, 1f), 1000f, 2000f, 4f)
        assertEquals(PxBox(0f, 0f, 1000f, 2000f), edge)
        assertTrue(paddedBox(NormalizedRegion(0.5f, 0.5f, 0.5f, 0.5f), 100f, 100f, 0f).width >= 1f)
    }
}
