package com.example.translation_poc_app.overlay

import android.content.Context
import android.content.res.Configuration
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.text.BasicText
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.Immutable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.runtime.staticCompositionLocalOf
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalConfiguration
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.Font
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.example.translation_poc_app.R
import com.example.translation_poc_app.data.settings.ThemeChoice

/**
 * 오버레이 색 토큰. 라이트 · 다크는 앱에서 고른 테마를 따른다 ([OverlayAppearance]). 값은 res/values(-night)/colors.xml → docs/design.md와 같다.
 * 오버레이 코드에서 색 값을 직접 쓰지 않고 [OverlayTheme.colors]로만 가져온다.
 */
@Immutable
data class OverlayColors(
    val primary: Color,
    val onPrimary: Color,
    val primaryContainer: Color,
    val onPrimaryContainer: Color,
    val background: Color,
    val surface: Color,
    val onSurface: Color,
    val onSurfaceVariant: Color,
    val outline: Color,
    /** 칸 · 구역 띠 배경 (surface2). */
    val surfaceMuted: Color,
    /** 목록에서 고른 줄의 연한 초록. */
    val selectedRow: Color,
    /** 줄 사이 옅은 구분선. */
    val divider: Color,
    val error: Color,
    val errorContainer: Color,
    val warn: Color,
    val warnContainer: Color,
    val sky: Color,
    val skyContainer: Color,
    val butter: Color,
    val butterContainer: Color,
    val scrim: Color,
    val shadow: Color,
)

/** 앱에서 고른 테마. [OverlayController]가 설정을 받을 때마다 바꾸고, 떠 있는 창은 바로 다시 그린다. */
object OverlayAppearance {
    var theme by mutableStateOf(ThemeChoice.LIGHT)
}

/** [theme]의 색 리소스(values · values-night)를 읽는 컨텍스트. 시스템을 따르면 그대로 쓴다. */
fun Context.themed(theme: ThemeChoice): Context {
    if (theme == ThemeChoice.SYSTEM) return this
    val night = if (theme == ThemeChoice.DARK) Configuration.UI_MODE_NIGHT_YES else Configuration.UI_MODE_NIGHT_NO
    val config = Configuration(resources.configuration)
    config.uiMode = (config.uiMode and Configuration.UI_MODE_NIGHT_MASK.inv()) or night
    return createConfigurationContext(config)
}

private val LocalOverlayColors = staticCompositionLocalOf<OverlayColors> { error("OverlayTheme 밖에서 사용") }

object OverlayTheme {
    val colors: OverlayColors
        @Composable get() = LocalOverlayColors.current

    /** 제목 18 SemiBold, 본문 15, 보조 13 (design.md "글자"). 오버레이는 가독성을 위해 번역문을 16으로 키운다. */
    val title = TextStyle(fontSize = 18.sp, fontWeight = FontWeight.SemiBold)
    val body = TextStyle(fontSize = 15.sp)
    val translated = TextStyle(fontSize = 16.sp, lineHeight = 23.sp)
    val caption = TextStyle(fontSize = 13.sp, lineHeight = 18.sp)
    val label = TextStyle(fontSize = 14.sp, fontWeight = FontWeight.SemiBold)
    val badge = TextStyle(fontSize = 12.sp, fontWeight = FontWeight.SemiBold)
}

@Composable
fun OverlayTheme(content: @Composable () -> Unit) {
    val base = LocalContext.current
    val configuration = LocalConfiguration.current
    val theme = OverlayAppearance.theme
    val context = remember(base, configuration, theme) { base.themed(theme) }
    fun color(id: Int) = Color(context.getColor(id))
    val colors = OverlayColors(
        primary = color(R.color.brand_primary),
        onPrimary = color(R.color.brand_on_primary),
        primaryContainer = color(R.color.brand_primary_container),
        onPrimaryContainer = color(R.color.brand_on_primary_container),
        background = color(R.color.brand_background),
        surface = color(R.color.brand_surface),
        onSurface = color(R.color.brand_on_surface),
        onSurfaceVariant = color(R.color.brand_on_surface_variant),
        outline = color(R.color.brand_outline),
        surfaceMuted = color(R.color.brand_surface_muted),
        selectedRow = color(R.color.brand_selected_row),
        divider = color(R.color.brand_divider),
        error = color(R.color.brand_error),
        errorContainer = color(R.color.brand_error_container),
        warn = color(R.color.brand_warn),
        warnContainer = color(R.color.brand_warn_container),
        sky = color(R.color.brand_sky),
        skyContainer = color(R.color.brand_sky_container),
        butter = color(R.color.brand_butter),
        butterContainer = color(R.color.brand_butter_container),
        scrim = color(R.color.overlay_scrim),
        shadow = color(R.color.overlay_shadow),
    )
    CompositionLocalProvider(LocalOverlayColors provides colors, content = content)
}

/**
 * Material Symbols Rounded 선 아이콘 (design.md "아이콘", Flutter 화면과 같은 글꼴).
 * res/font/material_symbols_rounded.ttf는 아래 글자만 남기고 FILL 0 · wght 400 · opsz 24로 고정한 부분 글꼴이다.
 * 아이콘을 늘리면 글꼴도 다시 만들어야 한다 (만드는 법: docs/decisions.md D-025).
 */
enum class Symbol(val codepoint: Int) {
    FULLSCREEN(0xe5d0),
    CROP(0xe3be),
    PUSH_PIN(0xf10d),
    EDIT(0xf097),
    TRANSLATE(0xe8e2),
    CONTENT_COPY(0xe14d),
    CHECK(0xe668),
    CLOSE(0xe5cd),
    AUTO_AWESOME(0xe65f),
    ERROR(0xf8b6),
    VISIBILITY_OFF(0xe8f5),
    VIEW_LIST(0xe8ef),
    NOTES(0xe26c),
    FLIP_TO_FRONT(0xe883),
    SETTINGS(0xe8b8),
}

private val SymbolsFont = FontFamily(Font(R.font.material_symbols_rounded))

@Composable
fun SymbolIcon(symbol: Symbol, color: Color, modifier: Modifier = Modifier, size: Dp = 24.dp) {
    // 글꼴 크기가 사용자 글자 크기 설정을 따라 커지지 않도록 dp → sp를 직접 바꾼다.
    val fontSize = with(LocalDensity.current) { size.toSp() }
    Box(modifier.size(size), contentAlignment = Alignment.Center) {
        BasicText(
            text = String(Character.toChars(symbol.codepoint)),
            style = TextStyle(
                color = color,
                fontFamily = SymbolsFont,
                fontSize = fontSize,
                lineHeight = fontSize,
                textAlign = TextAlign.Center,
            ),
        )
    }
}
