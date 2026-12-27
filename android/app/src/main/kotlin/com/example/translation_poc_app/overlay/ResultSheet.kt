package com.example.translation_poc_app.overlay

import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.tween
import androidx.compose.foundation.background
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.draw.alpha
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ColumnScope
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.navigationBars
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.layout.windowInsetsPadding
import androidx.compose.foundation.gestures.detectTapGestures
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.itemsIndexed
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicText
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.text.TextLayoutResult
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.platform.LocalConfiguration
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.compose.ui.draw.shadow
import com.example.translation_poc_app.R
import com.example.translation_poc_app.data.settings.ResultDisplay
import com.example.translation_poc_app.translate.ItemStatus
import com.example.translation_poc_app.translate.TranslatedItem
import com.example.translation_poc_app.translate.TranslationError
import com.example.translation_poc_app.translate.TranslationOutcome
import kotlinx.coroutines.delay
import java.util.Locale

/**
 * O-05 번역 결과 목록 (NA-19): 흰 하단 시트(상단 28dp)에 원문 · 번역문 카드.
 * 바깥(어두운 부분)을 누르거나 뒤로 가기로 닫는다. 결과가 없으면 같은 시트에 안내를 보여 준다.
 */
@Composable
internal fun ResultSheet(
    outcome: TranslationOutcome,
    display: ResultDisplay,
    onDismiss: () -> Unit,
    onCopy: (String) -> Unit,
    /** 원문의 단어를 탭했다 (AD-01). null이면 단어를 고를 수 없다. */
    onWord: ((WordTarget) -> Unit)? = null,
    /** "단어 저장"을 눌렀다: 고른 항목의 원문 · 번역을 채운 편집 화면으로. null이면 버튼이 없다. */
    onAdd: ((TranslatedItem) -> Unit)? = null,
    /** "다시 번역"을 눌렀다: 화면을 다시 읽어 번역한다. null이면 버튼이 없다. */
    onRetranslate: (() -> Unit)? = null,
) {
    val colors = OverlayTheme.colors
    val noRipple = remember { MutableInteractionSource() }
    if (outcome !is TranslationOutcome.Translated) {
        // 결과가 없을 때는 시트 대신 아래에 떠 있는 작은 안내 카드 (새 시안 "번역 오류" 4종). 뒤는 어둡게 하지 않는다.
        Box(
            modifier = Modifier
                .fillMaxSize()
                .clickable(interactionSource = noRipple, indication = null, onClick = onDismiss),
            contentAlignment = Alignment.BottomCenter,
        ) {
            when (outcome) {
                TranslationOutcome.SecureScreen -> MessageCard(
                    Symbol.VISIBILITY_OFF, MessageTone.ERROR,
                    stringResource(R.string.result_secure_title), stringResource(R.string.result_secure_body), onDismiss,
                )
                TranslationOutcome.NoText -> MessageCard(
                    Symbol.TRANSLATE, MessageTone.WARN,
                    stringResource(R.string.result_no_text_title), stringResource(R.string.result_no_text_body), onDismiss,
                )
                TranslationOutcome.NoTextInRegion -> MessageCard(
                    Symbol.CROP, MessageTone.WARN,
                    stringResource(R.string.result_no_text_title), stringResource(R.string.result_no_text_region_body), onDismiss,
                )
                is TranslationOutcome.AlreadyInTarget -> MessageCard(
                    Symbol.CHECK, MessageTone.PRIMARY,
                    stringResource(R.string.result_already_target_title),
                    stringResource(R.string.result_already_target_body, languageName(outcome.targetLanguage)),
                    onDismiss,
                )
                is TranslationOutcome.Failed -> {
                    val (title, body) = translationFailureText(outcome.error)
                    MessageCard(Symbol.ERROR, failureTone(outcome.error), stringResource(title), stringResource(body), onDismiss)
                }
                is TranslationOutcome.Translated -> Unit
            }
        }
        return
    }
    val frame = Modifier
        .fillMaxSize()
        .background(colors.scrim)
        .clickable(interactionSource = noRipple, indication = null, onClick = onDismiss)
    Box(modifier = frame, contentAlignment = Alignment.BottomCenter) {
        SheetSurface(fullBleed = true) {
            ResultList(outcome, display, onDismiss, onCopy, onWord, onAdd, onRetranslate)
        }
    }
}

