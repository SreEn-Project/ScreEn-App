package com.example.translation_poc_app.overlay

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ColumnScope
import androidx.compose.foundation.layout.ExperimentalLayoutApi
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.ime
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.layout.windowInsetsPadding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicText
import androidx.compose.foundation.text.BasicTextField
import androidx.compose.foundation.verticalScroll
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.SolidColor
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.font.FontStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.example.translation_poc_app.R
import com.example.translation_poc_app.data.vocabulary.VocabularyRepository
import com.example.translation_poc_app.data.vocabulary.WordDraft
import com.example.translation_poc_app.data.vocabulary.WordbookRow
import com.example.translation_poc_app.translate.TranslationError
import com.example.translation_poc_app.translate.WordEntry
import kotlinx.coroutines.delay

/** 단어 사전 카드(X-01)와 단어장 선택(X-02)이 보여 줄 상태 (AD-02, AD-03). */
internal sealed interface WordCardState {
    val target: WordTarget

    data class Loading(override val target: WordTarget) : WordCardState

    /** 번역도 풀이도 못 얻었다. */
    data class Failed(override val target: WordTarget, val error: TranslationError?) : WordCardState

    /** 카드. [saveFailed]면 저장하려다 실패한 직후. */
    data class Ready(override val target: WordTarget, val entry: WordEntry, val saveFailed: Boolean = false) : WordCardState

    /**
     * 단어 담기 (앱의 단어 추가 화면과 같은 구성). [edit]은 고친 내용(단어장을 고르고 돌아왔을 때 이어서).
     * [books]는 읽는 중이면 null. [bookId] · [newBookName]은 고른 단어장 (둘 다 없으면 첫 단어장).
     * [fromCard]면 사전 카드로 돌아갈 수 있다.
     */
    data class Editing(
        override val target: WordTarget,
        val entry: WordEntry,
        val edit: WordEdit = WordEdit.of(entry),
        val books: List<WordbookRow>? = null,
        val bookId: Long? = null,
        val newBookName: String? = null,
        val fromCard: Boolean = true,
        val saveFailed: Boolean = false,
    ) : WordCardState {
        /** 저장할 단어장. 새로 만들기를 골랐거나 단어장이 없으면 null. */
        val selectedBook: WordbookRow?
            get() = if (newBookName != null) null else books?.firstOrNull { it.id == bookId } ?: books?.firstOrNull()
    }

    /** 저장할 단어장을 고르는 중 (X-02). 고르면 [editing]으로 돌아간다. */
    data class Picking(val editing: Editing) : WordCardState {
        override val target: WordTarget get() = editing.target
    }

    data class Saved(override val target: WordTarget, val entry: WordEntry, val word: String, val bookName: String) : WordCardState
}

internal class WordCardActions(
    val onClose: () -> Unit,
    /** 카드의 "단어장에 저장": 단어 담기 화면으로. */
    val onSave: () -> Unit,
    /** 단어 담기에서 사전 카드로 돌아간다. */
    val onEditBack: () -> Unit,
    /** 단어 담기에서 단어장 고르기로. */
    val onChooseBook: (WordEdit) -> Unit,
    /** 단어장 고르기에서 아무것도 바꾸지 않고 돌아간다. */
    val onBack: () -> Unit,
    val onPick: (wordbookId: Long) -> Unit,
    /** 저장할 때 새로 만들 단어장 이름. 이름은 호출 쪽이 다듬는다. */
    val onNewBook: (name: String) -> Unit,
    /** 저장. [newBookName]이 있으면 그 단어장을 만들고 담는다. */
    val onSubmit: (edit: WordEdit, newBookName: String?) -> Unit,
)

private const val SAVED_CLOSE_MS = 1_400L

/** 아래에서 올라오는 단어 카드 시트. 바깥(어두운 부분)을 누르거나 뒤로 가기로 닫는다. */
@Composable
internal fun WordCardSheet(state: WordCardState, actions: WordCardActions) {
    val colors = OverlayTheme.colors
    val noRipple = remember { MutableInteractionSource() }
    LaunchedEffect(state is WordCardState.Saved) {
        if (state is WordCardState.Saved) {
            delay(SAVED_CLOSE_MS)
            actions.onClose()
        }
    }
    Box(
        modifier = Modifier
            .fillMaxSize()
            .background(colors.scrim)
            .clickable(interactionSource = noRipple, indication = null, onClick = actions.onClose)
            // 새 단어장 이름을 칠 때 키보드가 시트를 가리지 않게 한다.
            .windowInsetsPadding(WindowInsets.ime),
        contentAlignment = Alignment.BottomCenter,
    ) {
        SheetSurface(muted = state is WordCardState.Editing || state is WordCardState.Picking) {
            when (state) {
                is WordCardState.Loading -> Loading(state, actions)
                is WordCardState.Failed -> Failed(state, actions)
                is WordCardState.Ready -> Card(state, actions)
                is WordCardState.Editing -> Editor(state, actions)
                is WordCardState.Picking -> Picker(state, actions)
                is WordCardState.Saved -> SavedMessage(state)
            }
        }
    }
}

