package com.example.translation_poc_app.overlay

import com.example.translation_poc_app.data.settings.NormalizedRegion
import com.example.translation_poc_app.translate.TranslatedItem

/** 맞춘 결과: 막 상자와 글자 크기(px). [ellipsis]면 최소 크기로도 다 안 들어가 끝을 말줄임표로 보인다. */
internal data class FittedBox(val box: PxBox, val fontPx: Float, val ellipsis: Boolean = false)

/** 줄바꿈해 잰 글의 높이(px)와 줄 수. */
internal data class TextSize(val height: Float, val lines: Int)

/** 글자 재기. Android 없이 시험하려고 나눴다. */
internal interface OverlayMeasure {
    /** [text]를 안쪽 폭 [innerWidth](px)에서 줄바꿈했을 때의 크기. */
    fun size(text: String, fontPx: Float, innerWidth: Int): TextSize

    /** 한 줄로 그렸을 때 글자마다의 시작 위치(px). 길이는 글 길이 + 1. */
    fun positions(text: String, fontPx: Float): FloatArray
}

/** 막 하나를 그리는 데 필요한 값. [text]는 줄바꿈을 넣은 번역문, [lineRatio]는 줄 간격(글자 크기 대비). */
internal data class OverlayPlacement(
    val text: String,
    val box: PxBox,
    val fontPx: Float,
    val targetPx: Float,
    val lineRatio: Float,
    val centered: Boolean,
    val ellipsis: Boolean,
)

/**
 * 화면의 모든 막의 자리 · 글자 크기를 정한다 (NA-22). 글자 재기는 [measure]로 주입받는다.
 *
 * 우선순위: 번역 안 하는 글자([obstacles])와 다른 막을 덮지 않는다 → 글이 잘리지 않는다 → 최소 크기([minPx]) 이상
 * → 낱말 중간에서 줄을 바꾸지 않는다(원문 크기의 [OverlayFontPlan.SHRINK_FLOOR]배까지만 양보) → 원문 크기에 가깝다.
 * 서로 겹치지 않는 원문 영역에서 시작해 막을 하나씩, 그때까지 정해진 다른 영역을 넘지 않는 만큼만 넓히므로 결과도 겹치지 않는다.
 * 자리를 모르는 항목은 null.
 */