/** 안내 카드 색: 글자 없음 · 공간 부족은 경고, 캡처 막힘 · 그 밖 실패는 위험, 언어 모델 없음은 하늘, 네트워크는 버터. */
internal enum class MessageTone { WARN, ERROR, SKY, BUTTER, PRIMARY }

internal fun failureTone(error: TranslationError?): MessageTone = when (error) {
    TranslationError.Network -> MessageTone.BUTTER
    TranslationError.NotEnoughSpace -> MessageTone.WARN
    is TranslationError.ModelNotDownloaded -> MessageTone.SKY
    else -> MessageTone.ERROR
}

/** 아래에 떠 있는 안내 카드: 색 네모 아이콘 + 제목 · 설명 + 닫기. 카드 안을 눌러도 닫히지 않는다. */
@Composable
private fun MessageCard(symbol: Symbol, tone: MessageTone, title: String, body: String, onDismiss: () -> Unit) {
    val colors = OverlayTheme.colors
    val (fg, bg) = when (tone) {
        MessageTone.WARN -> colors.warn to colors.warnContainer
        MessageTone.ERROR -> colors.error to colors.errorContainer
        MessageTone.SKY -> colors.sky to colors.skyContainer
        MessageTone.BUTTER -> colors.butter to colors.butterContainer
        MessageTone.PRIMARY -> colors.onPrimaryContainer to colors.primaryContainer
    }
    val slide = remember { Animatable(1f) }
    LaunchedEffect(Unit) { slide.animateTo(0f, tween(220)) }
    val offsetPx = with(LocalDensity.current) { 60.dp.toPx() }
    val swallow = remember { MutableInteractionSource() }
    val shape = RoundedCornerShape(20.dp)
    Row(
        modifier = Modifier
            .graphicsLayer {
                translationY = slide.value * offsetPx
                alpha = 1f - slide.value
            }
            .windowInsetsPadding(WindowInsets.navigationBars)
            .padding(start = 12.dp, end = 12.dp, bottom = 20.dp)
            .fillMaxWidth()
            .shadow(16.dp, shape, ambientColor = colors.shadow, spotColor = colors.shadow)
            .clip(shape)
            .background(colors.surface)
            .clickable(interactionSource = swallow, indication = null) {}
            .padding(16.dp),
        verticalAlignment = Alignment.Top,
    ) {
        Box(
            modifier = Modifier.size(44.dp).clip(RoundedCornerShape(12.dp)).background(bg),
            contentAlignment = Alignment.Center,
        ) {
            SymbolIcon(symbol, fg, size = 22.dp)
        }
        Spacer(Modifier.width(14.dp))
        Column(Modifier.weight(1f).padding(top = 1.dp)) {
            BasicText(title, style = OverlayTheme.label.copy(color = colors.onSurface, fontSize = 15.sp, fontWeight = FontWeight.Bold))
            Spacer(Modifier.height(3.dp))
            BasicText(body, style = OverlayTheme.caption.copy(color = colors.onSurfaceVariant, fontSize = 12.5.sp))
        }
        PlainIconButton(Symbol.CLOSE, stringResource(R.string.result_close), colors.onSurfaceVariant, onDismiss)
    }
}

/** 아래에서 올라오는 흰 시트. 시트 안을 눌러도 닫히지 않는다. [fullBleed]면 좌우 · 아래 여백을 내용이 직접 정한다. */
@Composable
internal fun SheetSurface(
    fullBleed: Boolean = false,
    /** 입력 시트는 앱의 시트처럼 옅은 면 위에 흰 칸을 둔다. */
    muted: Boolean = false,
    content: @Composable ColumnScope.() -> Unit,
) {
    val colors = OverlayTheme.colors
    val shape = RoundedCornerShape(topStart = 22.dp, topEnd = 22.dp)
    val maxHeight = (LocalConfiguration.current.screenHeightDp * 0.75f).dp
    val slide = remember { Animatable(1f) }
    LaunchedEffect(Unit) { slide.animateTo(0f, tween(220)) }
    val offsetPx = with(LocalDensity.current) { 120.dp.toPx() }
    val swallow = remember { MutableInteractionSource() }
    Column(
        modifier = Modifier
            .graphicsLayer {
                translationY = slide.value * offsetPx
                alpha = 1f - slide.value
            }
            .fillMaxWidth()
            .heightIn(max = maxHeight)
            .clip(shape)
            .background(if (muted) colors.surfaceMuted else colors.surface)
            .clickable(interactionSource = swallow, indication = null) {}
            .windowInsetsPadding(WindowInsets.navigationBars)
            .padding(start = if (fullBleed) 0.dp else 20.dp, end = if (fullBleed) 0.dp else 20.dp, bottom = if (fullBleed) 0.dp else 20.dp),
    ) {
        // 손잡이
        Box(
            Modifier
                .padding(top = 10.dp, bottom = if (fullBleed) 0.dp else 12.dp)
                .align(Alignment.CenterHorizontally)
                .size(width = 36.dp, height = 4.dp)
                .clip(RoundedCornerShape(50))
                .background(colors.outline),
        )
        content()
    }
}

