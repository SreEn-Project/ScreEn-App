import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../../app/router.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/vocabulary.dart';
import '../view_models/wordbook_detail_view_model.dart';
import '../view_models/wordbooks_view_model.dart';
import '../widgets/vocabulary_sheets.dart';
import '../widgets/word_card.dart';
import '../widgets/word_edit_sheet.dart';

/// 단어장 상세 (X-04, AD-05): 단어 검색 · 정렬 · 이동 · 삭제 · 외운 단어 체크, 탭하면 단어 상세.
class WordbookDetailScreen extends ConsumerWidget {
  const WordbookDetailScreen({super.key, required this.wordbookId});

  final int wordbookId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final provider = wordbookDetailViewModelProvider(wordbookId);
    final state = ref.watch(provider).value;
    final model = ref.read(provider.notifier);
    final name = ref
        .watch(wordbooksViewModelProvider)
        .value
        ?.where((book) => book.id == wordbookId)
        .firstOrNull
        ?.name;
    final words = state?.words ?? const <VocabularyWord>[];
    final sorts = {
      WordSort.newest: l10n.vocabSortNewest,
      WordSort.oldest: l10n.vocabSortOldest,
      WordSort.alphabetical: l10n.vocabSortAlphabetical,
      WordSort.accuracyHigh: l10n.vocabSortAccuracyHigh,
      WordSort.accuracyLow: l10n.vocabSortAccuracyLow,
    };
    final filters = {
      WordFilter.all: l10n.vocabFilterAll,
      WordFilter.notStudied: l10n.vocabFilterNotStudied,
      WordFilter.low: l10n.vocabFilterLow,
      WordFilter.mid: l10n.vocabFilterMid,
      WordFilter.high: l10n.vocabFilterHigh,
    };
    final sort = state?.sort ?? WordSort.newest;
    final filter = state?.filter ?? WordFilter.all;
    final book = ref
        .watch(wordbooksViewModelProvider)
        .value
        ?.where((b) => b.id == wordbookId)
        .firstOrNull;

    final memorized = book?.memorizedCount ?? 0;
    final total = book?.wordCount ?? 0;
    final ratio = total == 0 ? 0.0 : memorized / total;
    final mint = context.tokens.pastel(AppPastel.mint);

