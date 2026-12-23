package com.example.translation_poc_app.ocr

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertSame
import org.junit.Test

class OcrSecondOpinionTest {

    private fun line(text: String, confidence: Float = 0.7f) = OcrLine(text, null, confidence)

    @Test
    fun `점수가 높고 글자가 다를 때만 바꾼다`() {
        assertEquals("搜索结果", OcrSecondOpinion.choose(line("搜素结果"), "搜索结果", 0.98f)?.text)
        assertNull(OcrSecondOpinion.choose(line("搜素结果"), "搜索结果", 0.85f))
        assertNull(OcrSecondOpinion.choose(line("알림 받기"), "알림받기", 0.99f))
        assertNull(OcrSecondOpinion.choose(line("번역 기록"), "", 0.99f))
    }

    @Test
    fun `길이가 크게 다르면 바꾸지 않는다`() {
        assertNull(OcrSecondOpinion.choose(line("OK"), "OK Cancel Settings", 0.99f))
        assertNull(OcrSecondOpinion.choose(line("The film received reviews"), "The", 0.99f))
    }

    @Test
    fun `빠뜨린 띄어쓰기를 원래 자리에 넣는다`() {
        assertEquals("비밀번호 변경", OcrSecondOpinion.withSpacesOf("1일번호 변경", "비밀번호변경"))
        assertEquals("설정을 저장했습니다", OcrSecondOpinion.withSpacesOf("설정을 저강했습니다", "설정을저장했습니다"))
        assertEquals("The film received excellent reviews", OcrSecondOpinion.withSpacesOf("The Cila received excellent reviews", "The filmreceived excellent reviews"))
        assertEquals("an adult", OcrSecondOpinion.withSpacesOf("an aduit", "an adult"))
    }

    @Test
    fun `글자마다 떨어져 읽힌 줄의 띄어쓰기는 옮기지 않는다`() {
        assertEquals("The committee", OcrSecondOpinion.withSpacesOf("The co m m i tte e", "The committee"))
    }

    @Test
    fun `바꾼 줄만 블록에 끼운다`() {
        val a = line("flled")
        val b = line("bottle")
        val other = OcrBlock("ok", null, listOf(line("ok")), "en")
        val out = OcrSecondOpinion.apply(listOf(OcrBlock("flled\nbottle", null, listOf(a, b), "en"), other), mapOf(a to line("filled", 0.99f)))
        assertEquals("filled\nbottle", out[0].text)
        assertSame(other, out[1])
    }
}