@Composable
private fun ColumnScope.ResultList(
    result: TranslationOutcome.Translated,
    display: ResultDisplay,
    onDismiss: () -> Unit,
    onCopy: (String) -> Unit,
    onWord: ((WordTarget) -> Unit)?,
    onAdd: ((TranslatedItem) -> Unit)?,
    onRetranslate: (() -> Unit)?,
) {
    val colors = OverlayTheme.colors
    // 문단형: 번역된 블록을 나누지 않고 한 문단으로 잇는다. 번역된 게 없으면 목록으로 보여 준다.
    val paragraph = if (display == ResultDisplay.PARAGRAPH) paragraphItem(result.items, result.targetLanguage) else null
    // "단어 저장"이 담을 항목. 고르기 전에는 번역된 첫 항목.
    var picked by remember { mutableStateOf<Int?>(null) }
    val selected = picked?.takeIf { result.items.getOrNull(it)?.translated != null }
        ?: result.items.indexOfFirst { it.translated != null }
    val target = paragraph ?: result.items.getOrNull(selected)
    var copied by remember { mutableStateOf(false) }
    LaunchedEffect(copied) {
        if (copied) {
            delay(1_500)
            copied = false
        }
    }

    // 머리글: 언어 방향 알약, 오른쪽에 전체 복사 · 닫기.
    Row(
        modifier = Modifier.fillMaxWidth().height(52.dp).padding(start = 20.dp, end = 12.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        val source = commonSource(result.items)
        BasicText(
            if (source == null) {
                stringResource(R.string.result_languages, languageName(result.targetLanguage))
            } else {
                stringResource(R.string.result_languages_from, languageName(source), languageName(result.targetLanguage))
            },
            style = OverlayTheme.badge.copy(color = colors.primary, fontSize = 11.sp, fontWeight = FontWeight.Bold),
            modifier = Modifier
                .clip(RoundedCornerShape(8.dp))
                .background(colors.primaryContainer)
                .padding(horizontal = 10.dp, vertical = 4.dp),
        )
        Spacer(Modifier.weight(1f))
        val copyLabel = stringResource(if (copied) R.string.result_copied else R.string.result_copy_all)
        Box(
            modifier = Modifier
                .size(36.dp)
                .clip(RoundedCornerShape(12.dp))
                .background(colors.primaryContainer)
                .pressable {
                    onCopy(paragraph?.translated ?: copyAllText(result.items))
                    copied = true
                }
                .semantics { contentDescription = copyLabel },
            contentAlignment = Alignment.Center,
        ) {
            SymbolIcon(if (copied) Symbol.CHECK else Symbol.CONTENT_COPY, colors.primary, size = 20.dp)
        }
        Spacer(Modifier.width(2.dp))
        PlainIconButton(Symbol.CLOSE, stringResource(R.string.result_close), colors.onSurfaceVariant, onDismiss)
    }
    BasicText(
        if (paragraph != null) stringResource(R.string.result_title) else stringResource(R.string.result_count, result.items.size),
        // 시안(2026-12-24): 띠를 깔지 않고 회색 글자만, 왼쪽은 구역 제목 위치(24).
        style = OverlayTheme.caption.copy(color = colors.onSurfaceVariant, fontWeight = FontWeight.SemiBold),
        modifier = Modifier.fillMaxWidth().padding(start = 24.dp, end = 24.dp, top = 12.dp, bottom = 8.dp),
    )

    LazyColumn(modifier = Modifier.weight(1f, fill = false).fillMaxWidth()) {
        if (paragraph != null) {
            item { ResultRow(paragraph, selected = true, paragraph = true, onSelect = {}, onWord = onWord) }
        } else {
            itemsIndexed(result.items) { index, item ->
                if (index > 0) Box(Modifier.fillMaxWidth().height(1.dp).background(colors.divider))
                ResultRow(item, selected = index == selected, paragraph = false, onSelect = { picked = index }, onWord = onWord)
            }
        }
        if (result.skipped > 0) {
            item {
                BasicText(
                    stringResource(R.string.result_skipped, result.skipped, languageName(result.targetLanguage)),
                    style = OverlayTheme.caption.copy(color = colors.onSurfaceVariant),
                    modifier = Modifier.padding(horizontal = 20.dp, vertical = 8.dp),
                )
            }
        }
    }
    Box(Modifier.fillMaxWidth().height(1.dp).background(colors.divider))

    Row(
        modifier = Modifier.fillMaxWidth().padding(start = 20.dp, end = 20.dp, top = 16.dp, bottom = 22.dp),
        horizontalArrangement = Arrangement.spacedBy(8.dp),
    ) {
        if (onAdd != null) {
            SheetButton(
                stringResource(R.string.result_save_word),
                filled = false,
                enabled = target?.translated != null,
                modifier = Modifier.weight(1f),
            ) { target?.let(onAdd) }
        }
        if (onRetranslate != null) {
            SheetButton(stringResource(R.string.result_retranslate), filled = true, modifier = Modifier.weight(1f), onClick = onRetranslate)
        }
    }
}

/** 결과 시트 아래 버튼: 높이 48, 모서리 14. [filled]면 주색 면, 아니면 주색 테두리. */
@Composable
private fun SheetButton(text: String, filled: Boolean, modifier: Modifier = Modifier, enabled: Boolean = true, onClick: () -> Unit) {
    val colors = OverlayTheme.colors
    val shape = RoundedCornerShape(14.dp)
    Box(
        modifier = modifier
            .alpha(if (enabled) 1f else 0.4f)
            .height(48.dp)
            .clip(shape)
            .background(if (filled) colors.primary else colors.surface)
            .border(1.5.dp, colors.primary, shape)
            .pressable(enabled = enabled, onClick = onClick),
        contentAlignment = Alignment.Center,
    ) {
        BasicText(
            text,
            style = OverlayTheme.caption.copy(color = if (filled) colors.onPrimary else colors.primary, fontWeight = FontWeight.Bold),
        )
    }
}

/** 결과 한 줄: 고름 표시 원 + 번역문(굵게) · 원문(회색 작은 글자). 누르면 "단어 저장"의 대상이 된다. */
@Composable
private fun ResultRow(
    item: TranslatedItem,
    selected: Boolean,
    paragraph: Boolean,
    onSelect: () -> Unit,
    onWord: ((WordTarget) -> Unit)?,
) {
    val colors = OverlayTheme.colors
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .background(if (selected) colors.selectedRow else colors.surface)
            .then(if (item.translated != null) Modifier.pressable(onClick = onSelect) else Modifier)
            .padding(horizontal = 20.dp, vertical = 14.dp),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(14.dp),
    ) {
        Box(
            modifier = Modifier
                .size(22.dp)
                .clip(CircleShape)
                .then(if (selected) Modifier.background(colors.primary) else Modifier.border(1.5.dp, colors.outline, CircleShape)),
            contentAlignment = Alignment.Center,
        ) {
            if (selected) SymbolIcon(Symbol.CHECK, colors.onPrimary, size = 16.dp)
        }
        Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(if (paragraph) 10.dp else 3.dp)) {
            if (item.translated != null) {
                BasicText(
                    item.translated,
                    style = OverlayTheme.translated.copy(
                        color = colors.onSurface,
                        fontSize = 17.sp,
                        lineHeight = if (paragraph) 26.sp else 24.sp,
                        fontWeight = FontWeight.Bold,
                    ),
                )
            } else {
                BasicText(
                    if (item.status == ItemStatus.UNSUPPORTED) {
                        stringResource(R.string.result_unsupported, languageName(item.sourceLanguage))
                    } else {
                        stringResource(R.string.result_item_failed)
                    },
                    style = OverlayTheme.caption.copy(color = colors.onSurfaceVariant, fontStyle = FontStyle.Italic),
                )
            }
            val originalStyle = OverlayTheme.caption.copy(
                color = colors.onSurfaceVariant,
                fontSize = 12.sp,
                lineHeight = if (paragraph) 19.sp else 17.sp,
            )
            if (onWord != null) {
                // 원문의 단어를 누르면 사전 카드 (AD-01). 단어가 아닌 곳은 줄 고르기로 친다.
                WordPickText(item.original, originalStyle, onMiss = onSelect) { word ->
                    onWord(WordTarget(word, item.original, item.sourceLanguage))
                }
            } else {
                BasicText(item.original, style = originalStyle)
            }
        }
    }
}

