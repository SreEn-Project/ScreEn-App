package com.example.translation_poc_app.overlay

/**
 * 덮어쓰기 번역문의 글자 크기 계획 (#21). 블록마다 "들어가는 가장 큰 크기"를 따로 고르면 크기가
 * 들쭉날쭉해진다. 대신 원문 줄 높이에서 크기를 뽑고, 화면 공통 기준(중앙값) 근처로 모아 일관되게 만든다.
 * Android 의존 없는 순수 로직.
 */
object OverlayFontPlan {

    /** 줄 높이(상자 높이) 대비 글자 크기. 줄 상자는 글자보다 약간 크다. */
    const val FONT_PER_LINE_HEIGHT = 1.0f

    /**
     * 큰 글자(제목 등)는 한글이 상자를 꽉 채워 같은 크기로 써도 더 커 보이므로 비율을 줄여 간다 (#230).
     * 줄 높이가 [TAPER_START_PX] 이하면 [FONT_PER_LINE_HEIGHT], [TAPER_END_PX] 이상이면 [TAPER_MIN_RATIO]배, 그 사이는 직선으로 잇는다.
     */
    const val TAPER_START_PX = 30f
    const val TAPER_END_PX = 70f
    const val TAPER_MIN_RATIO = 0.8f

    fun ratioFor(lineHeightPx: Float): Float {
        val t = ((lineHeightPx - TAPER_START_PX) / (TAPER_END_PX - TAPER_START_PX)).coerceIn(0f, 1f)
        return FONT_PER_LINE_HEIGHT + (TAPER_MIN_RATIO - FONT_PER_LINE_HEIGHT) * t
    }

    /** 줄여서 맞춰 볼 수 있는 한계 (목표 크기 대비). 이보다 작아지면 줄이지 않고 막을 키운다. */
    const val SHRINK_FLOOR = 0.8f

    /**
     * 항목별 목표 글자 크기(px). [lineHeightsPx]는 항목별 원문 줄 높이(모르면 null).
     * 항목마다 자기 원문 줄 높이를 따른다(화면 중앙값으로 모으지 않는다: 섞인 화면에서 큰 글은 작아지고 작은 글은 커졌다).
     * 실제 크기는 상자에 들어가는 가장 큰 크기로 정해진다(fitText). 모르는 항목은 아는 값의 중앙값, [minPx]~[maxPx]로 자른다.
     */
    fun targetSizes(lineHeightsPx: List<Float?>, minPx: Float, maxPx: Float): List<Float> {
        val raw = lineHeightsPx.map { h -> h?.takeIf { it > 0f }?.let { it * ratioFor(it) } }
        val known = raw.filterNotNull().sorted()
        val base = if (known.isEmpty()) minPx else known[known.size / 2]
        return raw.map { r -> (r ?: base).coerceIn(minPx, maxPx) }
    }

    /** 막을 더 늘릴 수 없을 때 먼저 줄여 볼 한계 (목표 크기 대비, #215). 그래도 넘치면 최소 크기까지 줄인다. */
    const val CONSTRAINED_FLOOR = 0.55f

    /**
     * 서로 겹치는 두 영역(기울어진 줄 · 인식 상자가 서로 파고듦)을 겹친 구간의 가운데에서 잘라 막끼리 덮지 않게 한다 (#230).
     * 위아래 · 좌우 중 덜 잃는 쪽으로 자른다. [itemCount]번부터는 번역하지 않는 글자라 자르지 않고 막 쪽만 비켜 간다.
     * 영역은 (left, top, right, bottom) 픽셀. 어느 쪽으로 잘라도 [MIN_SLICE_PX]보다 얇아지면 그 쌍은 그대로 둔다.
     */
    fun resolveOverlaps(boxes: List<FloatArray?>, itemCount: Int = boxes.size): List<FloatArray?> {
        val out = boxes.map { it?.copyOf() }
        for (i in 0 until itemCount) {
            for (j in i + 1 until out.size) {
                val a = out[i] ?: continue
                val b = out[j] ?: continue
                if (!overlaps(a, b)) continue
                val cuts = if (j < itemCount) {
                    listOf(0, 1).map { axis ->
                        val mid = (maxOf(a[axis], b[axis]) + minOf(a[axis + 2], b[axis + 2])) / 2f
                        val aFirst = a[axis] + a[axis + 2] <= b[axis] + b[axis + 2]
                        val (first, second) = if (aFirst) a to b else b to a
                        val cutFirst = first.copyOf().also { it[axis + 2] = mid }
                        val cutSecond = second.copyOf().also { it[axis] = mid }
                        if (aFirst) cutFirst to cutSecond else cutSecond to cutFirst
                    }
                } else {
                    listOf(0, 1).flatMap { axis ->
                        listOf(
                            a.copyOf().also { it[axis] = b[axis + 2] } to b,
                            a.copyOf().also { it[axis + 2] = b[axis] } to b,
                        )
                    }
                }
                val best = cuts
                    .filter { (x, y) -> listOf(x, y).all { it[2] - it[0] >= MIN_SLICE_PX && it[3] - it[1] >= MIN_SLICE_PX } }
                    .maxByOrNull { (x, y) -> areaOf(x) + areaOf(y) } ?: continue
                best.first.copyInto(a)
                best.second.copyInto(b)
            }
        }
        return out
    }

    private fun overlaps(a: FloatArray, b: FloatArray) = a[0] < b[2] && b[0] < a[2] && a[1] < b[3] && b[1] < a[3]

    private fun areaOf(a: FloatArray) = (a[2] - a[0]) * (a[3] - a[1])

    const val MIN_SLICE_PX = 6f

