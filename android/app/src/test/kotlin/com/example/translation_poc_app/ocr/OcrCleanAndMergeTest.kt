package com.example.translation_poc_app.ocr

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

private fun line(text: String, confidence: Float = 1f) = OcrLine(text, null, confidence)
private fun block(vararg lines: OcrLine) = OcrBlock(lines.joinToString("\n") { it.text }, null, lines.toList(), "und")

class OcrCleanAndMergeTest {

    @Test
    fun `글자 없는 줄은 잡음으로 버리고 줄이 안 남은 블록도 버린다`() {
        val cleaned = OcrCleaner.clean(
            listOf(block(line("Hello  world"), line("• • •"), line("12:30")), block(line("|||"))),
        )
        assertEquals(1, cleaned.size)
        assertEquals("Hello world", cleaned[0].text)
        assertEquals(1, cleaned[0].lines.size)
    }

    @Test
    fun `잡음이 없으면 블록을 그대로 둔다`() {
        val b = block(line("안녕하세요"))
        assertTrue(OcrCleaner.clean(listOf(b))[0] === b)
    }

    private val a = Box(100, 100, 600, 160)

    @Test
    fun `바로 아래 이어지는 문장 중간 블록은 묶는다`() {
        assertTrue(OcrBlockMerger.continues(a, 30, "this is the start of", Box(100, 175, 580, 235), 30, "a long paragraph"))
    }

    @Test
    fun `단어 하나뿐인 줄끼리는 단어표 행이라 묶지 않는다`() {
        assertFalse(OcrBlockMerger.continues(Box(100, 100, 220, 122), 22, "afraid", Box(100, 137, 260, 159), 22, "afternoon"))
        // 앞 줄이 여러 단어면 문단 줄일 수 있으니 기존 규칙대로
        assertTrue(OcrBlockMerger.continues(a, 30, "this is the start of", Box(100, 175, 580, 235), 30, "paragraph"))
    }

    @Test
    fun `문장이 끝났거나 간격이 넓으면 묶지 않는다`() {
        assertFalse(OcrBlockMerger.continues(a, 30, "It ended.", Box(100, 175, 580, 235), 30, "Next"))
        assertFalse(OcrBlockMerger.continues(a, 30, "start of", Box(100, 260, 580, 320), 30, "far below"))
    }

    @Test
    fun `줄 간격이 넓은 본문도 왼쪽이 맞고 앞 줄이 충분히 길면 묶는다`() {
        // 줄 높이 17, 줄 피치 33 → 간격 16(약 0.94배)
        val top = Box(100, 100, 580, 117)
        assertTrue(OcrBlockMerger.continues(top, 17, "range of uses, including coffee logs,", Box(100, 133, 580, 150), 17, "fabrics for clothing and shoes"))
        // 앞 줄이 훨씬 짧으면(목록 항목 같은) 묶지 않는다
        assertFalse(OcrBlockMerger.continues(Box(100, 100, 200, 117), 17, "Settings", Box(100, 133, 580, 150), 17, "Notifications and more things"))
        // 왼쪽이 어긋나면 묶지 않는다
        assertFalse(OcrBlockMerger.continues(top, 17, "range of uses,", Box(130, 133, 580, 150), 17, "indented"))
    }

    @Test
    fun `다른 블록 영역 안에 거의 들어가는 블록은 그 블록의 일부로 본다`() {
        val paragraph = Box(100, 100, 580, 400)
        assertTrue(OcrBlockMerger.mostlyInside(Box(110, 200, 570, 220), paragraph))
        // 일부만 걸치면 아니다
        assertFalse(OcrBlockMerger.mostlyInside(Box(500, 380, 700, 420), paragraph))
        // 더 큰 쪽이 안에 들어가는 쪽이 될 수는 없다
        assertFalse(OcrBlockMerger.mostlyInside(paragraph, Box(110, 200, 570, 220)))
        // 겹치지 않으면 아니다
        assertFalse(OcrBlockMerger.mostlyInside(Box(100, 500, 300, 520), paragraph))
    }

    @Test
    fun `줄 간격 기준은 값이 3개 이상이고 비슷할 때만 구한다`() {
        assertEquals(0.94f, OcrBlockMerger.paragraphPitch(listOf(0.93f, 0.94f, 0.95f, 0.94f, 1.9f))!!, 0.001f)
        assertEquals(null, OcrBlockMerger.paragraphPitch(listOf(0.94f, 0.95f)))
        // 들쭉날쭉하면(목록) 믿지 않는다
        assertEquals(null, OcrBlockMerger.paragraphPitch(listOf(0.3f, 0.7f, 1.1f, 1.8f)))
        // 문단 사이의 큰 값(2배 초과)은 뺀다
        assertEquals(0.5f, OcrBlockMerger.paragraphPitch(listOf(0.5f, 0.5f, 0.5f, 3.0f))!!, 0.001f)
    }

    @Test
    fun `기준 줄 간격에 맞춘 한도를 넘는 간격은 끊긴다`() {
        val top = Box(100, 100, 580, 117)
        // 줄 높이 17, 간격 22(약 1.3배): 기본 한도(1.3)로는 묶이지만 기준 0.94 → 한도 1.18이면 끊긴다
        val far = Box(100, 139, 580, 156)
        assertTrue(OcrBlockMerger.continues(top, 17, "range of uses,", far, 17, "fabrics for"))
        assertFalse(OcrBlockMerger.continues(top, 17, "range of uses,", far, 17, "fabrics for", wideLimit = 1.18f))
    }

    @Test
    fun `글자 크기 · 왼쪽 정렬 · 단이 다르면 묶지 않는다`() {
        assertFalse(OcrBlockMerger.continues(a, 30, "title", Box(100, 175, 580, 235), 50, "body"))
        assertFalse(OcrBlockMerger.continues(a, 30, "left", Box(300, 175, 580, 235), 30, "indented"))
        assertFalse(OcrBlockMerger.continues(a, 30, "col", Box(700, 100, 900, 160), 30, "other column"))
    }

    @Test
    fun `좌표가 없는 블록은 묶지 않는다`() {
        val blocks = listOf(block(line("a b")), block(line("c d")))
        assertEquals(2, OcrBlockMerger.merge(blocks).size)
    }

    @Test
    fun `첫 인식기 결과가 짧거나 신뢰도 낮으면 믿지 않는다`() {
        assertFalse(OcrSelection.isTrusted(emptyList()))
        assertFalse(OcrSelection.isTrusted(listOf(block(line("짧음")))))
        assertFalse(OcrSelection.isTrusted(listOf(block(line("this line is long enough but unsure", 0.6f)))))
        assertTrue(OcrSelection.isTrusted(listOf(block(line("this line is long enough and sure", 0.95f)))))
    }

    @Test
    fun `자동 모드 나머지 인식기는 첫 인식기를 뺀 둘`() {
        assertEquals(setOf(Script.JAPANESE, Script.CHINESE), OcrSelection.remainingAuto(Script.KOREAN))
        assertEquals(setOf(Script.KOREAN, Script.CHINESE), OcrSelection.remainingAuto(Script.JAPANESE))
    }
}