internal fun planOverlay(
    items: List<TranslatedItem>,
    obstacles: List<NormalizedRegion>,
    widthPx: Float,
    heightPx: Float,
    /** 원문 영역과 막 가장자리 사이의 여백(px). 이웃이 가까우면 줄어든다. */
    pad: Float,
    minPx: Float,
    maxPx: Float,
    measure: OverlayMeasure,
): List<OverlayPlacement?> {
    // 글자는 막 가장자리에서 가로 pad, 세로 pad/2 떨어진다.
    val hPad = pad * 2
    val vPad = pad
    val targets = OverlayFontPlan.targetSizes(items.map { it.lineHeight?.times(heightPx) }, minPx, maxPx)
    val raw = OverlayFontPlan.resolveOverlaps(
        (items.map { it.bounds } + obstacles).map { r ->
            r?.let { paddedBox(it, widthPx, heightPx, 0f) }?.let { floatArrayOf(it.left, it.top, it.left + it.width, it.top + it.height) }
        },
        itemCount = items.size,
    )
    val rects = raw.map { it?.copyOf() }
    for (i in items.indices) {
        val r = rects[i] ?: continue
        // 아직 여백을 안 붙인 이웃 막과는 간격을 반씩 나눈다.
        fun share(j: Int) = if (j > i && j < items.size) 0.5f else 1f
        val left = OverlayFontPlan.freeSpace(rects, i, r, Side.LEFT, pad, ::share)
        val right = OverlayFontPlan.freeSpace(rects, i, r, Side.RIGHT, pad, ::share)
        r[0] = (r[0] - left).coerceAtLeast(0f)
        r[2] = (r[2] + right).coerceAtMost(widthPx)
        val top = OverlayFontPlan.freeSpace(rects, i, r, Side.TOP, pad, ::share)
        val bottom = OverlayFontPlan.freeSpace(rects, i, r, Side.BOTTOM, pad, ::share)
        r[1] = (r[1] - top).coerceAtLeast(0f)
        r[3] = (r[3] + bottom).coerceAtMost(heightPx)
    }
    val gap = pad / 4
    return items.mapIndexed { i, item ->
        val r = rects[i] ?: return@mapIndexed null
        val text = item.translated.orEmpty()
        val positions = HashMap<Float, FloatArray>()
        val sizes = HashMap<Triple<String, Float, Int>, TextSize>()
        fun sizeOf(t: String, px: Float, inner: Int) = sizes.getOrPut(Triple(t, px, inner)) { measure.size(t, px, inner) }
        // 그릴 때의 반올림으로 폭이 1px 줄어도 줄이 더 나뉘지 않게 한다.
        fun wrapped(px: Float, inner: Int) = wrapWords(text, positions.getOrPut(px) { measure.positions(text, px) }, inner - 1f)
        val start = PxBox(r[0], r[1], (r[2] - r[0]).coerceAtLeast(1f), (r[3] - r[1]).coerceAtLeast(1f))
        val neighbor = r[2] + (OverlayFontPlan.freeSpace(rects, i, r, Side.RIGHT, widthPx - pad - r[2]) - gap).coerceAtLeast(0f)
        val fit = fitBox(
            start, targets[i], minPx,
            growRight = OverlayFontPlan.columnLimitRight(raw, i, tolerancePx = widthPx * 0.05f, neighborLimit = neighbor),
            wideRight = minOf(neighbor, start.left + start.width * OverlayFontPlan.MAX_RESCUE_WIDEN_RATIO),
            growBottom = { width ->
                val wide = floatArrayOf(r[0], r[1], r[0] + width, r[3])
                r[3] + (OverlayFontPlan.freeSpace(rects, i, wide, Side.BOTTOM, heightPx - r[3]) - gap).coerceAtLeast(0f)
            },
            hPad, vPad,
        ) { px, inner, wholeWords ->
            if (!wholeWords) {
                sizeOf(text, px, inner).height
            } else {
                val lines = wrapped(px, inner)
                if (lines.splitsWord) Float.POSITIVE_INFINITY else sizeOf(lines.text, px, inner).height
            }
        }
        val box = fit.box
        r[2] = box.left + box.width
        r[3] = box.top + box.height
        val inner = (box.width - hPad).coerceAtLeast(1f).toInt()
        // 띄어쓰기에서 나눈 글이 막에 안 들어가면 글을 자르지 않게 원래 글을 쓴다.
        val shown = wrapped(fit.fontPx, inner).text.takeIf { sizeOf(it, fit.fontPx, inner).height <= box.height - vPad + 0.5f } ?: text
        val size = sizeOf(shown, fit.fontPx, inner)
        // 원문 줄(세로쓰기는 열) 하나가 차지하던 길이. 번역문 줄 간격이 이보다 벌어지지 않게 한다.
        val region = item.bounds!!
        val pitch = (if (item.vertical) (region.right - region.left) * widthPx else (region.bottom - region.top) * heightPx) / item.lineCount
        OverlayPlacement(
            shown, box, fit.fontPx, targets[i],
            lineRatio = OverlayFontPlan.lineRatio(size, fit.fontPx, room = box.height - vPad, pitchPx = pitch),
            centered = item.centered || (!item.vertical && OverlayFontPlan.centered(item.lineCount, region.left, region.right, (item.lineHeight ?: 0f) * heightPx)),
            ellipsis = fit.ellipsis,
        )
    }
}

/**
 * 번역문이 막에 들어가는 상자와 글자 크기를 정한다 (NA-22). 글자 높이는 [textHeight]로 주입받는다.
 *
 * [target]px 글자가 상자에 들어가면 그대로, 안 들어가면 [OverlayFontPlan.SHRINK_FLOOR]까지만 줄여 본다. 그래도 안 들어가면
 * 아래로 늘려 보고, 그다음 단의 끝을 넘어 빈 오른쪽([wideRight])까지 넓혀 본다. 그래도 안 되면 [minPx]까지 줄이고,
 * 최소 크기로도 넘치면 말줄임표를 쓴다. 막끼리 겹치거나 글이 잘리는 것이 크기가 작은 것보다 나쁘다 (#215).
 * 단계마다 낱말을 나누지 않는 줄바꿈을 먼저 해 보고, 그걸로 안 되면 낱말 중간에서도 나눈다 (Q16).
 */
