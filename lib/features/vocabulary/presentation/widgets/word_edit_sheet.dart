import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/vocabulary.dart';
import '../screens/my_wordbooks_screen.dart';
import '../view_models/word_edit_view_model.dart';
import '../view_models/wordbooks_view_model.dart';
import 'example_field.dart';
import 'wordbook_selector.dart';

/// 단어 담기 시트 (AD-03): 단어장에 저장하기 전에 단어 · 뜻 · 발음 등을 채운다.
/// 직접 추가 · 번역 기록에서 추가가 같이 쓴다. 저장하면 단어장 이름을 돌려주고, 닫으면 null.
/// [wordbookId]를 주면 그 단어장이 미리 골라진다. 저장된 단어를 고치는 것은 [WordEditScreen]이 한다.
Future<String?> showWordEditSheet(
  BuildContext context, {
  required String title,
  required WordDraft initial,
  int? wordbookId,

  /// true(기본)면 시안 "단어 수정"과 같은 모양으로 전체 화면으로 연다. 번역 기록 · 오버레이에서 바로 담을 때만 시트(false).
  bool fullScreen = true,
}) {
  if (fullScreen) {
    return Navigator.of(context, rootNavigator: true).push<String>(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          body: SafeArea(
            bottom: false,
            child: AppHeaderColumn(
              children: [
                AppHeader(title: title),
                Expanded(
                  child: WordEditSheet(
                    title: title,
                    initial: initial,
                    wordbookId: wordbookId,
                    fullScreen: true,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
  return showModalBottomSheet<String>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) =>
        WordEditSheet(title: title, initial: initial, wordbookId: wordbookId),
  );
}

/// 눌러야 나타나는 부가 항목.
enum _Option {
  pronunciation,
  partOfSpeech,
  contextMeaning;

  String label(AppLocalizations l10n) => switch (this) {
    pronunciation => l10n.vocabOptPronunciation,
    partOfSpeech => l10n.vocabOptPartOfSpeech,
    contextMeaning => l10n.vocabOptContextMeaning,
  };

  String hint(AppLocalizations l10n) => switch (this) {
    pronunciation => l10n.vocabPronunciationHint,
    partOfSpeech => l10n.vocabPartOfSpeechHint,
    contextMeaning => l10n.vocabContextMeaningHint,
  };
}

class WordEditSheet extends ConsumerStatefulWidget {
  const WordEditSheet({
    super.key,
    required this.title,
    required this.initial,
    this.wordbookId,
    this.fullScreen = false,
  });

  /// 전체 화면 모양 (제목은 헤더가 보여 주고, 저장 버튼은 아래 고정 바).
  final bool fullScreen;

  final String title;
  final WordDraft initial;
  final int? wordbookId;

  @override
  ConsumerState<WordEditSheet> createState() => _WordEditSheetState();
}

class _WordEditSheetState extends ConsumerState<WordEditSheet> {
  late final _word = TextEditingController(text: widget.initial.word);
  late final _meaning = TextEditingController(text: widget.initial.meaning);
  late final _pronunciation = TextEditingController(
    text: widget.initial.pronunciation ?? '',
  );
  late final _partOfSpeech = TextEditingController(
    text: widget.initial.partOfSpeech ?? '',
  );
  late final _contextMeaning = TextEditingController(
    text: widget.initial.contextMeaning ?? '',
  );

  /// 첫 뜻의 예문. 칸을 펼치지 않았으면 null.
  late TextEditingController? _sentence =
      (widget.initial.sentence?.trim().isEmpty ?? true)
      ? null
      : TextEditingController(text: widget.initial.sentence);
  final _newBookName = TextEditingController();

  /// 처음 만들 때 더 넣는 뜻들 (첫 뜻은 위의 기본 칸).
  final List<_ExtraMeaning> _extras = [];

  int? _bookId;
  bool _wantsNewBook = false;
  bool _busy = false;
  bool _failed = false;

  /// 이 단어장에 같은 단어 · 같은 뜻이 이미 있어 저장하지 않았다.
  bool _alreadySaved = false;
  String? _savedBookName;

  /// 펼쳐진 부가 항목. 값이 이미 있는 항목은 처음부터 보인다.
  late final Set<_Option> _shown = {
    for (final o in _Option.values)
      if (_controllerOf(o).text.trim().isNotEmpty) o,
  };

  @override
  void initState() {
    super.initState();
    _bookId = widget.wordbookId;
  }

  TextEditingController _controllerOf(_Option option) => switch (option) {
    _Option.pronunciation => _pronunciation,
    _Option.partOfSpeech => _partOfSpeech,
    _Option.contextMeaning => _contextMeaning,
  };

  @override
  void dispose() {
    for (final c in [
      _word,
      _meaning,
      _pronunciation,
      _partOfSpeech,
      _contextMeaning,
      ?_sentence,
      _newBookName,
    ]) {
      c.dispose();
    }
    for (final extra in _extras) {
      extra.dispose();
    }
    super.dispose();
  }

  /// 단어에 딸린 부가 항목. 문맥 뜻은 뜻 묶음 안에 있다.
  static const _wordOptions = [_Option.pronunciation, _Option.partOfSpeech];

  void _edited(String _) => setState(() {
    _failed = false;
    _alreadySaved = false;
  });

  /// 저장할 단어장을 내 단어장 목록에서 고른다.
  Future<void> _pickBook(bool creating, int? selectedId) async {
    FocusScope.of(context).unfocus();
    final picked = await showWordbookPickScreen(
      context,
      title: AppLocalizations.of(context).vocabSaveTo,
      selectedId: creating ? pickNewWordbook : selectedId,
      allowCreate: true,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _wantsNewBook = picked == pickNewWordbook;
      if (!_wantsNewBook) _bookId = picked;
    });
  }

  bool _canSave(List<Wordbook> books) {
    if (_word.text.trim().isEmpty || _meaning.text.trim().isEmpty) return false;
    final hasBook = _creating(books)
        ? _newBookName.text.trim().isNotEmpty
        : books.any((b) => b.id == _effectiveBookId(books));
    return hasBook && !_busy;
  }

  bool _creating(List<Wordbook> books) => _wantsNewBook || books.isEmpty;

  /// 고른 단어장이 없으면(처음 열렸을 때) 첫 단어장.
  int? _effectiveBookId(List<Wordbook> books) {
    if (_bookId != null && books.any((b) => b.id == _bookId)) return _bookId;
    return books.firstOrNull?.id;
  }

  String? _blankToNull(TextEditingController c) {
    final text = c.text.trim();
    return text.isEmpty ? null : text;
  }

  WordDraft _draft() => WordDraft(
    word: _word.text.trim(),
    meaning: _meaning.text.trim(),
    pronunciation: _blankToNull(_pronunciation),
    partOfSpeech: _blankToNull(_partOfSpeech),
    contextMeaning: _blankToNull(_contextMeaning),
    sentence: _sentence == null ? null : _blankToNull(_sentence!),
    sourceLanguage: widget.initial.sourceLanguage,
    targetLanguage: widget.initial.targetLanguage,
  );

  Future<void> _save(List<Wordbook> books) async {
    if (!_canSave(books)) return;
    setState(() {
      _busy = true;
      _failed = false;
    });
    final booksModel = ref.read(wordbooksViewModelProvider.notifier);
    int? bookId;
    String? bookName;
    if (_creating(books)) {
      final created = await booksModel.create(_newBookName.text.trim());
      bookId = created?.id;
      bookName = created?.name;
    } else {
      bookId = _effectiveBookId(books);
      bookName = books.where((b) => b.id == bookId).firstOrNull?.name;
    }
    if (bookId != null && !await _confirmSameWord(bookId)) {
      if (mounted) setState(() => _busy = false);
      return;
    }
    if (!mounted) return;
    final savedId = bookId == null
        ? null
        : await ref
              .read(wordEditViewModelProvider.notifier)
              .save(bookId, _draft());
    if (savedId != null) await _saveExtras(savedId);
    if (!mounted) return;
    if (savedId == null) {
      setState(() {
        _busy = false;
        _failed = true;
      });
      return;
    }
    await booksModel.refresh();
    if (!mounted) return;
    setState(() => _savedBookName = bookName ?? '');
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    if (mounted) Navigator.of(context).pop(bookName ?? '');
  }

  /// 처음 만들 때 더 넣은 뜻들을 단어에 더한다 (빈 뜻은 건너뛴다).
  Future<void> _saveExtras(int wordId) async {
    final model = ref.read(wordEditViewModelProvider.notifier);
    final base = _draft();
    for (final extra in _extras) {
      final meaning = extra.meaning.text.trim();
      if (meaning.isEmpty) continue;
      await model.addMeaning(
        wordId,
        WordDraft(
          word: base.word,
          meaning: meaning,
          contextMeaning: _blankToNull(extra.contextMeaning),
          sentence: extra.sentence == null
              ? null
              : _blankToNull(extra.sentence!),
          sourceLanguage: base.sourceLanguage,
          targetLanguage: base.targetLanguage,
        ),
      );
    }
  }

  /// 같은 단어가 이미 저장돼 있으면 저장 전에 알린다. 새 뜻이면 뜻을 더할지 묻고, 이 단어장에 같은 뜻까지 있으면 막는다.
  /// 계속 저장해도 되면 true.
  Future<bool> _confirmSameWord(int bookId) async {
    final l10n = AppLocalizations.of(context);
    final model = ref.read(wordEditViewModelProvider.notifier);
    final draft = _draft();
    final same = await model.findSame(draft);
    if (same == null || !mounted) return true;
    final meanings = same.meanings.isEmpty
        ? [same.meaning]
        : [for (final m in same.meanings) m.meaning];
    final sameMeaning = meanings.any(
      (m) => m.trim().toLowerCase() == draft.meaning.trim().toLowerCase(),
    );
    final inBook = (await model.wordbookIds(same.id)).contains(bookId);
    if (!mounted) return false;
    if (sameMeaning) {
      if (!inBook) return true;
      setState(() => _alreadySaved = true);
      return false;
    }
    final add = await showAppConfirm(
      context,
      title: l10n.vocabSameWordTitle,
      message: l10n.vocabSameWordMessage(draft.word, meanings.join(' · ')),
      confirmLabel: l10n.vocabSameWordAdd,
      cancelLabel: l10n.vocabCancel,
    );
    return add;
  }

  void _removeSentence(TextEditingController removed, VoidCallback clear) {
    setState(clear);
    WidgetsBinding.instance.addPostFrameCallback((_) => removed.dispose());
  }

  /// 처음 만들 때 더 넣는 뜻 하나: 뜻(오른쪽 끝 ×로 뺀다) · 문맥 뜻 · 선택 예문.
  Widget _extraBlock(BuildContext context, int index) {
    final l10n = AppLocalizations.of(context);
    final extra = _extras[index];
    return Column(
      key: ObjectKey(extra),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          controller: extra.meaning,
          hint: l10n.vocabMeaningN(index + 2),
          maxLines: 2,
          suffix: AppIconButton(
            icon: Symbols.close_rounded,
            tooltip: l10n.vocabOptRemove,
            plain: true,
            size: 40,
            onPressed: () => _removeExtra(index),
          ),
        ),
        const SizedBox(height: AppTokens.space8),
        AppTextField(
          controller: extra.contextMeaning,
          hint: l10n.vocabContextMeaningHint,
        ),
        const SizedBox(height: AppTokens.space8),
        ExampleField(
          controller: extra.sentence,
          onAdd: () => setState(() => extra.sentence = TextEditingController()),
          onRemove: () =>
              _removeSentence(extra.sentence!, () => extra.sentence = null),
        ),
      ],
    );
  }

  void _removeExtra(int index) {
    final removed = _extras[index];
    setState(() => _extras.removeAt(index));
    WidgetsBinding.instance.addPostFrameCallback((_) => removed.dispose());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final books = ref.watch(wordbooksViewModelProvider).value ?? const [];
    // 단어장이 하나도 없으면 바로 새로 만든다.
    final creating = _creating(books);
    final selectedId = _effectiveBookId(books);

    Widget field(
      TextEditingController c,
      String hint, {
      int lines = 1,
      _Option? option,
    }) => Padding(
      padding: const EdgeInsets.only(bottom: AppTokens.space12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 선택 항목은 위에 이름 줄을 두고 오른쪽 끝에 × (비우고 접어 추가하기 전으로).
          if (option != null)
            Padding(
              padding: const EdgeInsets.only(
                left: AppTokens.sectionTitleIndent,
                bottom: AppTokens.space4,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      option.label(l10n),
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  AppIconButton(
                    icon: Symbols.close_rounded,
                    tooltip: l10n.vocabOptRemove,
                    plain: true,
                    size: 32,
                    onPressed: () => setState(() {
                      c.clear();
                      _shown.remove(option);
                    }),
                  ),
                ],
              ),
            ),
          AppTextField(
            controller: c,
            hint: hint,
            maxLines: lines,
            onChanged: _edited,
          ),
        ],
      ),
    );

    Widget addChip(_Option o) => AppAddChip(
      label: o.label(l10n),
      onTap: () => setState(() => _shown.add(o)),
    );

    final saveButton = AppButton(
      label: l10n.vocabSave,
      onPressed: _canSave(books) ? () => _save(books) : null,
    );
    final saved = _savedBookName;
    final media = MediaQuery.of(context);
    // 내용 길이에 따라 시트 높이가 들쭉날쭉하지 않게 화면 높이의 0.85로 고정한다 (키보드가 올라오면 그만큼 줄인다).
    final sheetHeight = (media.size.height * 0.85 - media.viewInsets.bottom)
        .clamp(280.0, media.size.height);
    final body = saved != null
        ? Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                vertical: AppTokens.sectionGap,
                horizontal: AppTokens.pagePadding,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const IconBadge(icon: Symbols.check_rounded, size: 56),
                  const SizedBox(height: AppTokens.space16),
                  Text(
                    l10n.vocabSavedTo(saved),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppTokens.space4),
                  Text(_word.text.trim(), style: theme.textTheme.bodySmall),
                ],
              ),
            ),
          )
        : SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppTokens.pagePadding,
              0,
              AppTokens.pagePadding,
              AppTokens.sectionGap,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (widget.fullScreen)
                  const SizedBox(height: AppTokens.space8)
                else ...[
                  Text(widget.title, style: theme.textTheme.titleLarge),
                  const SizedBox(height: AppTokens.space16),
                ],
                field(_word, l10n.vocabWordHint),
                // 단어 정보(발음 · 품사 · 저장할 단어장)가 위, 뜻 묶음이 맨 아래.
                AnimatedSize(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOut,
                  alignment: Alignment.topCenter,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final o in _wordOptions)
                        if (_shown.contains(o))
                          field(_controllerOf(o), o.hint(l10n), option: o),
                      if (_wordOptions.any((o) => !_shown.contains(o)))
                        Padding(
                          padding: const EdgeInsets.only(
                            bottom: AppTokens.space12,
                          ),
                          child: Wrap(
                            spacing: AppTokens.space8,
                            runSpacing: AppTokens.space8,
                            children: [
                              for (final o in _wordOptions)
                                if (!_shown.contains(o)) addChip(o),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                ...[
                  const SizedBox(height: AppTokens.space4),
                  Text(
                    l10n.vocabSaveTo,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppTokens.space8),
                  WordbookSelector(
                    label: creating
                        ? l10n.vocabNewBook
                        : books
                                  .where((b) => b.id == selectedId)
                                  .firstOrNull
                                  ?.name ??
                              '',
                    count: creating
                        ? null
                        : books
                              .where((b) => b.id == selectedId)
                              .firstOrNull
                              ?.wordCount,
                    onTap: () => _pickBook(creating, selectedId),
                  ),
                  if (creating) ...[
                    const SizedBox(height: AppTokens.space12),
                    AppTextField(
                      controller: _newBookName,
                      hint: l10n.vocabNameHint,
                      maxLength: 30,
                      onChanged: (_) => setState(() {}),
                    ),
                  ],
                ],
                const SizedBox(height: AppTokens.space16),
                Text(
                  l10n.vocabMeaningHint,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppTokens.space8),
                AppFieldGroup(
                  addLabel: l10n.vocabAddMeaning,
                  onAdd: () => setState(() => _extras.add(_ExtraMeaning())),
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AppTextField(
                          controller: _meaning,
                          hint: l10n.vocabMeaningHint,
                          maxLines: 3,
                          onChanged: _edited,
                        ),
                        if (_shown.contains(_Option.contextMeaning)) ...[
                          const SizedBox(height: AppTokens.space8),
                          AppTextField(
                            controller: _contextMeaning,
                            hint: _Option.contextMeaning.hint(l10n),
                            onChanged: _edited,
                            suffix: AppIconButton(
                              icon: Symbols.close_rounded,
                              tooltip: l10n.vocabOptRemove,
                              plain: true,
                              size: 40,
                              onPressed: () => setState(() {
                                _contextMeaning.clear();
                                _shown.remove(_Option.contextMeaning);
                              }),
                            ),
                          ),
                        ],
                        const SizedBox(height: AppTokens.space8),
                        if (!_shown.contains(_Option.contextMeaning) ||
                            _sentence == null)
                          Wrap(
                            spacing: AppTokens.space8,
                            runSpacing: AppTokens.space8,
                            children: [
                              if (!_shown.contains(_Option.contextMeaning))
                                addChip(_Option.contextMeaning),
                              if (_sentence == null)
                                AppAddChip(
                                  label: l10n.vocabAddSentence,
                                  onTap: () => setState(
                                    () => _sentence = TextEditingController(),
                                  ),
                                ),
                            ],
                          ),
                        if (_sentence != null) ...[
                          if (!_shown.contains(_Option.contextMeaning))
                            const SizedBox(height: AppTokens.space8),
                          ExampleField(
                            controller: _sentence,
                            onAdd: () {},
                            onRemove: () => _removeSentence(
                              _sentence!,
                              () => _sentence = null,
                            ),
                          ),
                        ],
                      ],
                    ),
                    for (var i = 0; i < _extras.length; i++)
                      _extraBlock(context, i),
                  ],
                ),
                if (_alreadySaved) ...[
                  const SizedBox(height: AppTokens.space12),
                  Text(
                    l10n.vocabAlreadyInBook,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ],
                if (_failed) ...[
                  const SizedBox(height: AppTokens.space12),
                  Text(
                    l10n.vocabSaveFailed,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ],
                if (!widget.fullScreen) ...[
                  const SizedBox(height: AppTokens.sectionGap),
                  saveButton,
                ],
              ],
            ),
          );
    if (widget.fullScreen) {
      return Column(
        children: [
          Expanded(child: body),
          if (saved == null)
            Container(
              padding: EdgeInsets.fromLTRB(
                AppTokens.pagePadding,
                AppTokens.space12,
                AppTokens.pagePadding,
                AppTokens.space16 + media.viewInsets.bottom.clamp(0, 0),
              ),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                border: Border(
                  top: BorderSide(color: barLineColor(theme.colorScheme)),
                ),
                boxShadow: [
                  for (final sh in context.tokens.barShadow)
                    sh.copyWith(offset: Offset(sh.offset.dx, -sh.offset.dy)),
                ],
              ),
              child: SafeArea(top: false, child: saveButton),
            ),
        ],
      );
    }
    return SafeArea(
      top: false,
      child: Padding(
        // 키보드가 올라오면 그만큼 시트를 밀어 올린다.
        padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
        child: SizedBox(height: sheetHeight, child: body),
      ),
    );
  }
}

/// 처음 만들 때 더 넣는 뜻 하나의 입력칸.
class _ExtraMeaning {
  final meaning = TextEditingController();
  final contextMeaning = TextEditingController();
  TextEditingController? sentence;

  void dispose() {
    meaning.dispose();
    contextMeaning.dispose();
    sentence?.dispose();
  }
}
