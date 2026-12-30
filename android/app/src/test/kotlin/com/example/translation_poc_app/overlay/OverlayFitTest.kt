package com.example.translation_poc_app.overlay

import com.example.translation_poc_app.data.settings.NormalizedRegion
import com.example.translation_poc_app.translate.TranslatedItem
import kotlin.math.ceil
import kotlin.random.Random
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

/** 글자 하나가 정사각형이고 줄 높이가 1.1배인 가짜 측정. */
private fun fakeSize(chars: Int, px: Float, width: Int): TextSize {
    val perLine = (width / px).toInt().coerceAtLeast(1)
    val lines = (chars + perLine - 1) / perLine
    return TextSize(ceil(lines * px * 1.1f), lines)
}

/** 글자마다 폭이 같은 가짜 측정: 띄어쓰기를 보지 않고 폭이 차면 나눈다(Android의 한글 줄바꿈처럼). */
private object FakeMeasure : OverlayMeasure {
    override fun size(text: String, fontPx: Float, innerWidth: Int): TextSize {
        val lines = text.split('\n').sumOf { fakeSize(it.length, fontPx, innerWidth).lines }
        return TextSize(ceil(lines * fontPx * 1.1f), lines)
    }

    override fun positions(text: String, fontPx: Float) = FloatArray(text.length + 1) { it * fontPx }
}

/** 번역문 상자 · 글자 크기 맞추기 (NA-22). */
class OverlayFitTest {

    private val box = PxBox(10f, 100f, 200f, 30f)

    private fun fit(chars: Int, growLimit: Float = 130f, growRight: Float = 210f, wideRight: Float = growRight, minPx: Float = 8f) =
        fitBox(box, target = 24f, minPx, growRight, wideRight, { growLimit }, hPad = 6f, vPad = 3f) { px, width, _ ->
            fakeSize(chars, px, width).height
        }

    private fun check(expected: PxBox, fontPx: Float, actual: FittedBox) {
        assertEquals(expected, actual.box)
        assertEquals(fontPx, actual.fontPx, 0.001f)
        assertFalse(actual.ellipsis)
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
    fun `아래도 단의 끝도 막혔으면 글자를 더 줄이기 전에 빈 오른쪽으로 넓힌다`() {
        val fitted = fit(12, wideRight = 610f)
        assertEquals(19.2f, fitted.fontPx, 0.001f)
        assertEquals(12 * 19.2f + 6f, fitted.box.width, 3f)
        assertEquals(box.height, fitted.box.height, 0f)
    }

    @Test
    fun `55퍼센트로도 넘치면 자르지 않고 최소 크기까지 줄인다`() {
        val fitted = fit(60, growLimit = 150f)
        assertFalse(fitted.ellipsis)
        assertTrue(fitted.fontPx < 13.2f && fitted.fontPx >= 8f)
        assertTrue(fakeSize(60, fitted.fontPx, 194).height <= fitted.box.height - 3f)
    }

    @Test
    fun `최소 크기로도 넘치면 말줄임표를 쓴다`() {
        val fitted = fit(500, growLimit = 150f)
        assertTrue(fitted.ellipsis)
        assertEquals(8f, fitted.fontPx, 0.001f)
    }
}

/** 화면 전체 막 배치 (NA-22). */
class OverlayPlanTest {

    private val width = 1000f
    private val height = 2000f

    private fun region(l: Float, t: Float, r: Float, b: Float) = NormalizedRegion(l / width, t / height, r / width, b / height)

    private fun item(chars: Int, bounds: NormalizedRegion, glyph: Float = 40f, lines: Int = 1, centered: Boolean = false, vertical: Boolean = false) =
        TranslatedItem("원문", "가".repeat(chars), "ja", bounds = bounds, lineHeight = glyph / height, lineCount = lines, centered = centered, vertical = vertical)

    private fun plan(items: List<TranslatedItem>, obstacles: List<NormalizedRegion> = emptyList()) =
        planOverlay(items, obstacles, width, height, pad = 8f, minPx = 16f, maxPx = 105f, FakeMeasure)
            .map { it!! }

    @Test
    fun `어떤 배치에서도 막은 다른 막과 번역 안 하는 글자를 덮지 않고 화면 안에 있다`() {
        val random = Random(7)
        repeat(300) {
            // 서로 겹치지 않는 칸 안에 글을 무작위로 놓는다. 칸 사이 간격은 0~수십 px.
            val cells = (0 until 40).map { n ->
                val left = (n % 4) * 250f + random.nextInt(0, 60)
                val top = (n / 4) * 200f + random.nextInt(0, 60)
                region(left, top, left + random.nextInt(20, 190), top + random.nextInt(20, 140))
            }.shuffled(random)
            val items = cells.take(25).map { item(random.nextInt(1, 120), it, glyph = random.nextInt(16, 60).toFloat()) }
            val obstacles = cells.drop(25)
            val placed = plan(items, obstacles).map { it.box }
            val all = placed.map { floatArrayOf(it.left, it.top, it.left + it.width, it.top + it.height) } +
                obstacles.map { floatArrayOf(it.left * width, it.top * height, it.right * width, it.bottom * height) }
            for (i in placed.indices) {
                val a = all[i]
                assertTrue(a[0] >= 0f && a[1] >= 0f && a[2] <= width + 0.01f && a[3] <= height + 0.01f)
                for (j in all.indices) {
                    if (i == j) continue
                    val w = minOf(a[2], all[j][2]) - maxOf(a[0], all[j][0])
                    val h = minOf(a[3], all[j][3]) - maxOf(a[1], all[j][1])
                    assertTrue("$i ↔ $j", w <= 0.01f || h <= 0.01f)
                }
            }
        }
    }

