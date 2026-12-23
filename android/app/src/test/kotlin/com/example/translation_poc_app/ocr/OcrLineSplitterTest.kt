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
    fun `양쪽 정렬 문장처럼 낱말 간격이 고르게 넓으면 가르지 않는다`() {
        // 줄 높이 20, 간격 모두 28(1.4배): 고정 기준(1.2배)이면 쪼개졌을 줄
        val words = listOf(w("An", 0, 20), w("example", 48, 110), w("of", 138, 156), w("a", 184, 192), w("circular", 220, 280))
        assertEquals(1, OcrLineSplitter.split(words).size)
    }

    @Test
    fun `간격이 고르게 넓어도 훨씬 넓으면 가르고, 튀는 간격은 1점2배면 가른다`() {
        // 홈 화면 라벨 4개: 간격 모두 100(5배) → 항목으로 가른다
        val row = listOf(w("Chrome", 0, 60), w("Gallery", 160, 220), w("Camera", 320, 380), w("Maps", 480, 520))
        assertEquals(4, OcrLineSplitter.split(row).size)
        // 낱말 간격 6, 하나만 튀는 간격 30(1.5배) → 그 자리에서 가른다
        val outlier = listOf(w("Hello", 0, 50), w("big", 56, 80), w("world", 86, 130), w("Next", 160, 200), w("item", 206, 240))
        assertEquals(2, OcrLineSplitter.split(outlier).size)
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
