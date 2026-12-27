package com.example.translation_poc_app.overlay

import androidx.compose.animation.core.FastOutSlowInEasing
import androidx.compose.animation.core.RepeatMode
import androidx.compose.animation.core.animateFloat
import androidx.compose.animation.core.infiniteRepeatable
import androidx.compose.animation.core.rememberInfiniteTransition
import androidx.compose.animation.core.tween
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.runtime.getValue
import androidx.compose.foundation.ExperimentalFoundationApi
import androidx.compose.foundation.clickable
import androidx.compose.foundation.combinedClickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.navigationBars
import androidx.compose.foundation.layout.statusBars
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.windowInsetsPadding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicText
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Shadow
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.TextMeasurer
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.rememberTextMeasurer
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.Constraints
import androidx.compose.ui.unit.Density
import androidx.compose.ui.unit.IntOffset
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.example.translation_poc_app.R
import com.example.translation_poc_app.data.settings.NormalizedRegion
import com.example.translation_poc_app.translate.TranslatedItem
import kotlin.math.roundToInt

/** 막 위에 그릴 수 있는 항목: 번역됐고 화면 위 자리를 아는 것. */
internal fun overlayItems(items: List<TranslatedItem>): List<TranslatedItem> {
    val kept = mutableListOf<TranslatedItem>()
    for (item in items.filter { !it.translated.isNullOrBlank() && it.bounds != null }) {
        // 같은 자리에 두 번 읽힌 글(구제로 살린 줄이 이미 읽힌 줄과 같은 자리 등)은 막이 겹쳐 보이므로 하나만 둔다 (#230).
        val dup = kept.indexOfFirst { overlapRatio(it.bounds!!, item.bounds!!) >= DUPLICATE_OVERLAP }
        if (dup < 0) {
            kept += item
        } else if (item.original.length > kept[dup].original.length) {
            kept[dup] = item
        }
    }
    return kept
}

private const val DUPLICATE_OVERLAP = 0.7f

/** 겹친 넓이 / 둘 중 작은 영역의 넓이. */
internal fun overlapRatio(a: NormalizedRegion, b: NormalizedRegion): Float {
    val w = minOf(a.right, b.right) - maxOf(a.left, b.left)
    val h = minOf(a.bottom, b.bottom) - maxOf(a.top, b.top)
    if (w <= 0f || h <= 0f) return 0f
    val smaller = minOf((a.right - a.left) * (a.bottom - a.top), (b.right - b.left) * (b.bottom - b.top))
    return if (smaller <= 0f) 0f else w * h / smaller
}

/**
 * 막 색: 검정 (NA-22). 터치를 통과시키는 창은 Android 12+가 불투명도를 0.8로 제한하므로 막 자체는 불투명으로 두고 창 상한만 적용한다.
 * 막까지 0.9로 두면 실제 0.72라 원문이 번역 뒤로 비친다 (#252).
 */
private val BoxColor = Color.Black
private const val MAX_SP = 40
private const val MIN_SP = 6

/** 번역문 줄 간격(글자 크기 대비). 한글은 자연히 영어보다 면적을 더 써서, 간격을 좁혀 글자를 더 크게 둔다 (#230). */
private const val LINE_HEIGHT_RATIO = 1.1f
private const val MAX_LINE_RATIO = 1.7f

/**
 * 원문 위에 덮기 (NA-22): 인식한 글자 영역마다 반투명 검은 막을 깔고 그 위, 원문 자리에 번역문을 흰 글자로 보여 준다.
 * 화면 아무 곳이나 누르면 닫힌다. 창이 화면 전체라서 비율 좌표를 그대로 창 크기에 곱한다.
 */