    return Scaffold(
      body: SafeArea(
        child: AppHeaderColumn(
          children: [
            AppHeader(
              title: name ?? l10n.vocabTitle,
              trailing: AppIconButton(
                icon: Symbols.more_vert_rounded,
                tooltip: l10n.vocabMenu,
                plain: true,
                size: 44,
                onPressed: book == null
                    ? null
                    : () => _showMenu(context, ref, book),
              ),
            ),
            Expanded(
              child: CustomScrollView(
                slivers: [
                  // 요약: 민트 면 + 외운 비율 링.
                  SliverToBoxAdapter(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppTokens.pagePadding,
                        vertical: AppTokens.space16,
                      ),
                      decoration: BoxDecoration(gradient: mint.surface),
                      child: Row(
                        children: [
                          AppProgressRing(
                            value: ratio,
                            label: '${(ratio * 100).round()}%',
                            size: 64,
                            strokeWidth: 7,
                          ),
                          const SizedBox(width: AppTokens.space16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (book != null && book.accuracy != null)
                                  Text(
                                    l10n.vocabBookAccuracy(
                                      (book.accuracy! * 100).round(),
                                      book.correctCount,
                                      book.attemptCount,
                                    ),
                                    style: theme.textTheme.labelLarge?.copyWith(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: mint.text,
                                    ),
                                  ),
                                const SizedBox(height: 2),
                                Text(
                                  l10n.homeMemorizedRatio(memorized, total),
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(AppTokens.space12).copyWith(
                        left: AppTokens.pagePadding,
                        right: AppTokens.pagePadding,
                      ),
                      child: Column(
                        children: [
                          AppSearchField(
                            hint: l10n.vocabSearchHint,
                            onChanged: model.setQuery,
                          ),
                          const SizedBox(height: AppTokens.space12),
                          Row(
                            children: [
                              AppPopupMenu<WordSort>(
                                icon: Symbols.swap_vert_rounded,
                                label: sorts[sort]!,
                                values: WordSort.values,
                                selected: sort,
                                itemLabel: (v) => sorts[v]!,
                                onSelected: model.setSort,
                              ),
                              const SizedBox(width: AppTokens.space8),
                              AppPopupMenu<WordFilter>(
                                icon: Symbols.filter_list_rounded,
                                label: filter == WordFilter.all
                                    ? l10n.vocabFilterLabel
                                    : filters[filter]!,
                                values: WordFilter.values,
                                selected: filter,
                                itemLabel: (v) => filters[v]!,
                                onSelected: model.setFilter,
                                active: filter != WordFilter.all,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: AppSectionBand(l10n.vocabWordsBand(words.length)),
                  ),
                  if (words.isEmpty)
                    SliverToBoxAdapter(
                      child: state == null
                          ? const SizedBox.shrink()
                          : AppEmptyState(
                              icon: Symbols.menu_book_rounded,
                              title: state.filtered
                                  ? l10n.vocabNoResult
                                  : l10n.vocabNoWords,
                            ),
                    )
                  else
                    SliverToBoxAdapter(
                      child: AppTileGroup(
                        children: [
                          for (final word in words)
                            WordCard(
                              word: word,
                              onTap: () async {
                                await context.push(AppRoutes.wordPath(word.id));
                                // 상세에서 지우거나 옮겼을 수 있다.
                                await model.refresh();
                              },
                              onToggleMemorized: () => model.setMemorized(
                                word.id,
                                memorized: !word.memorized,
                              ),
                              onMore: () => _showActions(context, ref, word),
                            ),
                        ],
                      ),
                    ),
                  const SliverToBoxAdapter(
                    child: SizedBox(height: AppTokens.sectionGap),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppTokens.pagePadding,
                AppTokens.space12,
                AppTokens.pagePadding,
                AppTokens.space16,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: AppButton.secondary(
                      label: l10n.vocabAddWord,
                      height: 52,
                      onPressed: () => _addWord(context, model),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: AppButton(
                      label: l10n.vocabTakeTest,
                      height: 52,
                      onPressed: total == 0
                          ? null
                          : () => context.push(
                              AppRoutes.wordTestPath([wordbookId]),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// ⋮ 메뉴: 이름 변경 · 삭제(되돌릴 수 없어 확인창).
  Future<void> _showMenu(
    BuildContext context,
    WidgetRef ref,
    Wordbook book,
  ) async {
    final l10n = AppLocalizations.of(context);
    final books = ref.read(wordbooksViewModelProvider.notifier);
    final action = await showWordbookMenuSheet(context);
    if (action == null || !context.mounted) return;
    switch (action) {
      case WordbookAction.rename:
        await showWordbookNameSheet(
          context,
          title: l10n.vocabRename,
          confirmLabel: l10n.vocabSave,
          initialName: book.name,
          onSubmit: (name) => books.rename(book.id, name),
        );
      case WordbookAction.color:
        final color = await showWordbookColorSheet(
          context,
          selected: book.color,
        );
        if (color != null) await books.setColor(book.id, color);
      case WordbookAction.delete:
        final confirmed = await showDeleteConfirmSheet(
          context,
          title: l10n.vocabDeleteBookTitle(book.name),
          body: book.wordCount > 0
              ? l10n.vocabDeleteBookBody(book.wordCount)
              : null,
        );
        if (!confirmed) return;
        await books.delete(book.id);
        if (context.mounted) context.pop();
    }
  }

  /// 직접 단어 추가: 편집 시트에서 이 단어장에 저장한다.
  Future<void> _addWord(
    BuildContext context,
    WordbookDetailViewModel model,
  ) async {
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
      wordbookId: wordbookId,
    );
    if (saved != null) await model.refresh();
  }

  Future<void> _showActions(
    BuildContext context,
    WidgetRef ref,
    VocabularyWord word,
  ) async {
    final model = ref.read(
      wordbookDetailViewModelProvider(wordbookId).notifier,
    );
    final action = await showWordActionsSheet(context);
    if (action == null || !context.mounted) return;
    switch (action) {
      case WordAction.edit:
        final l10n = AppLocalizations.of(context);
        final edited = await showWordEditSheet(
          context,
          title: l10n.vocabEditWord,
          initial: word.toDraft(),
          editingId: word.id,
        );
        if (edited != null) await model.refresh();
      case WordAction.move:
        final books = await ref.read(wordbooksViewModelProvider.future);
        if (!context.mounted) return;
        final target = await showWordbookPickerSheet(
          context,
          books: books,
          exceptId: wordbookId,
        );
        if (target != null) await model.move(word.id, target);
      case WordAction.addTo:
        final l10n = AppLocalizations.of(context);
        final books = await ref.read(wordbooksViewModelProvider.future);
        if (!context.mounted) return;
        final target = await showWordbookPickerSheet(
          context,
          books: books,
          exceptId: wordbookId,
          title: l10n.vocabAddToTitle,
        );
        if (target == null || !context.mounted) return;
        final added = await model.addTo(word.id, target);
        if (!context.mounted) return;
        AppToast.show(
          context,
          added ? l10n.vocabAddedToast : l10n.vocabAddDuplicate,
        );
      case WordAction.delete:
        final l10n = AppLocalizations.of(context);
        final confirmed = await showDeleteConfirmSheet(
          context,
          title: l10n.vocabRemoveFromBookTitle,
          body: word.word,
        );
        if (confirmed) await model.delete(word.id);
    }
  }
}
