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
    fun `항목마다 자기 원문 줄 높이를 따르고 큰 글은 비율을 줄인다`() {
        val sizes = OverlayFontPlan.targetSizes(listOf(20f, 28f, 100f), 1f, 1000f)
        assertEquals(20f, sizes[0], 0.01f)
        assertEquals(28f, sizes[1], 0.01f)
        // 70px 이상은 0.8배
        assertEquals(80f, sizes[2], 0.01f)
    }

    @Test
    fun `줄 높이가 30에서 70 사이면 비율이 직선으로 줄어든다`() {
        assertEquals(1.0f, OverlayFontPlan.ratioFor(30f), 0.001f)
        assertEquals(0.9f, OverlayFontPlan.ratioFor(50f), 0.001f)
        assertEquals(0.8f, OverlayFontPlan.ratioFor(70f), 0.001f)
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
    fun `넓히는 한계는 같은 단의 오른쪽 끝을 넘지 않는다`() {
        val boxes = listOf(box(100f, 0f, 300f, 40f), box(102f, 60f, 400f, 100f))
        // 단의 가장 오른쪽은 400이지만 원래 너비의 1.5배(=400)와 이웃 한계(1000) 중 작은 400.
        org.junit.Assert.assertEquals(400f, OverlayFontPlan.columnLimitRight(boxes, 0, 10f, 1000f), 0.01f)
    }

    @org.junit.Test
    fun `같은 단이 없으면 원래 너비의 1점5배까지만 넓힌다`() {
        val boxes = listOf(box(100f, 0f, 200f, 40f))
        org.junit.Assert.assertEquals(250f, OverlayFontPlan.columnLimitRight(boxes, 0, 10f, 1000f), 0.01f)
    }

    @org.junit.Test
    fun `세로로 파고든 두 영역은 겹친 구간 가운데에서 자른다`() {
        val out = OverlayFontPlan.resolveOverlaps(listOf(box(0f, 0f, 100f, 50f), box(0f, 40f, 100f, 90f)))
        org.junit.Assert.assertEquals(45f, out[0]!![3], 0.01f)
        org.junit.Assert.assertEquals(45f, out[1]!![1], 0.01f)
    }

    @org.junit.Test
    fun `가로로 거의 안 겹치면 자르지 않는다`() {
        val out = OverlayFontPlan.resolveOverlaps(listOf(box(0f, 0f, 100f, 50f), box(90f, 40f, 190f, 90f)))
        org.junit.Assert.assertEquals(50f, out[0]!![3], 0.01f)
        org.junit.Assert.assertEquals(40f, out[1]!![1], 0.01f)
    }

    @org.junit.Test
    fun `이웃과 간격이 좁으면 위 아래 여백을 간격의 절반으로 줄인다`() {
        val pads = OverlayFontPlan.verticalPads(listOf(box(0f, 0f, 100f, 40f), box(0f, 44f, 100f, 80f)), 0, 9f)
        org.junit.Assert.assertEquals(9f, pads.first, 0.01f)
        org.junit.Assert.assertEquals(2f, pads.second, 0.01f)
    }

    @org.junit.Test
    fun `오른쪽에 다른 막이 없으면 화면 끝까지 넓힐 수 있다`() {
        val limits = OverlayFontPlan.growLimitsRight(listOf(box(0f, 0f, 100f, 40f), box(0f, 200f, 100f, 240f)), 1000f, 4f)
        org.junit.Assert.assertEquals(1000f, limits[0], 0.01f)
    }

    @org.junit.Test
    fun `같은 줄 오른쪽에 막이 있으면 그 앞까지만 넓힌다`() {
        val limits = OverlayFontPlan.growLimitsRight(listOf(box(0f, 0f, 100f, 40f), box(300f, 5f, 400f, 45f)), 1000f, 4f)
        org.junit.Assert.assertEquals(296f, limits[0], 0.01f)
        // 오른쪽 막은 더 오른쪽에 아무것도 없으니 끝까지
        org.junit.Assert.assertEquals(1000f, limits[1], 0.01f)
    }

    @org.junit.Test
    fun `세로로 거의 안 겹치는 막은 가로막지 않는다`() {
        val limits = OverlayFontPlan.growLimitsRight(listOf(box(0f, 0f, 100f, 40f), box(300f, 38f, 400f, 78f)), 1000f, 4f)
        org.junit.Assert.assertEquals(1000f, limits[0], 0.01f)
    }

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
