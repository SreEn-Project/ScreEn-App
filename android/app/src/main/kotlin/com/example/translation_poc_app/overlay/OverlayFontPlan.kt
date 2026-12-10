package com.example.translation_poc_app.overlay

/**
 * 덮어쓰기 번역문의 글자 크기 계획 (#21). 블록마다 "들어가는 가장 큰 크기"를 따로 고르면 크기가
 * 들쭉날쭉해진다. 대신 원문 줄 높이에서 크기를 뽑고, 화면 공통 기준(중앙값) 근처로 모아 일관되게 만든다.
 * Android 의존 없는 순수 로직.
 */
object OverlayFontPlan {

    /** 줄 높이(상자 높이) 대비 글자 크기. 줄 상자는 글자보다 약간 크다. */
    const val FONT_PER_LINE_HEIGHT = 0.8f

    /** 공통 기준 대비 허용 범위. 제목 · 작은 글자는 원문 크기를 따르되, 인식이 튄 값만 걸러 낸다. */
    const val MIN_RATIO = 0.6f
    const val MAX_RATIO = 1.8f

    /** 줄여서 맞춰 볼 수 있는 한계 (목표 크기 대비). 이보다 작아지면 줄이지 않고 막을 키운다. */
    const val SHRINK_FLOOR = 0.8f

    /**
     * 항목별 목표 글자 크기(px). [lineHeightsPx]는 항목별 원문 줄 높이(모르면 null).
     * 기준은 줄 높이 중앙값, 항목은 기준의 [MIN_RATIO]~[MAX_RATIO] 안으로 모으고 [minPx]~[maxPx]로 자른다.
     */
    fun targetSizes(lineHeightsPx: List<Float?>, minPx: Float, maxPx: Float): List<Float> {
        val raw = lineHeightsPx.map { h -> h?.takeIf { it > 0f }?.times(FONT_PER_LINE_HEIGHT) }
        val known = raw.filterNotNull().sorted()
        val base = if (known.isEmpty()) minPx else known[known.size / 2]
        return raw.map { r ->
            ((r ?: base).coerceIn(base * MIN_RATIO, base * MAX_RATIO)).coerceIn(minPx, maxPx)
        }
    }

    /** 막이 아래 막과 겹치는 지점을 지나 늘어날 때까지 더 줄여 볼 수 있는 한계 (목표 크기 대비, #215). */
    const val CONSTRAINED_FLOOR = 0.55f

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
