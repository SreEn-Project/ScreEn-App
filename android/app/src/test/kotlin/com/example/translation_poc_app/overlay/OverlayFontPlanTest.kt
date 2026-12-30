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
    fun `옆으로 살짝 겹치면 좌우로 나눠 덜 잃는다`() {
        val out = OverlayFontPlan.resolveOverlaps(listOf(box(0f, 0f, 100f, 50f), box(90f, 40f, 190f, 90f)))
        org.junit.Assert.assertArrayEquals(box(0f, 0f, 95f, 50f), out[0], 0.01f)
        org.junit.Assert.assertArrayEquals(box(95f, 40f, 190f, 90f), out[1], 0.01f)
    }

    @org.junit.Test
    fun `번역하지 않는 글자는 자르지 않고 막만 비켜 간다`() {
        // 두 줄짜리 막의 왼쪽 위에 번역하지 않는 조각이 걸쳤다: 아래를 버리지 않고 왼쪽만 내준다.
        val obstacle = box(87f, 1445f, 115f, 1486f)
        val out = OverlayFontPlan.resolveOverlaps(listOf(box(94f, 1445f, 903f, 1548f), obstacle), itemCount = 1)
        org.junit.Assert.assertArrayEquals(box(115f, 1445f, 903f, 1548f), out[0], 0.01f)
        org.junit.Assert.assertArrayEquals(obstacle, out[1], 0.01f)
    }

    @org.junit.Test
    fun `늘릴 수 있는 길이는 그 방향에서 가장 가까운 이웃까지`() {
        val rect = box(100f, 100f, 200f, 140f)
        val boxes = listOf(rect, box(300f, 120f, 400f, 160f), box(150f, 200f, 250f, 240f), box(0f, 0f, 90f, 90f))
        org.junit.Assert.assertEquals(100f, OverlayFontPlan.freeSpace(boxes, 0, rect, Side.RIGHT, 1000f), 0.01f)
        org.junit.Assert.assertEquals(60f, OverlayFontPlan.freeSpace(boxes, 0, rect, Side.BOTTOM, 1000f), 0.01f)
        // 비스듬히 떨어진 이웃은 막지 않는다
        org.junit.Assert.assertEquals(1000f, OverlayFontPlan.freeSpace(boxes, 0, rect, Side.LEFT, 1000f), 0.01f)
        org.junit.Assert.assertEquals(30f, OverlayFontPlan.freeSpace(boxes, 0, rect, Side.BOTTOM, 1000f) { 0.5f }, 0.01f)
    }

    @org.junit.Test
    fun `남는 높이는 줄 사이에 나누되 원문 줄 간격을 넘지 않는다`() {
        val size = TextSize(height = 60f, lines = 3)
        // 남는 8px을 두 틈에 4px씩
        org.junit.Assert.assertEquals(1.3f, OverlayFontPlan.lineRatio(size, 20f, room = 68f, pitchPx = 40f), 0.001f)
        org.junit.Assert.assertEquals(1.5f, OverlayFontPlan.lineRatio(size, 20f, room = 200f, pitchPx = 30f), 0.001f)
        org.junit.Assert.assertEquals(1.1f, OverlayFontPlan.lineRatio(size, 20f, room = 50f, pitchPx = 30f), 0.001f)
    }
}

class OverlayAlignTest {
    @org.junit.Test
    fun `짧은 한 줄만 가운데 정렬`() {
        org.junit.Assert.assertTrue(OverlayFontPlan.centered(1, 0.1f, 0.3f, 40f))
        org.junit.Assert.assertTrue(!OverlayFontPlan.centered(1, 0.1f, 0.9f, 40f))
        org.junit.Assert.assertTrue(!OverlayFontPlan.centered(3, 0.1f, 0.3f, 40f))
    }
}