    /**
     * [rect]([index]번 영역)를 [side] 쪽으로 다른 영역에 닿지 않고 늘릴 수 있는 길이(px). [max]를 넘지 않는다.
     * [share]는 그 이웃과의 간격 중 이 영역이 쓸 몫이다. 이미 겹친 영역이 있으면 더 덮지 않게 0.
     */
    fun freeSpace(
        boxes: List<FloatArray?>,
        index: Int,
        rect: FloatArray,
        side: Side,
        max: Float,
        share: (Int) -> Float = { 1f },
    ): Float {
        val cross = 1 - side.axis
        var free = max.coerceAtLeast(0f)
        for ((j, b) in boxes.withIndex()) {
            if (j == index || b == null) continue
            if (b[cross] >= rect[cross + 2] || b[cross + 2] <= rect[cross]) continue
            val distance = if (side.forward) b[side.axis] - rect[side.axis + 2] else rect[side.axis] - b[side.axis + 2]
            val behind = if (side.forward) b[side.axis + 2] <= rect[side.axis] else b[side.axis] >= rect[side.axis + 2]
            if (!behind) free = minOf(free, distance.coerceAtLeast(0f) * share(j))
        }
        return free
    }

    /** 막을 옆으로 넓혀도 원래 너비의 이 배수까지만. 인식 안 된 그림 · 단추 위로 넘어가지 않게 한다 (#230). */
    const val MAX_WIDEN_RATIO = 1.5f

    /**
     * 옆으로 넓힐 수 있는 한계를 "글 단(column)의 오른쪽 끝"과 [MAX_WIDEN_RATIO]배로 더 죈다 (#230). 단의 오른쪽 끝은 이 영역과
     * 왼쪽 끝이 [tolerancePx] 안에서 맞는 영역들(같은 단의 다른 줄 · 문단) 중 가장 오른쪽이다. 같은 단이 없으면 1.5배 한계만 쓴다.
     * 영역은 (left, top, right, bottom) 픽셀. 결과는 영역의 원래 오른쪽 끝보다 작지 않다.
     */
    fun columnLimitRight(boxes: List<FloatArray?>, index: Int, tolerancePx: Float, neighborLimit: Float): Float {
        val a = boxes[index] ?: return neighborLimit
        var column = Float.NEGATIVE_INFINITY
        for ((j, b) in boxes.withIndex()) {
            if (j == index || b == null) continue
            if (kotlin.math.abs(b[0] - a[0]) <= tolerancePx) column = maxOf(column, b[2])
        }
        // 같은 단의 다른 영역이 없으면 단 끝은 모르는 것이니 1.5배 한계만 적용한다.
        if (column == Float.NEGATIVE_INFINITY) column = Float.MAX_VALUE
        val widened = a[0] + (a[2] - a[0]) * MAX_WIDEN_RATIO
        return maxOf(minOf(neighborLimit, column, widened), a[2])
    }

    /** 달리 들어갈 방법이 없을 때 막을 넓힐 수 있는 한계 (원래 너비의 배수, Q05). */
    const val MAX_RESCUE_WIDEN_RATIO = 3f

    /** 번역문 줄 간격(글자 크기 대비). 한글은 자연히 영어보다 면적을 더 써서, 간격을 좁혀 글자를 더 크게 둔다 (#230). */
    const val LINE_HEIGHT_RATIO = 1.1f
    const val MAX_LINE_RATIO = 1.7f

    /**
     * 글자 크기를 정한 뒤([LINE_HEIGHT_RATIO]로 잰 [size]) 남는 높이([room] − 글 높이)를 줄 사이에 나눠 간격을 벌린다 (#230).
     * 원문 줄 간격([pitchPx])과 [MAX_LINE_RATIO]배를 넘지 않는다.
     */
    internal fun lineRatio(size: TextSize, fontPx: Float, room: Float, pitchPx: Float): Float {
        if (size.lines < 2 || room <= size.height) return LINE_HEIGHT_RATIO
        val spread = LINE_HEIGHT_RATIO + (room - size.height) / (size.lines - 1) / fontPx
        return minOf(spread, pitchPx / fontPx, MAX_LINE_RATIO).coerceAtLeast(LINE_HEIGHT_RATIO)
    }

    /** 영역 너비가 화면의 이 비율 이하인 한 줄은 라벨(버튼 · 앱 이름)로 보고 가운데 정렬한다 (#215). */
    const val LABEL_MAX_WIDTH_RATIO = 0.5f

    /** 넓은 한 줄이라도 줄 높이가 [TAPER_END_PX] 이상이고 양옆이 화면의 이 비율 이상 비었으며, 두 여백의 차이가 [CENTER_TOLERANCE] 이하면 가운데 놓인 큰 글로 본다 (Q24). */
    const val CENTER_MIN_MARGIN = 0.1f
    const val CENTER_TOLERANCE = 0.05f

    /** 번역문을 가운데 정렬할지. [left] · [right]는 화면 너비 대비 비율. 여러 줄이거나 넓은 한 줄은 원문처럼 왼쪽 정렬이 자연스럽다. */
    fun centered(originalLines: Int, left: Float, right: Float, lineHeightPx: Float): Boolean {
        if (originalLines > 1) return false
        if (right - left <= LABEL_MAX_WIDTH_RATIO) return true
        val rightMargin = 1f - right
        return lineHeightPx >= TAPER_END_PX && minOf(left, rightMargin) >= CENTER_MIN_MARGIN && kotlin.math.abs(left - rightMargin) <= CENTER_TOLERANCE
    }
}

/** 막을 늘리는 방향. [axis]는 0 가로 · 1 세로, [forward]면 오른쪽 · 아래. */
enum class Side(val axis: Int, val forward: Boolean) {
    LEFT(0, false),
    TOP(1, false),
    RIGHT(0, true),
    BOTTOM(1, true),
}