@Composable
@OptIn(ExperimentalFoundationApi::class)
internal fun OverlayResult(
    items: List<TranslatedItem>,
    pending: List<NormalizedRegion>,
    /** 번역하지 않고 그대로 남는 글자의 자리. 막이 늘어나도 가리지 않는다 (#226). */
    obstacles: List<NormalizedRegion> = emptyList(),
    /** ML Kit 미리 보기: AI가 다시 번역 중이라 테두리와 흐린 글자로 구분한다. */
    refining: Boolean = false,
    onDismiss: () -> Unit,
    /** 막을 길게 누르면 그 글의 원문에서 단어를 고르게 한다 (AD-01). 터치를 통과시키는 막에서는 어차피 닿지 않는다. */
    onPickWord: ((TranslatedItem) -> Unit)? = null,
) {
    val colors = OverlayTheme.colors
    val noRipple = remember { MutableInteractionSource() }
    val measurer = rememberTextMeasurer()
    val density = LocalDensity.current

    BoxWithConstraints(
        modifier = Modifier
            .fillMaxSize()
            .clickable(interactionSource = noRipple, indication = null, onClick = onDismiss),
    ) {
        val widthPx = constraints.maxWidth.toFloat()
        val heightPx = constraints.maxHeight.toFloat()
        val pad = with(density) { 3.dp.toPx() }
        // 글자 크기는 원문 줄 높이에서 화면 공통 기준으로 정한다 (#21).
        val targets = remember(items, heightPx) {
            OverlayFontPlan.targetSizes(
                items.map { it.lineHeight?.times(heightPx) },
                minPx = with(density) { MIN_SP.sp.toPx() },
                maxPx = with(density) { MAX_SP.sp.toPx() },
            )
        }
        // 막이 늘어나도 아래 막과 겹치지 않게 막마다 늘릴 수 있는 한계를 미리 구한다 (#215).
        // 번역하지 않고 남는 글자(obstacles)도 막는다: 늘어난 막이 그 글자를 덮으면 안 된다 (#226).
        val allBoxes = remember(items, obstacles, widthPx, heightPx) {
            val raw = (items.map { it.bounds } + obstacles).map { r ->
                if (r == null) {
                    null
                } else {
                    // 여백 없는 원문 영역으로 이웃을 찾는다: 여백 낀 상자끼리 비교하면 겹침이 한계에 가려진다 (#230).
                    val b = paddedBox(r, widthPx, heightPx, 0f)
                    floatArrayOf(b.left, b.top, b.left + b.width, b.top + b.height)
                }
            }
            // 원문 영역끼리 서로 파고들면(기울어진 줄 등) 겹친 구간의 가운데에서 잘라 막이 서로 덮지 않게 한다 (#230).
            OverlayFontPlan.resolveOverlaps(raw)
        }
        val growLimits = remember(allBoxes, heightPx) {
            OverlayFontPlan.growLimits(allBoxes, heightPx, gapPx = pad * 1.25f).take(items.size)
        }
        // 오른쪽에 다른 막이 없으면 그쪽으로 넓혀 줄바꿈을 줄인다 (#226).
        val growRights = remember(allBoxes, widthPx) {
            val neighbors = OverlayFontPlan.growLimitsRight(allBoxes, widthPx - pad, gapPx = pad)
            // 같은 단의 오른쪽 끝, 원래 너비의 1.5배를 넘지 않게 더 죈다 (#230).
            items.indices.map { OverlayFontPlan.columnLimitRight(allBoxes, it, tolerancePx = widthPx * 0.05f, neighborLimit = neighbors[it]) }
        }
        for ((index, item) in items.withIndex()) {
            val region = item.bounds ?: continue
            val text = item.translated.orEmpty()
            // 막 뒤로 비치는 원문과 구분되게 약한 어두운 그림자를 둔다 (#252).
            val style = OverlayTheme.translated.copy(
                color = if (refining) Color.White.copy(alpha = 0.75f) else Color.White,
                shadow = Shadow(Color.Black, Offset(0f, 1f), 3f),
            )
            // 여백(pad)을 붙인 막이 아래 막과 겹치지 않게, 처음 높이부터 아래 막 위까지로 제한한다.
            // 원문 자체 높이보다는 줄이지 않는다 (#230).
            val resolved = allBoxes[index]
            val (padTop, padBottom) = OverlayFontPlan.verticalPads(allBoxes, index, pad)
            val padded = if (resolved == null) {
                paddedBox(region, widthPx, heightPx, pad)
            } else {
                val l = (resolved[0] - pad).coerceAtLeast(0f)
                val t = (resolved[1] - padTop).coerceAtLeast(0f)
                val r = (resolved[2] + pad).coerceAtMost(widthPx)
                val b = (resolved[3] + padBottom).coerceAtMost(heightPx)
                PxBox(l, t, (r - l).coerceAtLeast(1f), (b - t).coerceAtLeast(1f))
            }
            val limit = growLimits[index]
            val startBox = if (limit < padded.top + padded.height) padded.copy(height = (limit - padded.top).coerceAtLeast(1f)) else padded
            // 원문 흐름을 따른다: 짧은 한 줄 라벨만 가운데, 나머지는 왼쪽 (#215).
            val align = if (OverlayFontPlan.centered(item.original.count { it == '\n' } + 1, (region.right - region.left))) TextAlign.Center else TextAlign.Start
            val fit = fitText(measurer, text, style, startBox, targets[index], density, limit, growRights[index])
            val box = fit.box
            val fontSp = fit.sp
            // 글자 크기를 정한 뒤 남는 세로 공간으로 줄 간격을 원문 줄 간격 쪽으로 벌린다 (#230). 크기 맞추기에는 영향이 없다.
            val originalLines = item.original.count { it == '\n' } + 1
            val lineRatio = spreadLineRatio(measurer, text, style, fit, density, originalPitchPx = (region.bottom - region.top) * heightPx / originalLines)
            if (com.example.translation_poc_app.BuildConfig.DEBUG) {
                android.util.Log.i("OverlayLayout", "#$index raw=(${padded.left.toInt()},${(region.top * heightPx).toInt()})-(${(region.right * widthPx).toInt()},${(region.bottom * heightPx).toInt()}) limit=${limit.toInt()} final=(${box.left.toInt()},${box.top.toInt()})-(${(box.left + box.width).toInt()},${(box.top + box.height).toInt()}) sp=${"%.1f".format(fontSp)} target=${"%.1f".format(with(density) { targets[index].toSp().value })} lh=${"%.1f".format((item.lineHeight ?: 0f) * heightPx)} chars=${text.length}")
            }
            Box(
                modifier = Modifier
                    .offset { IntOffset(box.left.roundToInt(), box.top.roundToInt()) }
                    .size(
                        with(density) { box.width.toDp() },
                        with(density) { box.height.toDp() },
                    )
                    .clip(RoundedCornerShape(6.dp))
                    .background(BoxColor)
                    .then(if (refining) Modifier.border(1.5.dp, colors.primary, RoundedCornerShape(6.dp)) else Modifier)
                    .then(
                        if (onPickWord != null) {
                            Modifier.combinedClickable(
                                interactionSource = noRipple,
                                indication = null,
                                onClick = onDismiss,
                                onLongClick = { onPickWord(item) },
                            )
                        } else {
                            Modifier
                        },
                    )
                    .padding(horizontal = 3.dp, vertical = 1.5.dp),
                contentAlignment = Alignment.Center,
            ) {
                BasicText(
                    text,
                    style = style.copy(fontSize = fontSp.sp, lineHeight = (fontSp * lineRatio).sp, textAlign = align),
                    modifier = Modifier.fillMaxWidth(),
                    overflow = TextOverflow.Clip,
                )
            }
        }
        // 아직 번역 중인 글자: 자리만 먼저 보여 주고 숨 쉬듯 깜빡여 불러오는 중임을 알린다.
        if (pending.isNotEmpty()) {
            val pulse by rememberInfiniteTransition(label = "pending").animateFloat(
                // 진폭을 작게 둔다: 번역 중 화면 이동 감시(지문)가 이 깜빡임을 화면 변화로 보지 않게 (OverlayController).
                initialValue = 0.2f,
                targetValue = 0.34f,
                animationSpec = infiniteRepeatable(tween(PULSE_MS, easing = FastOutSlowInEasing), RepeatMode.Reverse),
                label = "pendingPulse",
            )
            for (region in pending) {
                val box = paddedBox(region, widthPx, heightPx, with(density) { 2.dp.toPx() })
                Box(
                    modifier = Modifier
                        .offset { IntOffset(box.left.roundToInt(), box.top.roundToInt()) }
                        .size(with(density) { box.width.toDp() }, with(density) { box.height.toDp() })
                        .clip(RoundedCornerShape(6.dp))
                        .background(colors.primary.copy(alpha = pulse))
                        .border(1.dp, colors.primary.copy(alpha = 0.6f), RoundedCornerShape(6.dp)),
                )
            }
        }
        if (pending.isEmpty() && items.isNotEmpty()) {
            // 안내 띠가 번역 막(게임 대사 등 화면 아래의 번역)을 가리지 않게 자리를 고른다 (#256).
            val navBottom = WindowInsets.navigationBars.getBottom(density).toFloat()
            val statusTop = WindowInsets.statusBars.getTop(density).toFloat()
            val spot = remember(allBoxes, widthPx, heightPx, navBottom, statusTop) {
                OverlayHint.spot(
                    allBoxes, widthPx, heightPx,
                    pillWidth = minOf(widthPx * 0.8f, with(density) { 280.dp.toPx() }),
                    pillHeight = with(density) { 32.dp.toPx() },
                    bottomInset = navBottom, topInset = statusTop,
                    margin = with(density) { 24.dp.toPx() },
                )
            }
            if (spot != HintSpot.HIDDEN) {
                BasicText(
                    stringResource(R.string.result_overlay_hint),
                    style = OverlayTheme.caption.copy(color = Color.White),
                    modifier = Modifier
                        .align(if (spot == HintSpot.BOTTOM) Alignment.BottomCenter else Alignment.TopCenter)
                        .then(if (spot == HintSpot.BOTTOM) Modifier.windowInsetsPadding(WindowInsets.navigationBars) else Modifier.windowInsetsPadding(WindowInsets.statusBars))
                        .padding(if (spot == HintSpot.BOTTOM) PaddingValues(bottom = 24.dp) else PaddingValues(top = 24.dp))
                        .clip(RoundedCornerShape(50))
                        .background(colors.onSurface.copy(alpha = 0.8f))
                        .padding(horizontal = 14.dp, vertical = 6.dp),
                )
            }
        }
    }
}

