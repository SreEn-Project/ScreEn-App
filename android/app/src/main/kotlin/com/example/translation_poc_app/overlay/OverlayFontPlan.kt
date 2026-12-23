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

    /** 막이 아래 막과 겹치는 지점을 지나 늘어날 때까지 더 줄여 볼 수 있는 한계 (목표 크기 대비, #215). */
    const val CONSTRAINED_FLOOR = 0.55f

    /**
     * 가로로 많이 겹치는 두 영역이 세로로도 겹치면(기울어진 줄 · 인식 상자가 서로 파고듦) 겹친 구간의 가운데를 경계로 잘라
     * 막끼리 덮지 않게 한다 (#230). 영역은 (left, top, right, bottom) 픽셀. 잘린 높이가 [MIN_SLICE_PX]보다 작아지면 그 쌍은 그대로 둔다.
     */
    fun resolveOverlaps(boxes: List<FloatArray?>): List<FloatArray?> {
        val out = boxes.map { it?.copyOf() }
        val order = out.indices.filter { out[it] != null }.sortedBy { out[it]!![1] }
        for (x in order.indices) {
            for (y in x + 1 until order.size) {
                val a = out[order[x]]!!
                val b = out[order[y]]!!
                val overlapX = minOf(a[2], b[2]) - maxOf(a[0], b[0])
                val narrower = minOf(a[2] - a[0], b[2] - b[0])
                if (overlapX <= narrower * 0.3f) continue
                val top = maxOf(a[1], b[1])
                val bottom = minOf(a[3], b[3])
                if (bottom <= top) continue
                val mid = (top + bottom) / 2f
                // a가 위쪽(top이 작음)이다. 위 막은 아래를, 아래 막은 위를 자른다.
                if (mid - a[1] < MIN_SLICE_PX || b[3] - mid < MIN_SLICE_PX) continue
                a[3] = minOf(a[3], mid)
                b[1] = maxOf(b[1], mid)
            }
        }
        return out
    }

    const val MIN_SLICE_PX = 6f

    /**
     * [index]번 영역의 위 · 아래 여백(px). 가로로 겹치는 이웃과의 간격이 좁으면 간격의 절반까지만 붙여 서로 겹치지 않게 한다 (#230).
     * 이웃이 없으면 [pad]. 영역은 (left, top, right, bottom) 픽셀.
     */
    fun verticalPads(boxes: List<FloatArray?>, index: Int, pad: Float): Pair<Float, Float> {
        val a = boxes[index] ?: return pad to pad
        var top = pad
        var bottom = pad
        for ((j, b) in boxes.withIndex()) {
            if (j == index || b == null) continue
            if (minOf(a[2], b[2]) - maxOf(a[0], b[0]) <= 0f) continue
            if (b[3] <= a[1] + (a[3] - a[1]) / 2f && b[1] < a[1]) {
                top = minOf(top, (a[1] - b[3]).coerceAtLeast(0f) / 2f)
            } else if (b[1] >= a[1] + (a[3] - a[1]) / 2f && b[3] > a[3]) {
                bottom = minOf(bottom, (b[1] - a[3]).coerceAtLeast(0f) / 2f)
            }
        }
        return top to bottom
    }

    /**
     * 막마다 아래로 늘릴 수 있는 한계(y, px). 가로로 겹치는 막 중 바로 아래(위쪽이 이 막 중간보다 아래)에 있는
     * 가장 가까운 막의 위쪽 − [gapPx]. 없으면 [screenHeightPx]. 영역은 (left, top, right, bottom) 픽셀.
     */
    fun growLimits(boxes: List<FloatArray?>, screenHeightPx: Float, gapPx: Float): List<Float> =
        boxes.mapIndexed { i, a ->
            if (a == null) return@mapIndexed screenHeightPx
            var limit = screenHeightPx
            val mid = (a[1] + a[3]) / 2f
            for ((j, b) in boxes.withIndex()) {
                if (j == i || b == null) continue
                val overlapX = minOf(a[2], b[2]) - maxOf(a[0], b[0])
                if (overlapX <= 0f || b[1] <= mid) continue
                limit = minOf(limit, maxOf(b[1] - gapPx, a[3]))
            }
            limit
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

    /**
     * 막마다 오른쪽으로 늘릴 수 있는 한계(x, px) (#226). 세로로 이 막과 겹치는 막 중 오른쪽에 있는 가장 가까운 막의
     * 왼쪽 − [gapPx]. 없으면 [screenWidthPx]. 영역은 (left, top, right, bottom) 픽셀. 한계는 막의 현재 오른쪽보다 작지 않다.
     */
    fun growLimitsRight(boxes: List<FloatArray?>, screenWidthPx: Float, gapPx: Float): List<Float> =
        boxes.mapIndexed { i, a ->
            if (a == null) return@mapIndexed screenWidthPx
            var limit = screenWidthPx
            val height = a[3] - a[1]
            for ((j, b) in boxes.withIndex()) {
                if (j == i || b == null) continue
                val overlapY = minOf(a[3], b[3]) - maxOf(a[1], b[1])
                // 세로로 충분히 겹치고(막 높이의 30% 이상) 오른쪽에 있는 막만 가로막는다.
                if (overlapY < height * 0.3f || b[2] <= a[2] || b[0] < a[0]) continue
                limit = minOf(limit, maxOf(b[0] - gapPx, a[2]))
            }
            maxOf(limit, a[2])
        }

    /** 영역 너비가 화면의 이 비율 이하인 한 줄은 라벨(버튼 · 앱 이름)로 보고 가운데 정렬한다 (#215). */
    const val LABEL_MAX_WIDTH_RATIO = 0.5f

    /** 번역문을 가운데 정렬할지. 여러 줄이거나 넓은 한 줄은 원문처럼 왼쪽 정렬이 자연스럽다. */
    fun centered(originalLines: Int, widthRatio: Float): Boolean =
        originalLines <= 1 && widthRatio <= LABEL_MAX_WIDTH_RATIO
}
