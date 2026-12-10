package com.example.translation_poc_app.ocr

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class OcrRescuePlanTest {

    private fun line(t: String, c: Float) = OcrLine(t, null, c)
    private fun block(vararg l: OcrLine) = OcrBlock(l.joinToString(" ") { it.text }, null, l.toList(), "en")

    @Test
    fun `높이를 모르는 줄은 다시 읽을 수 없다`() {
        val raw = listOf(block(line("Hello world", 0.4f)))
        assertEquals(0, OcrRescuePlan.candidates(raw) { false }.size)
    }

    @Test
    fun `확대 배율은 2에서 3배 사이`() {
        assertEquals(3f, OcrRescuePlan.upscaleFor(10), 0f)
        assertEquals(2f, OcrRescuePlan.upscaleFor(40), 0f)
        assertEquals(2.4f, OcrRescuePlan.upscaleFor(20), 0.01f)
    }

    @Test
    fun `다시 읽은 결과는 신뢰도가 충분히 오를 때만 살린다`() {
        val original = line("Hello", 0.4f)
        assertTrue(OcrRescuePlan.accept(original, line("Hello world", 0.8f)))
        assertFalse(OcrRescuePlan.accept(original, line("Hello world", 0.55f)))
        assertTrue(OcrRescuePlan.accept(line("Hello", 0.65f), line("Hello world", 0.62f)))
        assertTrue(OcrRescuePlan.trusted(line("Hello", 0.8f)))
        assertFalse(OcrRescuePlan.trusted(line("Hello", 0.6f)))
        assertFalse(OcrRescuePlan.accept(original, null))
        assertFalse(OcrRescuePlan.accept(line("Hello", 0.9f), line("Hello", 0.7f)))
        assertFalse(OcrRescuePlan.accept(original, line("12", 0.9f)))
    }
}