private const val PULSE_MS = 700

internal data class PxBox(val left: Float, val top: Float, val width: Float, val height: Float)

/** 비율 영역 → 창 픽셀 상자. 글자가 막에 꽉 붙지 않게 [pad]만큼 넓히고 화면 안으로 자른다. */
internal fun paddedBox(region: NormalizedRegion, widthPx: Float, heightPx: Float, pad: Float): PxBox {
    val left = (region.left * widthPx - pad).coerceAtLeast(0f)
    val top = (region.top * heightPx - pad).coerceAtLeast(0f)
    val right = (region.right * widthPx + pad).coerceAtMost(widthPx)
    val bottom = (region.bottom * heightPx + pad).coerceAtMost(heightPx)
    return PxBox(left, top, (right - left).coerceAtLeast(1f), (bottom - top).coerceAtLeast(1f))
}

private class Fit(val box: PxBox, val sp: Float)

/**
 * 줄 간격(글자 크기 대비)을 정한다 (#230). 글자 크기는 [LINE_HEIGHT_RATIO]로 이미 들어맞게 정했으니, 막에 남는 세로 공간을
 * 줄 수로 나눠 간격을 벌리되 원문 줄 간격([originalPitchPx])과 [MAX_LINE_RATIO]배를 넘지 않는다.
 */
