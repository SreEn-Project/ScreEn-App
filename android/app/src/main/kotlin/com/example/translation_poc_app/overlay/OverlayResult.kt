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
import androidx.compose.ui.graphics.Color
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
    val drawable = items.filter { !it.translated.isNullOrBlank() && it.bounds != null }
    val columns = drawable.filter { it.vertical }
    for (item in drawable) {
        // 세로쓰기 여러 열을 가로로 가로질러 잘못 읽은 글은 이미 열로 읽혔다. 막을 두면 열의 막을 토막 낸다 (Q05).
        if (!item.vertical && columns.sumOf { coveredShare(item.bounds!!, it.bounds!!).toDouble() } >= CROSS_READ_OVERLAP) continue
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
private const val CROSS_READ_OVERLAP = 0.5

/** [a]의 넓이 중 [b]에 덮인 비율. */
private fun coveredShare(a: NormalizedRegion, b: NormalizedRegion): Float {
    val area = (a.right - a.left) * (a.bottom - a.top)
    val smaller = minOf(area, (b.right - b.left) * (b.bottom - b.top))
    return if (area <= 0f) 0f else overlapRatio(a, b) * smaller / area
}

/** 겹친 넓이 / 둘 중 작은 영역의 넓이. */
internal fun overlapRatio(a: NormalizedRegion, b: NormalizedRegion): Float {
    val w = minOf(a.right, b.right) - maxOf(a.left, b.left)
    val h = minOf(a.bottom, b.bottom) - maxOf(a.top, b.top)
    if (w <= 0f || h <= 0f) return 0f
    val smaller = minOf((a.right - a.left) * (a.bottom - a.top), (b.right - b.left) * (b.bottom - b.top))
    return if (smaller <= 0f) 0f else w * h / smaller
}

/** 막 색. 밝은 막은 뒤의 원문이 비쳐 읽기 어렵다 (D-106). */
private val BoxColor = Color.Black
private const val MAX_SP = 40
private const val MIN_SP = 6

/**
 * 원문 위에 덮기 (NA-22): 인식한 글자 영역마다 검은 막을 깔고 그 위에 번역문을 흰 글자로 보여 준다.
 * 터치를 통과시키는 창은 Android 12+가 불투명도를 0.8로 제한하므로 막 자체는 불투명으로 두고 창 상한만 적용한다 (#252).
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
        val placements = remember(items, obstacles, widthPx, heightPx) {
            planOverlay(
                items, obstacles, widthPx, heightPx,
                pad = with(density) { 3.dp.toPx() },
                minPx = with(density) { MIN_SP.sp.toPx() },
                maxPx = with(density) { MAX_SP.sp.toPx() },
                measure = overlayMeasure(measurer, density),
            ).also { plan ->
                if (com.example.translation_poc_app.BuildConfig.DEBUG) {
                    items.zip(plan).forEach { (item, p) ->
                        android.util.Log.i("OverlayLayout", "$p lines=${item.lineCount} vertical=${item.vertical} chars=${item.translated?.length}")
                    }
                }
            }
        }
        val style = OverlayTheme.translated.copy(color = if (refining) Color.White.copy(alpha = 0.75f) else Color.White)
        for ((item, placement) in items.zip(placements)) {
            if (placement == null) continue
            val box = placement.box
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
                    placement.text,
                    style = with(density) {
                        style.copy(
                            fontSize = placement.fontPx.toSp(),
                            lineHeight = (placement.fontPx * placement.lineRatio).toSp(),
                            textAlign = if (placement.centered) TextAlign.Center else TextAlign.Start,
                        )
                    },
                    modifier = Modifier.fillMaxWidth(),
                    overflow = if (placement.ellipsis) TextOverflow.Ellipsis else TextOverflow.Clip,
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
            val spot = remember(placements, widthPx, heightPx, navBottom, statusTop) {
                val covered = placements.mapNotNull { it?.box } + obstacles.map { paddedBox(it, widthPx, heightPx, 0f) }
                OverlayHint.spot(
                    covered.map { floatArrayOf(it.left, it.top, it.left + it.width, it.top + it.height) }, widthPx, heightPx,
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

/** Compose로 글을 잰다. 줄 간격은 [OverlayFontPlan.LINE_HEIGHT_RATIO]. */
internal fun overlayMeasure(measurer: TextMeasurer, density: Density): OverlayMeasure = object : OverlayMeasure {
    private fun style(fontPx: Float): TextStyle {
        val sp = with(density) { fontPx.toSp() }
        return OverlayTheme.translated.copy(fontSize = sp, lineHeight = sp * OverlayFontPlan.LINE_HEIGHT_RATIO, textAlign = TextAlign.Start)
    }

    override fun size(text: String, fontPx: Float, innerWidth: Int): TextSize {
        val result = measurer.measure(text, style(fontPx), constraints = Constraints(maxWidth = innerWidth))
        return TextSize(result.size.height.toFloat(), result.lineCount)
    }

    override fun positions(text: String, fontPx: Float): FloatArray {
        // 줄바꿈 문자가 있으면 둘째 줄부터 위치가 0으로 돌아가므로 한 줄로 바꿔 잰다.
        val line = measurer.measure(text.replace('\n', ' '), style(fontPx), softWrap = false)
        return FloatArray(text.length + 1) { line.getHorizontalPosition(it, usePrimaryDirection = true) }
    }
}
