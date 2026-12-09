package com.example.translation_poc_app.ocr

import org.junit.Assert.assertEquals
import org.junit.Test

class OcrLineSplitterTest {

    private fun w(t: String, l: Int, r: Int) = OcrWord(t, Box(l, 0, r, 20))

    @Test
    fun `보통 낱말 간격이면 한 줄 그대로`() {
        val groups = OcrLineSplitter.split(listOf(w("Hello", 0, 50), w("big", 56, 80), w("world", 86, 130)))
        assertEquals(1, groups.size)
    }

    @Test
    fun `크게 벌어진 낱말은 다른 항목으로 가른다`() {
        val groups = OcrLineSplitter.split(listOf(w("Camera", 0, 60), w("Photos", 160, 220), w("Maps", 330, 370)))
        assertEquals(listOf(listOf("Camera"), listOf("Photos"), listOf("Maps")), groups.map { g -> g.map { it.text } })
    }

    @Test
    fun `낱말 하나나 빈 목록`() {
        assertEquals(0, OcrLineSplitter.split(emptyList()).size)
        assertEquals(1, OcrLineSplitter.split(listOf(w("A", 0, 10))).size)
    }
}