/**
 * 글에서 탭한 단어를 [onWord]로 알린다 (AD-01). 글자 칸에서 조금 벗어난 곳을 눌러도 되지만(작은 글자라서),
 * 줄 끝 빈 곳이나 멀리 떨어진 곳은 무시한다.
 */
@Composable
private fun WordPickText(text: String, style: TextStyle, onMiss: () -> Unit, onWord: (String) -> Unit) {
    var layout by remember { mutableStateOf<TextLayoutResult?>(null) }
    val slop = with(LocalDensity.current) { 12.dp.toPx() }
    BasicText(
        text,
        style = style,
        onTextLayout = { layout = it },
        modifier = Modifier.pointerInput(text) {
            detectTapGestures { position ->
                val result = layout ?: return@detectTapGestures
                val offset = result.getOffsetForPosition(position).coerceIn(0, text.length - 1)
                val box = result.getBoundingBox(offset)
                val near = position.x in (box.left - slop)..(box.right + slop) && position.y in (box.top - slop)..(box.bottom + slop)
                val word = if (near) WordSelection.wordAt(text, offset) else null
                if (word != null) onWord(word) else onMiss()
            }
        },
    )
}

/** 엔진이 알려 준 실패 이유 → 제목 · 설명. 언어 모델 문제는 사용자가 할 수 있는 일을 알려 준다. */
internal fun translationFailureText(error: TranslationError?): Pair<Int, Int> = when (error) {
    TranslationError.Network -> R.string.result_network_title to R.string.result_network_body
    TranslationError.NotEnoughSpace -> R.string.result_no_space_title to R.string.result_no_space_body
    is TranslationError.ModelNotDownloaded -> R.string.result_no_model_title to R.string.result_no_model_body
    else -> R.string.result_failed_title to R.string.result_failed_body
}