internal fun fitBox(
    box: PxBox,
    target: Float,
    minPx: Float,
    /** 오른쪽으로 늘릴 수 있는 한계(x, px). 같은 단의 끝까지 (#226). */
    growRight: Float,
    /** 달리 들어갈 방법이 없을 때의 오른쪽 한계(x, px). */
    wideRight: Float,
    /** 막 폭(px)이 이만큼일 때 아래로 늘릴 수 있는 한계(y, px). 넓힌 막은 더 많은 막 위에 걸친다. */
    growBottom: (width: Float) -> Float,
    /** 막 안쪽 여백의 합(가로 · 세로, px). */
    hPad: Float,
    vPad: Float,
    /** 글자 크기(px)와 안쪽 폭(px)으로 줄바꿈했을 때의 글 높이(px). wholeWords인데 폭보다 긴 낱말이 있으면 무한대. */
    textHeight: (fontPx: Float, innerWidth: Int, wholeWords: Boolean) -> Float,
): FittedBox {
    fun neededAt(px: Float, width: Float, wholeWords: Boolean): Float =
        textHeight(px, (width - hPad).coerceAtLeast(1f).toInt(), wholeWords)
    val steps = 6
    fun between(from: Float, to: Float, i: Int) = (from - (from - to) * i / steps).coerceAtLeast(minPx)
    val avail = (box.height - vPad).coerceAtLeast(1f)

    /** [px] 글자가 막 높이에 들어가는 가장 좁은 폭의 상자. [maxWidth]에서도 안 들어가면 null. */
    fun widened(px: Float, maxWidth: Float, wholeWords: Boolean): FittedBox? {
        if (neededAt(px, box.width, wholeWords) <= avail) return FittedBox(box, px)
        if (maxWidth <= box.width || neededAt(px, maxWidth, wholeWords) > avail) return null
        var lo = box.width
        var hi = maxWidth
        repeat(8) {
            val mid = (lo + hi) / 2f
            if (neededAt(px, mid, wholeWords) <= avail) hi = mid else lo = mid
        }
        return FittedBox(box.copy(width = hi), px)
    }

    val maxWidth = (growRight - box.left).coerceAtLeast(box.width)
    val wideWidth = (wideRight - box.left).coerceAtLeast(maxWidth)
    val floorPx = (target * OverlayFontPlan.SHRINK_FLOOR).coerceAtLeast(minPx)
    fun grown(width: Float) = box.copy(width = width, height = (growBottom(width) - box.top).coerceAtLeast(box.height))
    val column = grown(maxWidth)
    for (wholeWords in listOf(true, false)) {
        // 1) 같은 높이에서 글자 크기를 SHRINK_FLOOR까지 줄여 보되, 크기마다 먼저 오른쪽으로 넓혀 본다.
        //    같은 크기로 더 적은 줄에 들어가는 게 글자를 줄이는 것보다 낫다 (#226).
        for (i in 0..steps) widened(between(target, floorPx, i), maxWidth, wholeWords)?.let { return it }
        // 2) SHRINK_FLOOR 크기로 아래로 필요한 만큼 늘린다.
        val needed = neededAt(floorPx, maxWidth, wholeWords) + vPad
        if (needed <= column.height) return FittedBox(column.copy(height = needed.coerceAtLeast(box.height)), floorPx)
    }
    // 3) 단의 끝을 넘어 빈 오른쪽으로 넓힌다. 짧은 이름표("通知")는 같은 단이 모두 짧아 단의 끝이 빈자리보다 훨씬 왼쪽이다 (Q05).
    for (wholeWords in listOf(true, false)) widened(floorPx, wideWidth, wholeWords)?.let { return it }
    // 4) 한계까지 늘린 상자에서 최소 크기까지 줄인다. 여기서는 글자 크기가 먼저라 낱말 중간에서도 나눈다.
    val candidates = listOf(column, grown(wideWidth))
    val tightPx = (target * OverlayFontPlan.CONSTRAINED_FLOOR).coerceAtLeast(minPx)
    for (px in (0..steps).map { between(floorPx, tightPx, it) } + (1..steps).map { between(tightPx, minPx, it) }) {
        for (c in candidates) {
            if (neededAt(px, c.width, wholeWords = false) <= (c.height - vPad).coerceAtLeast(1f)) return FittedBox(c, px)
        }
    }
    return FittedBox(candidates.maxBy { it.width * it.height }, minPx, ellipsis = true)
}
