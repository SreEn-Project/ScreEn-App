import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../app/theme/app_type.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/vocabulary.dart';
import '../view_models/word_detail_view_model.dart';
import '../view_models/word_edit_view_model.dart';
import '../view_models/wordbooks_view_model.dart';
import '../widgets/vocabulary_sheets.dart';

/// 단어 수정 (AD-06, 시안 "단어 수정"): 단어 · 발음 · 품사 · 뜻 여러 개 · 예문 · 들어 있는 단어장
/// + 아래 고정 "저장". 바꾼 내용은 저장을 눌러야 반영된다.
class WordEditScreen extends ConsumerStatefulWidget {
  const WordEditScreen({super.key, required this.wordId});

  final int wordId;

  @override
  ConsumerState<WordEditScreen> createState() => _WordEditScreenState();
}

class _WordEditScreenState extends ConsumerState<WordEditScreen> {
  final _word = TextEditingController();
  final _pronunciation = TextEditingController();
  final _partOfSpeech = TextEditingController();
  final _sentence = TextEditingController();
  final List<(WordMeaning?, TextEditingController)> _meanings = [];
  final Set<int> _addBooks = {};
  final Set<int> _removeBooks = {};
  VocabularyWord? _original;
  bool _busy = false;
  bool _failed = false;

  @override
  void dispose() {
    for (final c in [_word, _pronunciation, _partOfSpeech, _sentence]) {
      c.dispose();
    }
    for (final (_, c) in _meanings) {
      c.dispose();
    }
    super.dispose();
  }

  void _load(VocabularyWord? word) {
    if (_original != null || word == null) return;
    _original = word;
    _word.text = word.word;
    _pronunciation.text = word.pronunciation ?? '';
    _partOfSpeech.text = word.partOfSpeech ?? '';
    final meanings = meaningsOf(word);
    _sentence.text = meanings.first.sentence ?? '';
    for (final m in meanings) {
      _meanings.add((m, TextEditingController(text: m.meaning)));
    }
  }

  bool get _canSave =>
      !_busy &&
      _word.text.trim().isNotEmpty &&
      _meanings.any((m) => m.$2.text.trim().isNotEmpty);

  void _changed([String? _]) => setState(() => _failed = false);

  String? _blankToNull(TextEditingController c) {
    final text = c.text.trim();
    return text.isEmpty ? null : text;
  }

  Future<void> _save() async {
    final original = _original;
    if (original == null || !_canSave) return;
    setState(() {
      _busy = true;
      _failed = false;
    });
    final books = ref.read(wordbooksViewModelProvider.notifier);
    final ok = await ref
        .read(wordEditViewModelProvider.notifier)
        .applyEdit(
          original,
          WordEdit(
            word: _word.text.trim(),
            pronunciation: _blankToNull(_pronunciation),
            partOfSpeech: _blankToNull(_partOfSpeech),
            sentence: _blankToNull(_sentence),
            meanings: [
              for (final (source, c) in _meanings)
                MeaningInput(c.text.trim(), source: source),
            ],
            addBooks: _addBooks,
            removeBooks: _removeBooks,
          ),
        );
    await books.refresh();
    if (!mounted) return;
    if (!ok) {
      setState(() {
        _busy = false;
        _failed = true;
      });
      return;
    }
    AppToast.show(context, AppLocalizations.of(context).vocabEdited);
    context.pop();
  }

  void _removeMeaning(int index) {
    final removed = _meanings[index].$2;
    setState(() {
      _meanings.removeAt(index);
      _failed = false;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => removed.dispose());
  }

  Future<void> _addBook(List<Wordbook> books, Set<int> current) async {
    FocusScope.of(context).unfocus();
    final picked = await showWordbookPickerSheet(
      context,
      books: [
        for (final b in books)
          if (!current.contains(b.id)) b,
      ],
      title: AppLocalizations.of(context).vocabAddToTitle,
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (!_removeBooks.remove(picked)) _addBooks.add(picked);
      _failed = false;
    });
  }