/** 언어 코드 → 기기 언어로 된 이름 ("ko" → "한국어"). */
@Composable
private fun languageName(code: String): String = languageDisplayName(code, LocalConfiguration.current.locales[0])

internal fun languageDisplayName(code: String, locale: Locale): String {
    val name = Locale.forLanguageTag(code).getDisplayLanguage(locale)
    return name.ifBlank { code }.replaceFirstChar { it.titlecase(locale) }
}

/** 글자 사이에 띄어쓰기를 하지 않는 언어 (TranslationPipeline과 같은 목록). */
private val NO_SPACE_LANGUAGES = setOf("ja", "zh", "th", "lo", "km", "my")

/**
 * 문단형 결과: 번역된 블록의 번역문을 화면 순서대로 한 문단으로 잇는다 (블록 · 문장 구분 없음).
 * 번역된 블록이 없으면 null.
 */
internal fun paragraphText(items: List<TranslatedItem>, targetLanguage: String): String? {
    val parts = items.mapNotNull { it.translated?.trim()?.takeIf(String::isNotEmpty) }
    if (parts.isEmpty()) return null
    return parts.joinToString(if (targetLanguage in NO_SPACE_LANGUAGES) "" else " ")
}

/** 문단형 결과의 한 줄: 번역문 · 원문을 각각 한 문단으로 이은 항목. 번역된 블록이 없으면 null. */
internal fun paragraphItem(items: List<TranslatedItem>, targetLanguage: String): TranslatedItem? {
    val translated = paragraphText(items, targetLanguage) ?: return null
    val done = items.filter { !it.translated.isNullOrBlank() }
    val source = done.first().sourceLanguage
    val original = done.joinToString(if (source in NO_SPACE_LANGUAGES) "" else " ") { it.original.trim() }
    return TranslatedItem(original, translated, source)
}

/** 모든 항목의 원문 언어가 같으면 그 코드, 섞였거나 모르면 null. */
internal fun commonSource(items: List<TranslatedItem>): String? =
    items.map { it.sourceLanguage }.distinct().singleOrNull()?.takeUnless { it.isBlank() || it == "und" }

/** 전체 복사: 번역문을 빈 줄로 잇는다. 번역하지 못한 블록은 원문. */
internal fun copyAllText(items: List<TranslatedItem>): String =
    items.joinToString("\n\n") { it.translated ?: it.original }
