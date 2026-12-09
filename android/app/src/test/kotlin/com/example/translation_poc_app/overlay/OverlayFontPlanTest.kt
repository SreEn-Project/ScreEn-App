package com.example.translation_poc_app.overlay

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class OverlayFontPlanTest {

    @Test
    fun `비슷한 줄 높이는 같은 크기로 모인다`() {
        val sizes = OverlayFontPlan.targetSizes(listOf(40f, 42f, 38f, 41f), 10f, 100f)
        assertTrue(sizes.max() - sizes.min() <= sizes.max() * 0.2f)
    }

    @Test
    fun `기준에서 크게 벗어난 줄 높이는 허용 범위로 자른다`() {
        val sizes = OverlayFontPlan.targetSizes(listOf(40f, 40f, 40f, 200f, 5f), 1f, 1000f)
        val base = 40f * OverlayFontPlan.FONT_PER_LINE_HEIGHT
        assertEquals(base * OverlayFontPlan.MAX_RATIO, sizes[3], 0.01f)
        assertEquals(base * OverlayFontPlan.MIN_RATIO, sizes[4], 0.01f)
    }

    @Test
    fun `줄 높이를 모르는 항목은 기준을 따르고 절대 상하한을 지킨다`() {
        val sizes = OverlayFontPlan.targetSizes(listOf(50f, null, 50f), 10f, 30f)
        assertEquals(30f, sizes[0], 0.01f)
        assertEquals(sizes[0], sizes[1], 0.01f)
    }

    @Test
    fun `아무 것도 모르면 최소 크기`() {
        assertEquals(listOf(12f), OverlayFontPlan.targetSizes(listOf(null), 12f, 40f))
    }
}

class OverlayGrowLimitsTest {
    private fun box(l: Float, t: Float, r: Float, b: Float) = floatArrayOf(l, t, r, b)

    @org.junit.Test
    fun `아래에 가로로 겹치는 막이 있으면 그 위까지만 늘린다`() {
        val limits = OverlayFontPlan.growLimits(listOf(box(0f, 0f, 100f, 40f), box(10f, 60f, 90f, 100f)), 1000f, 4f)
        org.junit.Assert.assertEquals(56f, limits[0], 0.01f)
        org.junit.Assert.assertEquals(1000f, limits[1], 0.01f)
    }

    @org.junit.Test
    fun `옆에 있는 막은 한계에 영향이 없다`() {
        val limits = OverlayFontPlan.growLimits(listOf(box(0f, 0f, 100f, 40f), box(200f, 60f, 300f, 100f)), 1000f, 4f)
        org.junit.Assert.assertEquals(1000f, limits[0], 0.01f)
    }
}

class OverlayAlignTest {
    @org.junit.Test
    fun `짧은 한 줄만 가운데 정렬`() {
        org.junit.Assert.assertTrue(OverlayFontPlan.centered(1, 0.2f))
        org.junit.Assert.assertTrue(!OverlayFontPlan.centered(1, 0.8f))
        org.junit.Assert.assertTrue(!OverlayFontPlan.centered(3, 0.2f))
    }
}