@Composable
private fun ColumnScope.Header(word: String, actions: WordCardActions, content: @Composable ColumnScope.() -> Unit = {}) {
    val colors = OverlayTheme.colors
    Row(verticalAlignment = Alignment.Top) {
        Column(Modifier.weight(1f).padding(top = 4.dp)) {
            BasicText(word, style = OverlayTheme.title.copy(fontSize = 24.sp, color = colors.onSurface))
            content()
        }
        PlainIconButton(Symbol.CLOSE, stringResource(R.string.result_close), colors.onSurface, actions.onClose)
    }
}

@Composable
private fun ColumnScope.Loading(state: WordCardState.Loading, actions: WordCardActions) {
    val colors = OverlayTheme.colors
    Header(state.target.word, actions)
    Spacer(Modifier.height(16.dp))
    BasicText(stringResource(R.string.word_loading), style = OverlayTheme.body.copy(color = colors.onSurfaceVariant))
    Spacer(Modifier.height(24.dp))
}

@Composable
private fun ColumnScope.Failed(state: WordCardState.Failed, actions: WordCardActions) {
    val colors = OverlayTheme.colors
    val (title, body) = translationFailureText(state.error)
    Header(state.target.word, actions)
    Spacer(Modifier.height(16.dp))
    BasicText(stringResource(title), style = OverlayTheme.label.copy(color = colors.onSurface))
    Spacer(Modifier.height(4.dp))
    BasicText(stringResource(body), style = OverlayTheme.body.copy(color = colors.onSurfaceVariant))
    Spacer(Modifier.height(24.dp))
    PillButton(
        text = stringResource(R.string.result_close),
        style = PillStyle.SECONDARY,
        onClick = actions.onClose,
        modifier = Modifier.fillMaxWidth(),
    )
}

/** X-01 단어 사전 카드: 단어 · 번역 · (AI) 뜻 · 발음 · 품사 · 문맥 뜻, 저장 버튼. */
@Composable
private fun ColumnScope.Card(state: WordCardState.Ready, actions: WordCardActions) {
    val colors = OverlayTheme.colors
    val entry = state.entry
    val definition = entry.definition
    Header(entry.word, actions) {
        if (definition?.pronunciation != null || definition?.partOfSpeech != null) {
            Spacer(Modifier.height(6.dp))
            Row(verticalAlignment = Alignment.CenterVertically) {
                definition.pronunciation?.let {
                    BasicText(it, style = OverlayTheme.caption.copy(color = colors.onSurfaceVariant))
                    Spacer(Modifier.width(8.dp))
                }
                definition.partOfSpeech?.let { OverlayBadge(it) }
            }
        }
    }
    Spacer(Modifier.height(16.dp))
    Column(Modifier.weight(1f, fill = false).verticalScroll(rememberScrollState())) {
        Block(stringResource(R.string.word_label_translation), entry.translation)
        definition?.meaning?.takeIf { it != entry.translation }?.let {
            Block(stringResource(R.string.word_label_meaning), it)
        }
        definition?.contextMeaning?.let { Block(stringResource(R.string.word_label_context), it) }
        entry.sentence?.let {
            Spacer(Modifier.height(4.dp))
            BasicText(
                stringResource(R.string.word_label_sentence),
                style = OverlayTheme.caption.copy(color = colors.onSurfaceVariant),
            )
            Spacer(Modifier.height(2.dp))
            BasicText(
                it,
                style = OverlayTheme.caption.copy(color = colors.onSurfaceVariant, fontStyle = FontStyle.Italic),
            )
        }
        if (definition == null) {
            Spacer(Modifier.height(12.dp))
            BasicText(
                stringResource(if (entry.aiError == null) R.string.word_ai_hint else R.string.word_ai_failed),
                style = OverlayTheme.caption.copy(color = colors.onSurfaceVariant),
            )
        }
    }
    Spacer(Modifier.height(16.dp))
    if (state.saveFailed) {
        BasicText(
            stringResource(R.string.word_save_failed),
            style = OverlayTheme.caption.copy(color = colors.error),
            modifier = Modifier.padding(bottom = 8.dp),
        )
    }
    PillButton(
        text = stringResource(R.string.word_save),
        onClick = actions.onSave,
        modifier = Modifier.fillMaxWidth(),
    )
}

