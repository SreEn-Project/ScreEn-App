import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../../app/router.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../app/theme/app_type.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../view_models/word_search_view_model.dart';
import '../view_models/wordbooks_view_model.dart';
import '../widgets/fold_section.dart';
import '../widgets/language_grid.dart';
import '../widgets/word_line.dart';
import '../widgets/wordbook_card.dart';

/// 단어 · 단어장 검색 (AD-05, 시안 "단어장 검색" · "검색 결과"). 바가 곧 검색 칸이다.
/// 입력 전: 언어 칸 → 최근 검색 → 광고 자리. 입력했거나 언어를 고르면: "단어장 N" · "단어 N" 묶음.
class WordSearchScreen extends ConsumerStatefulWidget {
  const WordSearchScreen({super.key});

  @override
  ConsumerState<WordSearchScreen> createState() => _WordSearchScreenState();
}

class _WordSearchScreenState extends ConsumerState<WordSearchScreen> {
  final _input = TextEditingController();

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  WordSearchViewModel get _model =>
      ref.read(wordSearchViewModelProvider.notifier);

  void _search(String query) {
    _input.value = TextEditingValue(
      text: query,
      selection: TextSelection.collapsed(offset: query.length),
    );
    _model.setQuery(query);
  }

  Future<void> _open(String path) async {
    final model = _model;
    await model.remember();
    if (!mounted) return;
    await context.push(path);
    if (mounted) await model.refresh();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(wordSearchViewModelProvider).value;
    final samples = ref.watch(wordbookSamplesProvider).value ?? const {};

    return PopScope(
      canPop: state?.language == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _model.setLanguage(null);
      },
      child: AppPage(
        header: AppHeader.custom(
          content: Row(
            children: [
              AppIconButton(
                icon: Symbols.arrow_back_ios_new_rounded,
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                plain: true,
                size: 32,
                iconSize: 20,
                onPressed: () => Navigator.of(context).maybePop(),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppBarSearchField(
                  controller: _input,
                  hint: l10n.searchHint,
                  clearLabel: l10n.searchRemove,
                  onChanged: (v) => _model.setQuery(v),
                  onSubmitted: (v) => _model.remember(v),
                ),
              ),
            ],
          ),
        ),
        padding: EdgeInsets.zero,
        topPadding: state?.searching ?? false ? 0 : 21,
        placeholder:
            state != null &&
                state.searching &&
                state.bookHits.isEmpty &&
                state.wordHits.isEmpty
            ? AppEmptyState(
                icon: Symbols.search_off_rounded,
                title: l10n.vocabNoResult,
              )
            : null,
        children: [
          if (state == null)
            const SizedBox.shrink()
          else if (!state.searching)
            ..._start(context, state)
          else
            ..._results(context, state, samples),
        ],
      ),
    );
  }

  List<Widget> _start(BuildContext context, WordSearchState state) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    const side = EdgeInsets.symmetric(horizontal: AppTokens.pagePadding);

    Widget recentRow(String query) => Padding(
      padding: side,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: theme.colorScheme.outline)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Pressable(
                onTap: () => _search(query),
                scale: 0.99,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 13,
                    horizontal: 2,
                  ),
                  child: Text(
                    query,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontSize: AppType.bodyL,
                    ),
                  ),
                ),
              ),
            ),
            AppIconButton(
              icon: Symbols.close_rounded,
              tooltip: l10n.searchRemove,
              plain: true,
              size: 36,
              iconSize: 16,
              onPressed: () => _model.forget(query),
            ),
          ],
        ),
      ),
    );

    return [
      Padding(
        padding: side,
        child: SectionLabel(
          l10n.searchLanguages(LanguageGrid.languageCount),
          small: true,
        ),
      ),
      const SizedBox(height: AppTokens.space12),
      LanguageGrid(
        counts: state.languageCounts,
        selected: state.language,
        onSelected: (code) => _model.setLanguage(code),
      ),
      const SizedBox(height: AppTokens.space16),
      Padding(
        padding: side,
        child: SectionLabel(
          l10n.searchRecent,
          small: true,
          actionLabel: state.recent.isEmpty ? null : l10n.searchClearAll,
          chevron: false,
          onAction: () => _model.forgetAll(),
        ),
      ),
      const SizedBox(height: AppTokens.space8),
      if (state.recent.isEmpty)
        Padding(
          padding: side.copyWith(top: 13, bottom: 13),
          child: Text(l10n.searchRecentEmpty, style: theme.textTheme.bodySmall),
        )
      else
        for (final query in state.recent) recentRow(query),
      const SizedBox(height: 80),
      const Padding(padding: side, child: AppAdSlot.large()),
    ];
  }

  List<Widget> _results(
    BuildContext context,
    WordSearchState state,
    Map<int, List<String>> samples,
  ) {
    final l10n = AppLocalizations.of(context);
    final books = state.bookHits;
    final words = state.wordHits;
    final order = {for (final (i, b) in state.books.indexed) b.id: i};
    return [
      if (books.isNotEmpty)
        FoldSection(
          key: const ValueKey('books'),
          title: l10n.searchBooksBand(books.length),
          children: [
            for (final b in books)
              WordbookCard(
                book: b,
                pastel: wordbookPastel(b, order[b.id]!),
                samples: samples[b.id] ?? const [],
                query: state.query,
                onTap: () => _open(AppRoutes.wordbookPath(b.id)),
              ),
          ],
        ),
      if (words.isNotEmpty)
        FoldSection(
          key: const ValueKey('words'),
          title: l10n.searchWordsBand(words.length),
          children: [
            for (final w in words)
              WordLine(
                word: w,
                query: state.query,
                tag: [
                  for (final b in state.books)
                    if (w.wordbookIds.contains(b.id)) b.name,
                ].firstOrNull,
                onTap: () => _open(AppRoutes.wordPath(w.id)),
              ),
          ],
        ),
    ];
  }
}
