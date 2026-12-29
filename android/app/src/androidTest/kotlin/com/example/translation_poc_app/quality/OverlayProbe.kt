package com.example.translation_poc_app.quality

import android.content.Context
import androidx.compose.ui.text.TextMeasurer
import androidx.compose.ui.text.font.createFontFamilyResolver
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.Constraints
import androidx.compose.ui.unit.Density
import androidx.compose.ui.unit.LayoutDirection
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.example.translation_poc_app.overlay.OverlayFontPlan
import com.example.translation_poc_app.overlay.OverlayTheme
import com.example.translation_poc_app.overlay.PxBox
import com.example.translation_poc_app.overlay.fitBox
import com.example.translation_poc_app.overlay.overlayItems
import com.example.translation_poc_app.overlay.paddedBox
import com.example.translation_poc_app.translate.TranslationOutcome
import org.json.JSONArray
import org.json.JSONObject

/**
 * 덮어쓰기 막의 자리와 글자 크기를 화면에 그리지 않고 계산한다 (NA-22).
 * 막 하나를 맞추는 계산은 앱의 [fitBox]다. 그 앞의 상자 준비는 `OverlayResult` 컴포저블 안에 있어 부를 수 없으므로 같은 순서로 옮겨 적었다.
 * `OverlayResult`의 준비 순서나 여백(3dp · 1.5dp), 줄 간격 1.1을 바꾸면 여기도 같이 고친다.
 */
internal class OverlayProbe(context: Context) {
    // 기기가 달라도 같은 값이 나오게 화면 밀도를 자료를 찍은 에뮬레이터(420dpi)로 고정한다.
    private val density = Density(2.625f, 1f)
    private val measurer = TextMeasurer(createFontFamilyResolver(context), density, LayoutDirection.Ltr)

    private fun height(text: String, fontPx: Float, innerWidth: Int): Float {
        val sp = with(density) { fontPx.toSp() }
        val style = OverlayTheme.translated.copy(fontSize = sp, lineHeight = sp * 1.1f, textAlign = TextAlign.Start)
        return measurer.measure(text, style, constraints = Constraints(maxWidth = innerWidth)).size.height.toFloat()
    }

    fun measure(outcome: TranslationOutcome.Translated, width: Float, height: Float): JSONArray {
        val items = overlayItems(outcome.items)
        val pad = with(density) { 3.dp.toPx() }
        val hPad = with(density) { 6.dp.toPx() }
        val vPad = with(density) { 3.dp.toPx() }
        val targets = OverlayFontPlan.targetSizes(items.map { it.lineHeight?.times(height) }, minPx = with(density) { 6.sp.toPx() }, maxPx = with(density) { 40.sp.toPx() })
        val boxes = OverlayFontPlan.resolveOverlaps(
            (items.map { it.bounds } + outcome.obstacles).map { r ->
                r?.let { paddedBox(it, width, height, 0f) }?.let { floatArrayOf(it.left, it.top, it.left + it.width, it.top + it.height) }
            },
        )
        val growDown = OverlayFontPlan.growLimits(boxes, height, gapPx = pad * 1.25f)
        val neighbors = OverlayFontPlan.growLimitsRight(boxes, width - pad, gapPx = pad)
        return JSONArray(items.mapIndexed { i, item ->
            val b = boxes[i]!!
            val (top, bottom) = OverlayFontPlan.verticalPads(boxes, i, pad)
            val l = (b[0] - pad).coerceAtLeast(0f)
            val t = (b[1] - top).coerceAtLeast(0f)
            val padded = PxBox(l, t, ((b[2] + pad).coerceAtMost(width) - l).coerceAtLeast(1f), ((b[3] + bottom).coerceAtMost(height) - t).coerceAtLeast(1f))
            val start = if (growDown[i] < padded.top + padded.height) padded.copy(height = (growDown[i] - padded.top).coerceAtLeast(1f)) else padded
            val growRight = OverlayFontPlan.columnLimitRight(boxes, i, tolerancePx = width * 0.05f, neighborLimit = neighbors[i])
            val text = item.translated.orEmpty()
            val fit = fitBox(start, targets[i], growDown[i], growRight, hPad, vPad) { px, inner -> height(text, px, inner) }
            val needed = height(text, fit.fontPx, (fit.box.width - hPad).coerceAtLeast(1f).toInt())
            JSONObject()
                .put("box", JSONArray(listOf(fit.box.left, fit.box.top, fit.box.left + fit.box.width, fit.box.top + fit.box.height).map { it.toDouble() }))
                .put("font", fit.fontPx.toDouble()).put("target", targets[i].toDouble())
                .put("needed", needed.toDouble()).put("room", (fit.box.height - vPad).toDouble()).put("text", text)
        })
    }
}
