package com.example.translation_poc_app.quality

import android.content.Context
import androidx.compose.ui.text.TextMeasurer
import androidx.compose.ui.text.font.createFontFamilyResolver
import androidx.compose.ui.unit.Density
import androidx.compose.ui.unit.LayoutDirection
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.example.translation_poc_app.overlay.MaskColors
import com.example.translation_poc_app.overlay.overlayItems
import com.example.translation_poc_app.overlay.overlayMeasure
import com.example.translation_poc_app.overlay.planOverlay
import com.example.translation_poc_app.translate.TranslationOutcome
import org.json.JSONArray
import org.json.JSONObject

/**
 * 덮어쓰기 막의 자리와 글자 크기를 화면에 그리지 않고 계산한다 (NA-22). 계산은 앱의 [planOverlay]다.
 * `OverlayResult`의 여백(3dp)이나 최소 · 최대 글자 크기(6 · 40sp)를 바꾸면 여기도 같이 고친다.
 */
internal class OverlayProbe(context: Context) {
    // 기기가 달라도 같은 값이 나오게 화면 밀도를 자료를 찍은 에뮬레이터(420dpi)로 고정한다.
    private val density = Density(2.625f, 1f)
    private val measure = overlayMeasure(TextMeasurer(createFontFamilyResolver(context), density, LayoutDirection.Ltr), density)

    fun measure(outcome: TranslationOutcome.Translated, width: Float, height: Float): JSONArray {
        val items = overlayItems(outcome.items)
        val pad = with(density) { 3.dp.toPx() }
        val placements = planOverlay(
            items, outcome.obstacles, width, height, pad,
            minPx = with(density) { 6.sp.toPx() }, maxPx = with(density) { 40.sp.toPx() }, measure,
        )
        return JSONArray(items.zip(placements).map { (item, placement) ->
            val box = placement!!.box
            val text = item.translated.orEmpty()
            // 말줄임표로 줄인 막도 글 전체 높이로 재서 "잘림"에 잡힌다.
            val needed = measure(text, placement.fontPx, (box.width - pad * 2).coerceAtLeast(1f).toInt()).height
            JSONObject()
                .put("box", JSONArray(listOf(box.left, box.top, box.left + box.width, box.top + box.height).map { it.toDouble() }))
                .put("font", placement.fontPx.toDouble()).put("target", placement.targetPx.toDouble())
                .put("needed", needed.toDouble()).put("room", (box.height - pad).toDouble()).put("text", text)
                .put("ellipsis", placement.ellipsis).put("centered", placement.centered).put("lines", item.lineCount)
                .put("vertical", item.vertical).put("colored", MaskColors.of(outcome.backgrounds[item.bounds]) != MaskColors.DEFAULT)
        })
    }
}
