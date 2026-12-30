package com.example.translation_poc_app.overlay

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

/** 막 색과 글자색 (D-105). */
class OverlayMaskColorsTest {

    private val black = 0xFF000000.toInt()
    private val white = 0xFFFFFFFF.toInt()

    private fun rgb(r: Int, g: Int, b: Int) = black or (r shl 16) or (g shl 8) or b

    @Test
    fun `밝은 바탕에는 검은 글자, 어두운 바탕에는 흰 글자`() {
        assertEquals(MaskColors(white, black), MaskColors.of(white))
        assertEquals(MaskColors(rgb(200, 240, 208), black), MaskColors.of(rgb(200, 240, 208)))
        assertEquals(MaskColors(rgb(31, 42, 68), white), MaskColors.of(rgb(31, 42, 68)))
    }

    @Test
    fun `바탕이 고르지 않거나 명암비가 모자란 중간 밝기면 검은 막`() {
        assertEquals(MaskColors.DEFAULT, MaskColors.of(null))
        assertEquals(MaskColors.DEFAULT, MaskColors.of(rgb(118, 118, 118)))
    }

    @Test
    fun `명암비는 알려진 값과 맞는다`() {
        assertEquals(21f, MaskColors.contrast(black, white), 0.01f)
        // WCAG에서 흰 바탕의 최소 회색으로 알려진 #767676
        assertEquals(4.54f, MaskColors.contrast(rgb(0x76, 0x76, 0x76), white), 0.01f)
    }

    @Test
    fun `어떤 바탕색을 골라도 뒤에 무엇이 비치든 합쳐진 명암비가 4점5 이상이다`() {
        val steps = (0..255 step 51).toList()
        val colors = steps.flatMap { r -> steps.flatMap { g -> steps.map { b -> rgb(r, g, b) } } }
        for (background in colors) {
            val mask = MaskColors.of(background)
            for (behind in colors) {
                val seen = MaskColors.contrast(MaskColors.composite(mask.box, behind), MaskColors.composite(mask.text, behind))
                assertTrue("바탕 %08X 뒤 %08X: %.2f".format(background, behind, seen), seen >= 4.5f)
            }
        }
    }
}
