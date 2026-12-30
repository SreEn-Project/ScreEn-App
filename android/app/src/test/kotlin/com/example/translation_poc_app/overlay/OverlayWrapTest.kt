package com.example.translation_poc_app.overlay

import org.junit.Assert.assertEquals
import org.junit.Test

/** 낱말 단위 줄바꿈 (Q16). 글자 하나의 폭은 10. */
class OverlayWrapTest {

    private fun wrap(text: String, width: Float) = wrapWords(text, FloatArray(text.length + 1) { it * 10f }, width)

    @Test
    fun `낱말 중간이 아니라 띄어쓰기에서 줄을 바꾼다`() {
        assertEquals(WrappedText("창이 곧\n닫힙니다", false), wrap("창이 곧 닫힙니다", 70f))
        assertEquals(WrappedText("창이 곧 닫힙니다", false), wrap("창이 곧 닫힙니다", 90f))
    }

    @Test
    fun `폭보다 긴 낱말만 중간에서 나누고 뒤 낱말은 이어 쓴다`() {
        assertEquals(WrappedText("앱\n개인정보\n보호 끝", true), wrap("앱 개인정보보호 끝", 40f))
        assertEquals(WrappedText("가\n나", true), wrap("가나", 5f))
    }

    @Test
    fun `이미 있던 줄바꿈은 남긴다`() = assertEquals(WrappedText("하나\n둘 셋", false), wrap("하나\n둘 셋", 60f))

    @Test
    fun `대리 쌍은 가르지 않는다`() = assertEquals(WrappedText("가\n😀\n😀", true), wrap("가😀😀", 20f))

    @Test
    fun `한글이 없는 글은 그대로 둔다`() {
        assertEquals(WrappedText("設定を閉じます", false), wrap("設定を閉じます", 30f))
        assertEquals(WrappedText("Close the window", false), wrap("Close the window", 50f))
    }
}