  void _removeBook(int id, Set<int> current) {
    if (current.length <= 1) {
      AppToast.show(context, AppLocalizations.of(context).vocabKeepOneBook);
      return;
    }
    setState(() {
      if (!_addBooks.remove(id)) _removeBooks.add(id);
      _failed = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    _load(ref.watch(wordDetailViewModelProvider(widget.wordId)).value);
    final progress =
        ref.watch(wordProgressProvider(widget.wordId)).value ?? const [];
    final books = ref.watch(wordbooksViewModelProvider).value ?? const [];
    final current = {
      for (final p in progress)
        if (!_removeBooks.contains(p.wordbookId)) p.wordbookId,
      ..._addBooks,
    };

    Widget inset(Widget child, {double top = 0}) => Padding(
      padding: EdgeInsets.fromLTRB(
        AppTokens.formInset,
        top,
        AppTokens.formInset,
        0,
      ),
      child: child,
    );

    Widget addLine(String label) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(LucideIcons.plus, size: 16, color: colors.primary),
        const SizedBox(width: 6),
        Text(
          label,
          style: theme.textTheme.labelLarge?.copyWith(
            fontSize: AppType.bodyL,
            fontWeight: FontWeight.w700,
            color: colors.primary,
          ),
        ),
      ],
    );

    Widget half({
      required String label,
      required TextEditingController controller,
      required EdgeInsets padding,
    }) => Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppFormLabel(label, padding: const EdgeInsets.fromLTRB(0, 14, 0, 6)),
          AppTextField(
            controller: controller,
            hint: label,
            onChanged: _changed,
          ),
        ],
      ),
    );

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: AppHeaderColumn(
          children: [
            AppHeader(title: l10n.vocabEditWord),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppFormLabel(l10n.vocabWordHint),
                    inset(
                      AppTextField(
                        controller: _word,
                        hint: l10n.vocabWordHint,
                        onChanged: _changed,
                      ),
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 14,
                          child: half(
                            label: l10n.vocabOptPronunciation,
                            controller: _pronunciation,
                            padding: const EdgeInsets.only(
                              left: AppTokens.formInset,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppTokens.space12),
                        Expanded(
                          flex: 10,
                          child: half(
                            label: l10n.vocabOptPartOfSpeech,
                            controller: _partOfSpeech,
                            padding: const EdgeInsets.only(
                              right: AppTokens.formInset,
                            ),
                          ),
                        ),
                      ],
                    ),
                    AppFormLabel(l10n.vocabMeaningHint),
                    for (var i = 0; i < _meanings.length; i++)
                      inset(
                        AppTextField(
                          key: ObjectKey(_meanings[i].$2),
                          controller: _meanings[i].$2,
                          hint: l10n.vocabMeaningHint,
                          onChanged: _changed,
                          suffix: _meanings.length == 1
                              ? null
                              : AppIconButton(
                                  icon: LucideIcons.x,
                                  iconSize: 18,
                                  tooltip: l10n.vocabOptRemove,
                                  plain: true,
                                  size: 40,
                                  onPressed: () => _removeMeaning(i),
                                ),
                        ),
                        top: i == 0 ? 0 : AppTokens.space8,
                      ),
                    inset(
                      Pressable(
                        onTap: () => setState(
                          () => _meanings.add((null, TextEditingController())),
                        ),
                        semanticLabel: l10n.vocabAddMeaning,
                        child: Container(
                          height: 48,
                          alignment: Alignment.centerLeft,
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppTokens.space16,
                          ),
                          decoration: BoxDecoration(
                            color: colors.surface,
                            borderRadius: BorderRadius.circular(
                              AppTokens.radiusButton,
                            ),
                            border: Border.all(color: fieldLineColor(colors)),
                            boxShadow: fieldShadow(colors),
                          ),
                          child: addLine(l10n.vocabAddMeaning),
                        ),
                      ),
                      top: AppTokens.space8,
                    ),
                    AppFormLabel(l10n.vocabOptSentence),
                    inset(
                      AppTextField(
                        controller: _sentence,
                        hint: l10n.vocabOptSentence,
                        minLines: 3,
                        maxLines: 6,
                        onChanged: _changed,
                      ),
                    ),
                    AppFormLabel(l10n.vocabTitle),
                    AppTileGroup(
                      children: [
                        for (final id in current)
                          AppSettingRow(
                            title:
                                books
                                    .where((b) => b.id == id)
                                    .firstOrNull
                                    ?.name ??
                                '',
                            trailing: AppPillButton(
                              label: l10n.vocabOptRemove,
                              kind: AppPillKind.outline,
                              onPressed: () => _removeBook(id, current),
                            ),
                          ),
                        Pressable(
                          onTap: () => _addBook(books, current),
                          scale: 1,
                          semanticLabel: l10n.vocabAddBook,
                          child: Container(
                            height: 46,
                            alignment: Alignment.centerLeft,
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppTokens.pagePadding,
                            ),
                            child: addLine(l10n.vocabAddBook),
                          ),
                        ),
                      ],
                    ),
                    if (_failed)
                      inset(
                        Text(
                          l10n.vocabEditFailed,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.error,
                          ),
                        ),
                        top: AppTokens.space12,
                      ),
                    const SizedBox(height: AppTokens.sectionGap),
                  ],
                ),
              ),
            ),
            AppBottomBar(
              child: AppButton(
                label: l10n.vocabSave,
                height: 52,
                onPressed: _canSave ? _save : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