@Composable
private fun Block(label: String, text: String) {
    val colors = OverlayTheme.colors
    BasicText(label, style = OverlayTheme.caption.copy(color = colors.onSurfaceVariant))
    Spacer(Modifier.height(2.dp))
    BasicText(text, style = OverlayTheme.translated.copy(color = colors.onSurface))
    Spacer(Modifier.height(12.dp))
}

/** 시트 제목 (앱의 아래 시트와 같은 17 · 800) + 닫기. */
@Composable
private fun SheetHeader(title: String, actions: WordCardActions) {
    val colors = OverlayTheme.colors
    Row(verticalAlignment = Alignment.CenterVertically) {
        BasicText(
            title,
            style = OverlayTheme.title.copy(fontSize = 17.sp, fontWeight = FontWeight.ExtraBold, color = colors.onSurface),
            modifier = Modifier.weight(1f),
        )
        PlainIconButton(Symbol.CLOSE, stringResource(R.string.result_close), colors.onSurface, actions.onClose)
    }
    Spacer(Modifier.height(8.dp))
}

private val FieldShape = RoundedCornerShape(14.dp)

/** 입력 칸 (앱의 `AppTextField`): 흰 면 + 선, 모서리 14 · 높이 48 · 글자 15. [onRemove]가 있으면 오른쪽 끝에 ×. */
@Composable
private fun SheetField(
    value: String,
    onChange: (String) -> Unit,
    hint: String,
    singleLine: Boolean = true,
    onRemove: (() -> Unit)? = null,
) {
    val colors = OverlayTheme.colors
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .clip(FieldShape)
            .background(colors.surface)
            .border(1.dp, colors.outline, FieldShape)
            .heightIn(min = 48.dp)
            .padding(start = 16.dp, end = if (onRemove == null) 16.dp else 4.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Box(Modifier.weight(1f).padding(vertical = 13.dp)) {
            if (value.isEmpty()) BasicText(hint, style = OverlayTheme.body.copy(color = colors.onSurfaceVariant))
            BasicTextField(
                value = value,
                onValueChange = onChange,
                singleLine = singleLine,
                textStyle = OverlayTheme.body.copy(color = colors.onSurface, textAlign = TextAlign.Start),
                cursorBrush = SolidColor(colors.primary),
                modifier = Modifier.fillMaxWidth().semantics { contentDescription = hint },
            )
        }
        if (onRemove != null) {
            PlainIconButton(Symbol.CLOSE, stringResource(R.string.word_remove), colors.onSurfaceVariant, onRemove)
        }
    }
}

/** 눌러야 나타나는 항목을 더하는 칩 (앱의 `AppAddChip`). */
@Composable
private fun AddChip(label: String, onClick: () -> Unit) {
    val colors = OverlayTheme.colors
    val shape = RoundedCornerShape(10.dp)
    BasicText(
        "+ $label",
        style = OverlayTheme.caption.copy(color = colors.primary, fontWeight = FontWeight.Bold),
        modifier = Modifier
            .clip(shape)
            .background(colors.surface)
            .border(1.dp, colors.outline, shape)
            .pressable(onClick = onClick)
            .padding(horizontal = 12.dp, vertical = 8.dp),
    )
}

@Composable
private fun SectionLabel(text: String) {
    BasicText(
        text,
        style = OverlayTheme.caption.copy(color = OverlayTheme.colors.onSurfaceVariant, fontWeight = FontWeight.SemiBold),
        modifier = Modifier.padding(top = 4.dp),
    )
}

/** 시트 아래 버튼 (앱의 `AppButton`): 모서리 14 · 높이 52. */
@Composable
private fun SheetButton(text: String, onClick: () -> Unit, modifier: Modifier = Modifier, primary: Boolean = true, enabled: Boolean = true) {
    val colors = OverlayTheme.colors
    Box(
        modifier = modifier
            .alpha(if (enabled) 1f else 0.4f)
            .clip(FieldShape)
            .background(if (primary) colors.primary else colors.surface)
            .then(if (primary) Modifier else Modifier.border(1.dp, colors.outline, FieldShape))
            .pressable(enabled = enabled, onClick = onClick)
            .height(52.dp),
        contentAlignment = Alignment.Center,
    ) {
        BasicText(
            text,
            style = OverlayTheme.body.copy(color = if (primary) colors.onPrimary else colors.primary, fontWeight = FontWeight.Bold),
        )
    }
}

