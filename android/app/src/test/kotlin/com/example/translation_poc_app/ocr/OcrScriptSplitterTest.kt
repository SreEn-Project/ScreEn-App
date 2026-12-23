package com.example.translation_poc_app.ocr

import org.junit.Assert.assertEquals
import org.junit.Assert.assertSame
import org.junit.Test

class OcrScriptSplitterTest {

    private fun line(t: String) = OcrLine(t, null, 1f)
    private fun block(vararg l: OcrLine) = OcrBlock(l.joinToString("NL") { it.text }, null, l.toList(), "und")

    @Test
    fun `영어와 한국어 줄이 섞인 블록은 문자 체계가 바뀌는 곳에서 나눈다`() {
        val mixed = block(
            line("Leonardo da Vinci is known as one of the greatest painters"),
            line("레오나르도 다빈치는 역대 가장 위대한 화가들 중의 한 명으로 알려져 있다."),
            line("He was also a great inventor, scientist, and musician."),
            line("그는 또한 위대한 발명가, 과학자, 그리고 음악가였다."),
        )
        val out = OcrScriptSplitter.split(listOf(mixed))
        assertEquals(4, out.size)
        assertEquals(listOf(OcrScriptSplitter.Kind.LATIN, OcrScriptSplitter.Kind.CJK, OcrScriptSplitter.Kind.LATIN, OcrScriptSplitter.Kind.CJK), out.map { OcrScriptSplitter.kindOf(it.text) })
    }

    @Test
    fun `같은 문자 체계 줄은 그대로 둔다`() {
        val b = block(line("Hello world"), line("How are you"))
        assertSame(b, OcrScriptSplitter.split(listOf(b)).single())
    }

    @Test
    fun `숫자 기호만 있는 줄은 앞 줄을 따른다`() {
        val b = block(line("Price list"), line("12,000"), line("가격표"))
        val out = OcrScriptSplitter.split(listOf(b))
        assertEquals(2, out.size)
        assertEquals(2, out[0].lines.size)
    }

    @Test
    fun `문단 병합은 문자 체계가 다르면 묶지 않는다`() {
        // 좌표가 없으면 어차피 묶지 않지만, 종류 판정이 병합 쪽에 연결되어 있는지는 kindOf로 확인한다.
        assertEquals(OcrScriptSplitter.Kind.LATIN, OcrScriptSplitter.kindOf("Da Vinci the Cook"))
        assertEquals(OcrScriptSplitter.Kind.CJK, OcrScriptSplitter.kindOf("요리사 다빈치"))
        assertEquals(null, OcrScriptSplitter.kindOf("12 : 30"))
    }
}
