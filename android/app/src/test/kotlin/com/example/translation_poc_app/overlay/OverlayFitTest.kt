package com.example.translation_poc_app.overlay

import kotlin.math.ceil
import org.junit.Assert.assertEquals
import org.junit.Test

/** 번역문 상자 · 글자 크기 맞추기 (NA-22). 기대값은 fitText에서 분리하기 전 계산으로 뽑아 고정했다. */
class OverlayFitTest {

    private val box = PxBox(10f, 100f, 200f, 30f)

    /** 글자 하나가 정사각형이고 줄 높이가 1.1배인 가짜 측정. */
    private fun fit(chars: Int, growLimit: Float = 130f, growRight: Float = 210f) =
        fitBox(box, target = 24f, growLimit, growRight, hPad = 6f, vPad = 3f) { px, width ->
            val perLine = (width / px).toInt().coerceAtLeast(1)
            ceil((chars + perLine - 1) / perLine * px * 1.1f)
        }

    private fun check(expected: PxBox, fontPx: Float, actual: FittedBox) {
        assertEquals(expected, actual.box)
        assertEquals(fontPx, actual.fontPx, 0.001f)
    }

    @Test
    fun `들어가면 상자와 목표 크기를 그대로 둔다`() = check(box, 24f, fit(8))

    @Test
    fun `넓힐 곳이 없으면 글자를 80퍼센트까지 줄인다`() = check(box, 19.2f, fit(10))

    @Test
    fun `오른쪽이 비면 글자를 줄이기 전에 필요한 만큼만 넓힌다`() =
        check(box.copy(width = 294.2578f), 24f, fit(12, growRight = 400f))

    @Test
    fun `줄여도 안 되면 필요한 만큼 아래로 늘린다`() = check(box.copy(height = 67f), 19.2f, fit(30, growLimit = 300f))

    @Test
    fun `한계까지 늘려도 안 되면 글자를 더 줄인다`() = check(box.copy(height = 65f), 18.2f, fit(30, growLimit = 165f))

    @Test
    fun `어떻게 해도 안 들어가면 55퍼센트에서 멈춘다`() = check(box.copy(height = 50f), 13.2f, fit(200, growLimit = 150f))
}