private fun spreadLineRatio(measurer: TextMeasurer, text: String, style: TextStyle, fit: Fit, density: Density, originalPitchPx: Float): Float {
    val fontPx = with(density) { fit.sp.sp.toPx() }
    if (fontPx <= 0f) return LINE_HEIGHT_RATIO
    val innerW = (fit.box.width - with(density) { 6.dp.toPx() }).coerceAtLeast(1f).toInt()
    val sp = fit.sp.sp
    val lines = measurer.measure(
        text,
        style.copy(fontSize = sp, lineHeight = sp * LINE_HEIGHT_RATIO, textAlign = TextAlign.Start),
        constraints = Constraints(maxWidth = innerW),
    ).lineCount.coerceAtLeast(1)
    val avail = (fit.box.height - with(density) { 3.dp.toPx() }).coerceAtLeast(1f)
    val max = minOf(originalPitchPx / fontPx, MAX_LINE_RATIO)
    return (avail / lines / fontPx).coerceIn(LINE_HEIGHT_RATIO, maxOf(max, LINE_HEIGHT_RATIO))
}

/**
 * [target]px 글자가 상자에 들어가면 그대로, 안 들어가면 [OverlayFontPlan.SHRINK_FLOOR]까지만 줄여 본다.
 * 그래도 안 들어가면 상자를 [growLimit](아래 막과 겹치지 않는 한계)까지 늘려 같은 크기로 다시 맞춰 보고,
 * 그래도 안 들어가면 [OverlayFontPlan.CONSTRAINED_FLOOR]까지 더 줄인다. 막끼리 겹치는 것이 크기가 조금 작은 것보다 나쁘다 (#215).
 */
