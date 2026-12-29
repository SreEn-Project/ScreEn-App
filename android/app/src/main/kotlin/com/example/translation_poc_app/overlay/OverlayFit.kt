package com.example.translation_poc_app.overlay

/** 맞춘 결과: 막 상자와 글자 크기(px). */
internal data class FittedBox(val box: PxBox, val fontPx: Float)

/**
 * 번역문이 막에 들어가는 상자와 글자 크기를 정한다 (NA-22). 글자 높이는 [textHeight]로 주입받아 Android 없이 시험한다.
 *
 * [target]px 글자가 상자에 들어가면 그대로, 안 들어가면 [OverlayFontPlan.SHRINK_FLOOR]까지만 줄여 본다.
 * 그래도 안 들어가면 상자를 [growLimit](아래 막과 겹치지 않는 한계)까지 늘려 같은 크기로 다시 맞춰 보고,
 * 그래도 안 들어가면 [OverlayFontPlan.CONSTRAINED_FLOOR]까지 더 줄인다. 막끼리 겹치는 것이 크기가 조금 작은 것보다 나쁘다 (#215).
 */
internal fun fitBox(
    box: PxBox,
    target: Float,
    growLimit: Float,
    /** 오른쪽으로 늘릴 수 있는 한계(x, px). 옆에 다른 막이 없으면 화면 끝 근처 (#226). */
    growRight: Float,
    /** 막 안쪽 여백의 합(가로 · 세로, px). */
    hPad: Float,
    vPad: Float,
    /** 글자 크기(px)와 안쪽 폭(px)으로 줄바꿈했을 때의 글 높이(px). */
    textHeight: (fontPx: Float, innerWidth: Int) -> Float,
): FittedBox {
    fun neededAt(px: Float, width: Float): Float = textHeight(px, (width - hPad).coerceAtLeast(1f).toInt())
    fun sizeAt(floor: Float, i: Int, steps: Int) = target * (1f - (1f - floor) * i / steps)
    val steps = 6
    val maxWidth = (growRight - box.left).coerceAtLeast(box.width)
    // 1) 같은 높이에서 글자 크기를 SHRINK_FLOOR까지 줄여 보되, 크기마다 먼저 오른쪽으로 넓혀 본다.
    //    같은 크기로 더 적은 줄에 들어가는 게 글자를 줄이는 것보다 낫다 (#226).
    for (i in 0..steps) {
        val px = sizeAt(OverlayFontPlan.SHRINK_FLOOR, i, steps)
        val avail = (box.height - vPad).coerceAtLeast(1f)
        // 원래 폭에서 들어가면 그대로, 최대 폭에서도 안 들어가면 다음(더 작은) 크기로.
        if (neededAt(px, box.width) <= avail) return FittedBox(box, px)
        if (maxWidth <= box.width || neededAt(px, maxWidth) > avail) continue
        // 들어가는 가장 좁은 폭을 찾는다 (필요한 만큼만 넓힌다).
        var lo = box.width
        var hi = maxWidth
        repeat(8) {
            val mid = (lo + hi) / 2f
            if (neededAt(px, mid) <= avail) hi = mid else lo = mid
        }
        return FittedBox(box.copy(width = hi.coerceAtMost(maxWidth)), px)
    }
    // 이후는 가로로 한계까지 넓힌 상자에서 아래로 늘려 본다.
    val wide = box.copy(width = maxWidth)
    val maxHeight = (growLimit - box.top).coerceAtLeast(box.height)
    // 2) 늘릴 수 있는 만큼 늘린 상자에서 SHRINK_FLOOR 크기로.
    val floorPx = target * OverlayFontPlan.SHRINK_FLOOR
    val needed = neededAt(floorPx, maxWidth)
    if (needed + vPad <= maxHeight) {
        return FittedBox(wide.copy(height = (needed + vPad).coerceAtLeast(box.height)), floorPx)
    }
    // 3) 한계까지 늘린 상자에서 CONSTRAINED_FLOOR까지 더 줄인다. 그래도 안 들어가면 맨 작은 크기로 자른다.
    val grown = wide.copy(height = maxHeight)
    for (i in 1..steps) {
        val px = floorPx - (floorPx - target * OverlayFontPlan.CONSTRAINED_FLOOR) * i / steps
        if (neededAt(px, maxWidth) <= (maxHeight - vPad).coerceAtLeast(1f)) return FittedBox(grown, px)
    }
    return FittedBox(grown, target * OverlayFontPlan.CONSTRAINED_FLOOR)
}