/**
 * 단어 담기: 앱의 단어 추가 화면과 같은 순서. 단어 · 발음 · 품사 · 저장할 단어장이 위,
 * 맨 아래 뜻 묶음(뜻마다 문맥 뜻 · 선택 예문, "뜻 추가").
 */
@Composable
@OptIn(ExperimentalLayoutApi::class)
private fun ColumnScope.Editor(state: WordCardState.Editing, actions: WordCardActions) {
    val colors = OverlayTheme.colors
    var edit by remember { mutableStateOf(state.edit) }
    var showPronunciation by remember { mutableStateOf(edit.pronunciation.isNotBlank()) }
    var showPartOfSpeech by remember { mutableStateOf(edit.partOfSpeech.isNotBlank()) }
    var showContext by remember { mutableStateOf(edit.contextMeaning.isNotBlank()) }
    var showSentence by remember { mutableStateOf(edit.sentence.isNotBlank()) }
    var firstBookName by remember { mutableStateOf("") }
    // 단어장이 하나도 없으면 이 화면에서 바로 이름을 받는다.
    val noBooks = state.books?.isEmpty() == true && state.newBookName == null
    val hasBook = state.newBookName != null || state.selectedBook != null || (noBooks && firstBookName.isNotBlank())

    SheetHeader(stringResource(R.string.word_add_title), actions)
    Column(
        Modifier.weight(1f, fill = false).verticalScroll(rememberScrollState()),
        verticalArrangement = Arrangement.spacedBy(8.dp),
    ) {
        SheetField(edit.word, { edit = edit.copy(word = it) }, stringResource(R.string.word_edit_word))
        if (showPronunciation) {
            SheetField(
                edit.pronunciation,
                { edit = edit.copy(pronunciation = it) },
                stringResource(R.string.word_edit_pronunciation),
                onRemove = { edit = edit.copy(pronunciation = ""); showPronunciation = false },
            )
        }
        if (showPartOfSpeech) {
            SheetField(
                edit.partOfSpeech,
                { edit = edit.copy(partOfSpeech = it) },
                stringResource(R.string.word_edit_pos),
                onRemove = { edit = edit.copy(partOfSpeech = ""); showPartOfSpeech = false },
            )
        }
        if (!showPronunciation || !showPartOfSpeech) {
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                if (!showPronunciation) AddChip(stringResource(R.string.word_edit_pronunciation)) { showPronunciation = true }
                if (!showPartOfSpeech) AddChip(stringResource(R.string.word_edit_pos)) { showPartOfSpeech = true }
            }
        }

        SectionLabel(stringResource(R.string.word_pick_title))
        if (noBooks) {
            SheetField(
                firstBookName,
                { firstBookName = it.take(VocabularyRepository.MAX_NAME_LENGTH) },
                stringResource(R.string.word_new_book_hint),
            )
        } else {
            val book = state.selectedBook
            BookRow(
                name = state.newBookName ?: book?.name.orEmpty(),
                detail = if (state.newBookName != null) {
                    stringResource(R.string.word_new_book_badge)
                } else {
                    book?.let { stringResource(R.string.word_book_count, it.wordCount) }.orEmpty()
                },
                selected = false,
                chevron = true,
                onClick = { if (state.books != null) actions.onChooseBook(edit) },
            )
        }

        SectionLabel(stringResource(R.string.word_label_meaning))
        val card = RoundedCornerShape(16.dp)
        Column(Modifier.fillMaxWidth().clip(card).background(colors.surface).border(1.dp, colors.outline, card)) {
            Column(Modifier.padding(12.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                SheetField(edit.meaning, { edit = edit.copy(meaning = it) }, stringResource(R.string.word_label_meaning), singleLine = false)
                if (showContext) {
                    SheetField(
                        edit.contextMeaning,
                        { edit = edit.copy(contextMeaning = it) },
                        stringResource(R.string.word_label_context),
                        singleLine = false,
                        onRemove = { edit = edit.copy(contextMeaning = ""); showContext = false },
                    )
                }
                if (showSentence) {
                    SheetField(
                        edit.sentence,
                        { edit = edit.copy(sentence = it) },
                        stringResource(R.string.word_sentence),
                        singleLine = false,
                        onRemove = { edit = edit.copy(sentence = ""); showSentence = false },
                    )
                }
                if (!showContext || !showSentence) {
                    FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                        if (!showContext) AddChip(stringResource(R.string.word_label_context)) { showContext = true }
                        if (!showSentence) AddChip(stringResource(R.string.word_add_sentence)) { showSentence = true }
                    }
                }
            }
            edit.extras.forEachIndexed { index, extra ->
                Box(Modifier.fillMaxWidth().height(1.dp).background(colors.divider))
                Column(Modifier.padding(12.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    SheetField(
                        extra.meaning,
                        { edit = edit.withExtra(index, extra.copy(meaning = it)) },
                        stringResource(R.string.word_meaning_n, index + 2),
                        singleLine = false,
                        onRemove = { edit = edit.copy(extras = edit.extras.filterIndexed { i, _ -> i != index }) },
                    )
                    SheetField(
                        extra.contextMeaning,
                        { edit = edit.withExtra(index, extra.copy(contextMeaning = it)) },
                        stringResource(R.string.word_label_context),
                        singleLine = false,
                    )
                    val sentence = extra.sentence
                    if (sentence == null) {
                        AddChip(stringResource(R.string.word_add_sentence)) { edit = edit.withExtra(index, extra.copy(sentence = "")) }
                    } else {
                        SheetField(
                            sentence,
                            { edit = edit.withExtra(index, extra.copy(sentence = it)) },
                            stringResource(R.string.word_sentence),
                            singleLine = false,
                            onRemove = { edit = edit.withExtra(index, extra.copy(sentence = null)) },
                        )
                    }
                }
            }
            Box(Modifier.fillMaxWidth().height(1.dp).background(colors.divider))
            Box(
                Modifier.fillMaxWidth().pressable { edit = edit.copy(extras = edit.extras + MeaningEdit()) }.height(48.dp),
                contentAlignment = Alignment.Center,
            ) {
                BasicText(
                    "+ " + stringResource(R.string.word_add_meaning),
                    style = OverlayTheme.body.copy(color = colors.primary, fontWeight = FontWeight.Bold),
                )
            }
        }
    }
    Spacer(Modifier.height(12.dp))
    if (state.saveFailed) {
        BasicText(
            stringResource(R.string.word_save_failed),
            style = OverlayTheme.caption.copy(color = colors.error),
            modifier = Modifier.padding(bottom = 8.dp),
        )
    }
    Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
        if (state.fromCard) {
            SheetButton(stringResource(R.string.word_back), actions.onEditBack, Modifier.weight(1f), primary = false)
        }
        SheetButton(
            stringResource(R.string.word_edit_save),
            { actions.onSubmit(edit, firstBookName.takeIf { noBooks }) },
            Modifier.weight(if (state.fromCard) 2f else 1f),
            enabled = edit.isSavable && hasBook,
        )
    }
}

