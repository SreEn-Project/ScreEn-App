package com.example.translation_poc_app.capture

import com.example.translation_poc_app.data.settings.NormalizedRegion
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

/** 원문 둘레의 바탕색 (D-105). */
class BackgroundSampleTest {

    private val green = 0xFFC8F0D0.toInt()
    private val ink = 0xFF102030.toInt()
    private val text = NormalizedRegion(0.3f, 0.4f, 0.7f, 0.6f)

    private fun sample(color: (x: Int, y: Int) -> Int) = BackgroundSample(100, 100, IntArray(100 * 100) { color(it % 100, it / 100) })

    @Test
    fun `글자색이 아니라 둘레의 색을 준다`() {
        assertEquals(green, sample { x, y -> if (x in 30 until 70 && y in 40 until 60) ink else green }.around(text))
    }

    @Test
    fun `이웃 글자가 조금 걸쳐도 바탕색을 준다`() {
        assertEquals(green, sample { x, y -> if (x == 70 && y in 45..55) ink else green }.around(text))
    }

    @Test
    fun `둘레가 두 색에 걸치거나 서서히 변하면 null`() {
        assertNull(sample { x, _ -> if (x < 50) green else ink }.around(text))
        assertNull(sample { x, _ -> (0xFF shl 24) or (x * 2 shl 16) }.around(text))
    }

    @Test
    fun `화면 가장자리에 붙은 글은 화면 안쪽 둘레만 본다`() {
        assertEquals(green, sample { _, _ -> green }.around(NormalizedRegion(0f, 0f, 1f, 0.1f)))
        assertNull(sample { _, _ -> green }.around(NormalizedRegion(0f, 0f, 1f, 1f)))
    }
}
