import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../../app/router.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../app/theme/app_type.dart';
import '../../../../core/l10n/korean.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/vocabulary.dart';
import '../view_models/wordbooks_view_model.dart';
import '../view_models/wrong_words_view_model.dart';
import '../widgets/vocabulary_sheets.dart';
import '../widgets/word_edit_sheet.dart';
import '../widgets/wordbook_card.dart';

/// 학습 시작 (L-01, AD-07, 시안 "학습 시작"): 위에는 고른 단어장 목록, 아래에는 고정된
/// 학습 범위 · 학습 방식 타일(AD-08 · 09 · 11 · 12 · 13) · 시작 버튼.
class LearningStartScreen extends ConsumerStatefulWidget {
  const LearningStartScreen({super.key, this.initialWordbookId});

  /// 미리 골라 둘 단어장 (단어장 상세에서 들어올 때).
  final int? initialWordbookId;

  @override
  ConsumerState<LearningStartScreen> createState() =>
      _LearningStartScreenState();
}

class _LearningStartScreenState extends ConsumerState<LearningStartScreen> {
  Set<int> _selectedIds = {};

  /// 고른 학습 방식 (새 시안: 타일을 골라 두고 아래 버튼으로 시작).
  int _mode = 0;

  /// 학습 범위 (시안 "학습 범위"): 전체 / 일부만 N개.
  bool _part = false;
  int _count = 20;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialWordbookId;
    if (initial != null) _selectedIds = {initial};
  }

  /// 고른 단어장 중 실제로 있는 것. 하나도 없으면 첫 단어장.
  WordbookSelection _selection(List<Wordbook> books) {
    if (_selectedIds.contains(WordbookSelection.wrongBookId)) {
      return WordbookSelection(const [WordbookSelection.wrongBookId]);
    }
    final ids = {
      for (final b in books)
        if (_selectedIds.contains(b.id)) b.id,
    };
    if (ids.isEmpty && books.isNotEmpty) ids.add(books.first.id);
    return WordbookSelection(ids);
  }

  Future<void> _pick(List<Wordbook> books, WordbookSelection selection) async {
    final wrong = ref.read(wrongWordCountProvider).value ?? 0;
    final picked = await showWordbookMultiPickerSheet(
      context,
      books: books,
      selectedIds: selection.ids.toSet(),
      samples: ref.read(wordbookSamplesProvider).value ?? const {},
      wrongCount: wrong,
    );
    if (picked != null && mounted) {
      setState(() => _selectedIds = picked.toSet());
    }
  }

  /// 시안 "단어 만들기 · 새 단어 추가": 새 단어 추가 화면을 열고, 저장하면 단어 수를 다시 읽는다.
  Future<void> _makeWord(List<Wordbook> books) async {
    final l10n = AppLocalizations.of(context);
    final saved = await showWordEditSheet(
      context,
      title: l10n.vocabAddWord,
      initial: WordDraft(
        word: '',
        meaning: '',
        sourceLanguage: 'und',
        targetLanguage: Localizations.localeOf(context).languageCode,
      ),
    );
    if (saved != null) {
      await ref.read(wordbooksViewModelProvider.notifier).refresh();
      ref.invalidate(wrongWordCountProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final books = ref.watch(wordbooksViewModelProvider).value;
    final selection = books == null ? null : _selection(books);
    final wrongCount = ref.watch(wrongWordCountProvider).value ?? 0;
    final samples = ref.watch(wordbookSamplesProvider).value ?? const {};
    final Wordbook? selected = books == null
        ? null
        : selection!.isWrongBook
        ? Wordbook(
            id: WordbookSelection.wrongBookId,
            name: l10n.learnWrongBook,
            wordCount: wrongCount,
            memorizedCount: 0,
            createdAt: DateTime.now(),
          )
        : selection.summarize(books);
    final modes = [
      _Mode(
        icon: LucideIcons.layers,
        pastel: AppPastel.mint,
        title: l10n.learnCards,
        hint: l10n.learnCardsHint,
        path: AppRoutes.flashcardsPath,
      ),
      _Mode(
        icon: LucideIcons.listChecks,
        pastel: AppPastel.peach,
        title: l10n.learnTest,
        hint: l10n.learnTestHint,
        path: AppRoutes.wordTestPath,
      ),
      _Mode(
        icon: LucideIcons.link,
        pastel: AppPastel.sky,
        title: l10n.learnMatch,
        hint: l10n.learnMatchHint,
        path: AppRoutes.lineMatchPath,
      ),
      _Mode(
        icon: LucideIcons.arrowDownToLine,
        pastel: AppPastel.lilac,
        title: l10n.learnFall,
        hint: l10n.learnFallHint,
        path: AppRoutes.fallingPath,
      ),
      _Mode(
        icon: LucideIcons.puzzle,
        pastel: AppPastel.butter,
        title: l10n.learnAssemble,
        hint: l10n.learnAssembleHint,
        path: AppRoutes.assemblyPath,
      ),
    ];

    final Widget body;
    if (books == null) {
      body = const SizedBox.shrink();
    } else if (books.isEmpty) {
      body = Padding(
        padding: const EdgeInsets.all(AppTokens.pagePadding),
        child: Column(
          children: [
            const IconBadge(icon: Symbols.menu_book_rounded, size: 48),
            const SizedBox(height: AppTokens.space12),
            Text(l10n.learnNoBooks, style: theme.textTheme.titleMedium),
            const SizedBox(height: AppTokens.space4),
            Text(
              l10n.learnNoBooksHint,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      );
    } else {
      final picked = [
        for (final (i, book) in books.indexed)
          if (selection!.ids.contains(book.id)) (i, book),
      ];
      final colors = theme.colorScheme;
      void pick() => _pick(books, selection!);
      body = ListView(
        padding: const EdgeInsets.only(top: AppTokens.space12),
        children: [
          _BooksHeader(
            books: selection!.isWrongBook ? 1 : picked.length,
            words: selected?.wordCount ?? 0,
            onChange: pick,
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              border: Border.symmetric(
                horizontal: BorderSide(color: colors.outlineVariant),
              ),
            ),
            child: Column(
              children: [
                if (selection.isWrongBook)
                  WrongBookRow(
                    count: wrongCount,
                    verticalPadding: 10,
                    onTap: pick,
                  )
                else
                  for (final (n, (i, book)) in picked.indexed) ...[
                    if (n > 0)
                      Container(height: 1, color: colors.outlineVariant),
                    WordbookCard(
                      book: book,
                      pastel: wordbookPastel(book, i),
                      samples: samples[book.id] ?? const [],
                      swatchSize: 44,
                      ringSize: 36,
                      verticalPadding: 10,
                      onTap: pick,
                    ),
                  ],
              ],
            ),
          ),
        ],
      );
    }

    final total = selected?.wordCount ?? 0;
    final ready = selected != null && total > 0;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: AppHeaderColumn(
          children: [
            AppHeader(title: l10n.learnStartTitle),
            Expanded(child: body),
            if (books != null && books.isNotEmpty)
              AppBottomBar(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _RangePicker(
                      total: total,
                      part: _part,
                      count: _count.clamp(1, total < 1 ? 1 : total),
                      onPart: (v) => setState(() => _part = v),
                      onCount: (v) => setState(() => _count = v),
                    ),
                    const SizedBox(height: AppTokens.space12),
                    _ModeGrid(
                      modes: modes,
                      selected: _mode,
                      enabled: ready,
                      onSelect: (i) => setState(() => _mode = i),
                      trailing: _ModeTile(
                        icon: LucideIcons.pencilLine,
                        pastel: AppPastel.rose,
                        title: l10n.learnMakeWord,
                        hint: l10n.learnMakeWordHint,
                        onTap: () => _makeWord(books),
                      ),
                    ),
                    const SizedBox(height: AppTokens.space12),
                    AppButton(
                      label: l10n.learnStartWith(
                        _withParticle(context, modes[_mode].title),
                      ),
                      height: 52,
                      onPressed: ready
                          ? () {
                              final n = _count.clamp(1, total);
                              final path = modes[_mode].path(selection!.ids);
                              // 일부만: ?n=개수 (전체보다 적을 때만).
                              context.push(
                                _part && n < total ? '$path?n=$n' : path,
                              );
                            }
                          : null,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// "학습할 단어장 · 2개 · 150단어 | 변경 ›".
class _BooksHeader extends StatelessWidget {
  const _BooksHeader({
    required this.books,
    required this.words,
    required this.onChange,
  });

  final int books;
  final int words;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final style = theme.textTheme.bodySmall?.copyWith(
      fontSize: AppType.body,
      color: theme.colorScheme.primary,
    );
    return Pressable(
      onTap: onChange,
      scale: 1,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppTokens.pagePadding,
          0,
          AppTokens.pagePadding,
          AppTokens.space12,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text.rich(
                TextSpan(
                  text: '${l10n.learnBooksHeader} ',
                  style: style?.copyWith(fontWeight: FontWeight.w700),
                  children: [
                    TextSpan(
                      text: l10n.learnBooksSummary(books, words),
                      style: style?.copyWith(fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
            ),
            AppMoreLink(
              l10n.learnChange,
              fontSize: AppType.body,
              weight: FontWeight.w400,
              padding: EdgeInsets.zero,
            ),
          ],
        ),
      ),
    );
  }
}

/// 한국어는 "카드로 시작"처럼 조사를 붙인다.
String _withParticle(BuildContext context, String mode) =>
    Localizations.localeOf(context).languageCode == 'ko'
    ? '$mode${directionParticle(mode)}'
    : mode;

class _Mode {
  const _Mode({
    required this.icon,
    required this.pastel,
    required this.title,
    required this.hint,
    required this.path,
  });

  final IconData icon;
  final AppPastel pastel;
  final String title;
  final String hint;
  final String Function(List<int> ids) path;
}

/// 학습 방식 2열 파스텔 타일 (시안 `.mc`): 높이 80, 이름 16 · 설명 12 + 오른쪽 아래 흐린 큰 아이콘.
/// 고른 타일은 초록 2dp 테두리 + 오른쪽 위 체크.
class _ModeGrid extends StatelessWidget {
  const _ModeGrid({
    required this.modes,
    required this.selected,
    required this.enabled,
    required this.onSelect,
    required this.trailing,
  });

  final List<_Mode> modes;
  final int selected;
  final bool enabled;
  final ValueChanged<int> onSelect;

  /// 고르지 않고 누르면 바로 동작하는 마지막 타일 (단어 만들기).
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    final tiles = [
      for (final (i, mode) in modes.indexed)
        Opacity(
          opacity: enabled ? 1 : 0.45,
          child: _ModeTile(
            icon: mode.icon,
            pastel: mode.pastel,
            title: mode.title,
            hint: mode.hint,
            selected: enabled && i == selected,
            onTap: enabled ? () => onSelect(i) : null,
          ),
        ),
      trailing,
    ];
    return Column(
      children: [
        for (var i = 0; i < tiles.length; i += 2) ...[
          if (i > 0) const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: tiles[i]),
              const SizedBox(width: 10),
              Expanded(
                child: i + 1 < tiles.length ? tiles[i + 1] : const SizedBox(),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _ModeTile extends StatelessWidget {
  const _ModeTile({
    required this.icon,
    required this.pastel,
    required this.title,
    required this.hint,
    required this.onTap,
    this.selected = false,
  });

  final IconData icon;
  final AppPastel pastel;
  final String title;
  final String hint;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = context.tokens.pastel(pastel);
    final scaler = MediaQuery.textScalerOf(context);
    return SizedBox(
      height: 80 + (scaler.scale(AppType.titleL) - AppType.titleL) * 2,
      child: AppPastelCard(
        pastel: pastel,
        selected: selected,
        onTap: onTap,
        padding: EdgeInsets.zero,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppTokens.radiusCard - 2),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned(
                right: -16,
                bottom: -14,
                child: Transform.rotate(
                  angle: -0.17,
                  child: Icon(
                    icon,
                    size: 70,
                    color: style.text.withValues(alpha: 0.18),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(selected ? 10 : 12)
                    .copyWith(left: selected ? 12 : 14),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontSize: AppType.titleL,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      hint,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: AppType.caption,
                      ),
                    ),
                  ],
                ),
              ),
              if (selected)
                const Positioned(
                  top: 10,
                  right: 10,
                  child: AppCheckDot(size: 22),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 학습 범위 (시안 "학습 범위"): 전체 | 일부만, 일부만이면 −10 − N + +10 로 개수를 고른다.
class _RangePicker extends StatelessWidget {
  const _RangePicker({
    required this.total,
    required this.part,
    required this.count,
    required this.onPart,
    required this.onCount,
  });

  final int total;
  final bool part;
  final int count;
  final ValueChanged<bool> onPart;
  final ValueChanged<int> onCount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    void step(int delta) =>
        onCount((count + delta).clamp(1, total < 1 ? 1 : total));

    // 시안 `.rstep i`: ±10은 46폭 연초록, ±1은 40폭 회녹색.
    Widget stepButton(String label, int delta) {
      final one = delta.abs() == 1;
      return Pressable(
        onTap: total > 0 ? () => step(delta) : null,
        semanticLabel: label,
        child: Container(
          width: one ? 40 : 46,
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: one ? colors.surfaceContainer : colors.primaryContainer,
            borderRadius: BorderRadius.circular(AppTokens.radiusS),
          ),
          child: Text(
            label,
            style: theme.textTheme.titleMedium?.copyWith(
              fontSize: one ? AppType.tile : AppType.bodyL,
              fontWeight: FontWeight.w700,
              color: colors.primary,
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.learnRange,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontSize: AppType.body,
                  fontWeight: FontWeight.w700,
                  color: colors.primary,
                ),
              ),
            ),
            Text(
              l10n.learnRangeOf(total, part ? count : total),
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: AppType.body,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppTokens.space8),
        AppSegmented<bool>(
          values: const [false, true],
          selected: part,
          label: (v) => v ? l10n.learnRangePart : l10n.learnRangeAll,
          onChanged: onPart,
          enabled: total > 0,
        ),
        if (part) ...[
          const SizedBox(height: AppTokens.space8),
          Row(
            children: [
              stepButton('−10', -10),
              const SizedBox(width: AppTokens.space8),
              stepButton('−', -1),
              Expanded(
                child: Text(
                  l10n.learnRangeCount(count),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontSize: AppType.heading,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              stepButton('+', 1),
              const SizedBox(width: AppTokens.space8),
              stepButton('+10', 10),
            ],
          ),
        ],
      ],
    );
  }
}