    @Test
    fun `말줄임표가 아니면 글이 막 안에 다 들어간다`() {
        val random = Random(3)
        repeat(300) {
            val items = (0 until 10).map { n -> item(random.nextInt(1, 80), region(50f, n * 180f, 50f + random.nextInt(40, 800), n * 180f + random.nextInt(24, 160)), glyph = random.nextInt(16, 60).toFloat()) }
            for ((item, p) in items.zip(plan(items))) {
                assertTrue(p.fontPx >= 16f)
                assertEquals(item.translated, p.text.replace("\n", ""))
                val needed = FakeMeasure.size(p.text, p.fontPx, (p.box.width - 16f).toInt()).height
                assertTrue(p.ellipsis || needed <= p.box.height - 8f)
            }
        }
    }

    private val sentence = "이 창은 잠시 후에 닫힙니다 저장하지 않은 내용은 사라집니다"

    private fun sentenceItem(bounds: NormalizedRegion, lines: Int, text: String = sentence) = item(1, bounds, lines = lines).copy(translated = text)

    /** 줄마다 낱말이 통째로 들어 있는가. */
    private fun keepsWords(source: String, shown: String) = shown.split(' ', '\n') == source.split(' ')

    @Test
    fun `번역문은 낱말 중간에서 줄을 바꾸지 않는다`() {
        for (right in 300..900 step 10) {
            val p = plan(listOf(sentenceItem(region(100f, 100f, right.toFloat(), 260f), lines = 3))).single()
            assertTrue("$right: ${p.text}", keepsWords(sentence, p.text))
            val inner = (p.box.width - 16f).toInt()
            assertTrue(p.text.split('\n').all { it.length * p.fontPx <= inner })
            assertTrue(p.fontPx >= p.targetPx * 0.8f)
            assertFalse(p.ellipsis)
        }
    }

    @Test
    fun `낱말을 지키려다 글이 잘리거나 이웃을 덮지 않는다`() {
        // 사방이 막혀 낱말을 나눠야만 0.8배 크기로 들어가는 자리.
        val bounds = region(100f, 100f, 300f, 230f)
        val walls = listOf(region(100f, 235f, 300f, 260f), region(305f, 100f, 400f, 230f))
        val text = "가나다 라마바사 아자차"
        val p = plan(listOf(sentenceItem(bounds, lines = 3, text)), walls).single()
        assertFalse(p.ellipsis)
        assertTrue(p.fontPx >= p.targetPx * 0.8f)
        assertTrue(p.box.top + p.box.height <= 235f && p.box.left + p.box.width <= 305f)
        assertTrue(FakeMeasure.size(p.text, p.fontPx, (p.box.width - 16f).toInt()).height <= p.box.height - 8f + 0.5f)
    }

    @Test
    fun `세로쓰기 열은 열 너비를 글자 크기로 써서 이웃 열을 덮지 않고 다 들어간다`() {
        // 자료 ja_body-b의 열 네 개: 너비 약 50, 높이 약 740, 사이 40.
        val columns = listOf(651f, 559f, 468f, 377f).map { item(16, region(it, 330f, it + 50f, 1070f), glyph = 50f, vertical = true) }
        for (p in plan(columns)) {
            assertFalse(p.ellipsis)
            assertTrue(p.fontPx >= p.targetPx * 0.8f)
        }
    }

    @Test
    fun `짧은 이름표는 같은 단이 모두 짧아도 빈 오른쪽을 쓴다`() {
        // "隐私" → "개인 정보 보호", 바로 아래에 설명 줄이 있다.
        val items = listOf(item(8, region(44f, 1130f, 124f, 1169f), 38f), item(10, region(44f, 1191f, 448f, 1223f), 32f), item(4, region(44f, 803f, 124f, 844f), 38f))
        val label = plan(items).first()
        assertTrue(label.fontPx >= label.targetPx * 0.8f)
    }

    @Test
    fun `정렬은 원문을 따른다`() {
        val paragraph = region(100f, 100f, 400f, 220f)
        assertFalse(plan(listOf(item(20, paragraph, lines = 3))).single().centered)
        assertTrue(plan(listOf(item(20, paragraph, lines = 3, centered = true))).single().centered)
        assertTrue(plan(listOf(item(3, region(100f, 100f, 200f, 140f)))).single().centered)
        assertFalse(plan(listOf(item(20, region(100f, 100f, 900f, 140f)))).single().centered)
    }

    @Test
    fun `화면 가운데 놓인 큰 한 줄은 넓어도 가운데 정렬한다`() {
        // 포스터 "KEEP" · "CALM" (Q24)
        assertTrue(plan(listOf(item(2, region(238f, 1000f, 801f, 1150f), glyph = 150f))).single().centered)
        // 왼쪽에 붙은 큰 제목, 화면 너비를 채운 큰 제목
        assertFalse(plan(listOf(item(2, region(40f, 1000f, 640f, 1150f), glyph = 150f))).single().centered)
        assertFalse(plan(listOf(item(2, region(40f, 1000f, 960f, 1150f), glyph = 150f))).single().centered)
    }
}
