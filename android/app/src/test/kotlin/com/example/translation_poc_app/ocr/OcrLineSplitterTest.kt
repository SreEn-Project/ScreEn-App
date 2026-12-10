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

    @Test
    fun `영어와 한글 풀이는 문자 체계가 바뀌는 곳에서 가른다`() {
        val words = listOf(
            OcrWord("Jessica", Box(0, 0, 70, 21)),
            OcrWord("From", Box(76, 0, 120, 21)),
            OcrWord("USA", Box(126, 0, 160, 21)),
            OcrWord("미국에서", Box(168, 4, 220, 18)),
            OcrWord("제시카", Box(226, 4, 262, 18)),
        )
        val groups = OcrLineSplitter.split(words)
        assertEquals(2, groups.size)
        assertEquals(listOf("Jessica", "From", "USA"), groups[0].map { it.text })
    }

    @Test
    fun `한국어 문장 속 영어 낱말도 따로 가른다`() {
        val words = listOf(
            OcrWord("오늘", Box(0, 0, 30, 20)),
            OcrWord("iPhone을", Box(36, 0, 90, 20)),
            OcrWord("샀다", Box(96, 0, 126, 20)),
        )
        val groups = OcrLineSplitter.split(words)
        assertEquals(listOf("오늘"), groups[0].map { it.text })
        assertEquals(listOf("iPhone을"), groups[1].map { it.text })
        assertEquals(3, groups.size)
    }
}