/** 단어장 한 줄: 이름 + 단어 수. 고른 줄은 연한 초록. */
@Composable
private fun BookRow(name: String, detail: String, selected: Boolean, onClick: () -> Unit, chevron: Boolean = false) {
    val colors = OverlayTheme.colors
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .clip(FieldShape)
            .background(if (selected) colors.selectedRow else colors.surface)
            .border(1.dp, if (selected) colors.primary else colors.outline, FieldShape)
            .pressable(onClick = onClick)
            .heightIn(min = 52.dp)
            .padding(horizontal = 16.dp, vertical = 12.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        BasicText(
            name,
            style = OverlayTheme.body.copy(color = colors.onSurface, fontWeight = FontWeight.Bold),
            modifier = Modifier.weight(1f),
        )
        BasicText(detail, style = OverlayTheme.caption.copy(color = colors.onSurfaceVariant))
        if (chevron) {
            BasicText("  ›", style = OverlayTheme.body.copy(color = colors.onSurfaceVariant))
        }
    }
}

/** X-02 단어장 고르기: 목록에서 고르거나 새 이름을 넣으면 단어 담기로 돌아간다. 저장은 거기서 한다. */
@Composable
private fun ColumnScope.Picker(state: WordCardState.Picking, actions: WordCardActions) {
    val colors = OverlayTheme.colors
    val editing = state.editing
    var name by remember { mutableStateOf(editing.newBookName.orEmpty()) }
    SheetHeader(stringResource(R.string.word_pick_title), actions)
    Column(
        modifier = Modifier.weight(1f, fill = false).verticalScroll(rememberScrollState()),
        verticalArrangement = Arrangement.spacedBy(8.dp),
    ) {
        val books = editing.books.orEmpty()
        if (books.isEmpty()) {
            BasicText(stringResource(R.string.word_no_books), style = OverlayTheme.body.copy(color = colors.onSurfaceVariant))
        }
        books.forEach { book ->
            BookRow(
                name = book.name,
                detail = stringResource(R.string.word_book_count, book.wordCount),
                selected = editing.selectedBook?.id == book.id,
                onClick = { actions.onPick(book.id) },
            )
        }
    }
    Spacer(Modifier.height(12.dp))
    SectionLabel(stringResource(R.string.word_new_book))
    Spacer(Modifier.height(8.dp))
    Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(8.dp)) {
        Box(Modifier.weight(1f)) {
            SheetField(name, { name = it.take(VocabularyRepository.MAX_NAME_LENGTH) }, stringResource(R.string.word_new_book_hint))
        }
        SheetButton(
            stringResource(R.string.word_create),
            { actions.onNewBook(name) },
            Modifier.width(88.dp),
            enabled = name.isNotBlank(),
        )
    }
    Spacer(Modifier.height(10.dp))
    SheetButton(stringResource(R.string.word_back), actions.onBack, Modifier.fillMaxWidth(), primary = false)
}