private fun fitText(
    measurer: TextMeasurer,
    text: String,
    style: TextStyle,
    box: PxBox,
    target: Float,
    density: Density,
    growLimit: Float,
    /** 오른쪽으로 늘릴 수 있는 한계(x, px). 옆에 다른 막이 없으면 화면 끝 근처 (#226). */
    growRight: Float = box.left + box.width,
): Fit {
    // 막 안쪽 여백(가로 8dp, 세로 4dp)을 뺀 공간.
    val vPad = with(density) { 3.dp.toPx() }
    val hPad = with(density) { 6.dp.toPx() }
    fun neededAt(px: Float, width: Float): Float {
        val sp = with(density) { px.toSp() }
        val innerW = (width - hPad).coerceAtLeast(1f).toInt()
        return measurer.measure(text, style.copy(fontSize = sp, lineHeight = sp * LINE_HEIGHT_RATIO, textAlign = TextAlign.Start), constraints = Constraints(maxWidth = innerW)).size.height.toFloat()
    }
    fun sizeAt(floor: Float, i: Int, steps: Int) = target * (1f - (1f - floor) * i / steps)
    val steps = 6
    val maxWidth = (growRight - box.left).coerceAtLeast(box.width)
    // 1) 같은 높이에서 글자 크기를 SHRINK_FLOOR까지 줄여 보되, 크기마다 먼저 오른쪽으로 넓혀 본다.
    //    같은 크기로 더 적은 줄에 들어가는 게 글자를 줄이는 것보다 낫다 (#226).
    for (i in 0..steps) {
        val px = sizeAt(OverlayFontPlan.SHRINK_FLOOR, i, steps)
        val avail = (box.height - vPad).coerceAtLeast(1f)
        // 원래 폭에서 들어가면 그대로, 최대 폭에서도 안 들어가면 다음(더 작은) 크기로.
        if (neededAt(px, box.width) <= avail) return Fit(box, with(density) { px.toSp() }.value)
        if (maxWidth <= box.width || neededAt(px, maxWidth) > avail) continue
        // 들어가는 가장 좁은 폭을 찾는다 (필요한 만큼만 넓힌다).
        var lo = box.width
        var hi = maxWidth
        repeat(8) {
            val mid = (lo + hi) / 2f
            if (neededAt(px, mid) <= avail) hi = mid else lo = mid
        }
        return Fit(box.copy(width = hi.coerceAtMost(maxWidth)), with(density) { px.toSp() }.value)
    }
    // 이후는 가로로 한계까지 넓힌 상자에서 아래로 늘려 본다.
    val wide = box.copy(width = maxWidth)
    val maxHeight = (growLimit - box.top).coerceAtLeast(box.height)
    // 2) 늘릴 수 있는 만큼 늘린 상자에서 SHRINK_FLOOR 크기로.
    val floorPx = target * OverlayFontPlan.SHRINK_FLOOR
    val needed = neededAt(floorPx, maxWidth)
    if (needed + vPad <= maxHeight) {
        return Fit(wide.copy(height = (needed + vPad).coerceAtLeast(box.height)), with(density) { floorPx.toSp() }.value)
    }
    // 3) 한계까지 늘린 상자에서 CONSTRAINED_FLOOR까지 더 줄인다. 그래도 안 들어가면 맨 작은 크기로 자른다.
    val grown = wide.copy(height = maxHeight)
    for (i in 1..steps) {
        val px = floorPx - (floorPx - target * OverlayFontPlan.CONSTRAINED_FLOOR) * i / steps
        if (neededAt(px, maxWidth) <= (maxHeight - vPad).coerceAtLeast(1f)) return Fit(grown, with(density) { px.toSp() }.value)
    }
    return Fit(grown, with(density) { (target * OverlayFontPlan.CONSTRAINED_FLOOR).toSp() }.value)
}
