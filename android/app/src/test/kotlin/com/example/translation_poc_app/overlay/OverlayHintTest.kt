package com.example.translation_poc_app.overlay

import org.junit.Assert.assertEquals
import org.junit.Test

class OverlayHintTest {
    private val w = 1080f
    private val h = 2400f

    private fun spot(vararg boxes: FloatArray) = OverlayHint.spot(
        boxes.toList(), w, h, pillWidth = 600f, pillHeight = 90f, bottomInset = 120f, topInset = 80f, margin = 70f,
    )

    @Test fun `아래가 비어 있으면 아래`() {
        assertEquals(HintSpot.BOTTOM, spot(floatArrayOf(100f, 300f, 900f, 400f)))
    }

    @Test fun `대사가 아래에 있으면 위로 옮긴다`() {
        assertEquals(HintSpot.TOP, spot(floatArrayOf(60f, 2100f, 1000f, 2300f)))
    }

    @Test fun `위아래 모두 막혀 있으면 숨긴다`() {
        assertEquals(HintSpot.HIDDEN, spot(floatArrayOf(60f, 2100f, 1000f, 2300f), floatArrayOf(60f, 100f, 1000f, 200f)))
    }

    @Test fun `띠 옆(가로로 비껴간) 막은 가리지 않는다`() {
        assertEquals(HintSpot.BOTTOM, spot(floatArrayOf(0f, 2100f, 100f, 2300f)))
    }

    @Test fun `번역 상자가 없으면 아래`() {
        assertEquals(HintSpot.BOTTOM, OverlayHint.spot(listOf(null), w, h, 600f, 90f, 120f, 80f, 70f))
    }
}