/** 처음 담을 때 더 넣는 뜻 하나. [sentence]는 예문 칸을 펼쳤을 때만 있다. */
internal data class MeaningEdit(val meaning: String = "", val contextMeaning: String = "", val sentence: String? = null)

/** 저장 전에 고칠 수 있는 단어 내용. 카드에 보인 값이 처음 값이다. */
internal data class WordEdit(
    val word: String,
    val meaning: String,
    val pronunciation: String,
    val partOfSpeech: String,
    val contextMeaning: String,
    val sentence: String,
    val extras: List<MeaningEdit> = emptyList(),
) {
    /** 단어와 첫 뜻이 있어야 저장할 수 있다. */
    val isSavable: Boolean get() = word.isNotBlank() && meaning.isNotBlank()

    fun withExtra(index: Int, extra: MeaningEdit) = copy(extras = extras.mapIndexed { i, old -> if (i == index) extra else old })

    /** 저장할 내용: 첫 뜻을 담은 단어와, 이어서 더할 뜻들 (빈 뜻은 건너뛴다). */
    fun drafts(sourceLanguage: String, targetLanguage: String): Pair<WordDraft, List<WordDraft>> {
        val first = WordDraft(
            word = word,
            meaning = meaning,
            pronunciation = pronunciation,
            partOfSpeech = partOfSpeech,
            contextMeaning = contextMeaning,
            sentence = sentence,
            sourceApp = null,
            sourceLanguage = sourceLanguage,
            targetLanguage = targetLanguage,
        )
        val more = extras.filter { it.meaning.isNotBlank() }.map {
            first.copy(meaning = it.meaning, contextMeaning = it.contextMeaning, sentence = it.sentence)
        }
        return first to more
    }

    companion object {
        fun of(entry: WordEntry): WordEdit {
            val definition = entry.definition
            return WordEdit(
                word = entry.word,
                meaning = entry.savedMeaning,
                pronunciation = definition?.pronunciation.orEmpty(),
                partOfSpeech = definition?.partOfSpeech.orEmpty(),
                contextMeaning = definition?.contextMeaning.orEmpty(),
                sentence = entry.sentence.orEmpty(),
            )
        }
    }
}

@Composable
private fun ColumnScope.SavedMessage(state: WordCardState.Saved) {
    val colors = OverlayTheme.colors
    Column(
        modifier = Modifier.fillMaxWidth().padding(top = 8.dp, bottom = 8.dp),
        horizontalAlignment = Alignment.CenterHorizontally,
    ) {
        SymbolBadge(Symbol.CHECK, size = 56.dp)
        Spacer(Modifier.height(16.dp))
        BasicText(
            stringResource(R.string.word_saved, state.bookName),
            style = OverlayTheme.title.copy(color = colors.onSurface, textAlign = TextAlign.Center),
        )
        Spacer(Modifier.height(4.dp))
        BasicText(state.word, style = OverlayTheme.caption.copy(color = colors.onSurfaceVariant))
    }
}
