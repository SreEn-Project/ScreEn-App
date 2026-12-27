package com.example.translation_poc_app.overlay

/** 결과 화면의 "탭하면 닫혀요" 안내 띠가 놓일 자리. */
internal enum class HintSpot { BOTTOM, TOP, HIDDEN }

/**
 * 안내 띠가 번역 막을 가리지 않게 자리를 고른다 (#256). 게임 대사처럼 번역이 화면 아래에 있으면 아래 가운데의 띠가 번역을 덮는다.
 * 아래가 비면 아래, 아래가 막혔으면 위, 둘 다 막혔으면 보이지 않는다. 순수 계산이라 JVM 시험이 된다.
 */
internal object OverlayHint {

    /**
     * [boxes]는 막(과 번역 안 하는 글자)의 [left, top, right, bottom] 픽셀 상자. 띠는 가로 가운데에 [pillWidth] × [pillHeight].
     * [bottomInset] · [topInset]은 탐색 막대 · 상태 막대 높이, [margin]은 가장자리와 띠 사이 간격.
     */
    fun spot(
        boxes: List<FloatArray?>,
        widthPx: Float,
        heightPx: Float,
        pillWidth: Float,
        pillHeight: Float,
        bottomInset: Float,
        topInset: Float,
        margin: Float,
        clearance: Float = margin / 2,
    ): HintSpot {
        val left = (widthPx - pillWidth) / 2f - clearance
        val right = (widthPx + pillWidth) / 2f + clearance
        val bottomEdge = heightPx - bottomInset - margin
        val bottomRect = floatArrayOf(left, bottomEdge - pillHeight - clearance, right, bottomEdge + clearance)
        val topEdge = topInset + margin
        val topRect = floatArrayOf(left, topEdge - clearance, right, topEdge + pillHeight + clearance)
        return when {
            free(bottomRect, boxes) -> HintSpot.BOTTOM
            free(topRect, boxes) -> HintSpot.TOP
            else -> HintSpot.HIDDEN
        }
    }

    private fun free(rect: FloatArray, boxes: List<FloatArray?>): Boolean = boxes.none { b ->
        b != null && b[0] < rect[2] && b[2] > rect[0] && b[1] < rect[3] && b[3] > rect[1]
    }
}
