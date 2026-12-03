import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../../app/router.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../history/presentation/widgets/history_card.dart';
import '../../domain/entities/vocabulary.dart';
import '../view_models/word_view_mode.dart';
import '../view_models/wordbook_detail_view_model.dart';
import '../view_models/wordbooks_view_model.dart';
import '../widgets/vocabulary_sheets.dart';
import '../widgets/word_card.dart';
import '../widgets/word_edit_sheet.dart';
import '../../../../app/theme/app_type.dart';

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
    final book = ref
        .watch(wordbooksViewModelProvider)
        .value
        ?.where((b) => b.id == wordbookId)
        .firstOrNull;

    final memorized = book?.memorizedCount ?? 0;
    final total = book?.wordCount ?? 0;
    final ratio = total == 0 ? 0.0 : memorized / total;
    final colors = theme.colorScheme;
    final locale = Localizations.localeOf(context).languageCode;
    final viewMode = ref.watch(wordViewModeProvider);

    return Scaffold(
      body: SafeArea(
        child: AppHeaderColumn(
          children: [
            AppHeader(
              title: name ?? l10n.vocabTitle,
              trailing: Builder(
                builder: (anchor) => AppIconButton(
                  icon: Symbols.more_vert_rounded,
                  tooltip: l10n.vocabMenu,
                  plain: true,
                  size: 44,
                  onPressed: book == null
                      ? null
                      : () => _showMenu(context, anchor, ref, book),
                ),
              ),
            ),
            Expanded(
              child: CustomScrollView(
                slivers: [
                  // 요약: 흰 면 + 외운 비율 링 + 언어 방향 · 외운 단어.
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppTokens.pagePadding,
                        vertical: AppTokens.space16,
                      ),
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
                                if (_direction(words, locale) case final text?)
                                  Text(
                                    text,
                                    style: theme.textTheme.labelLarge?.copyWith(
                                      fontSize: AppType.caption,
                                      fontWeight: FontWeight.w700,
                                      color: colors.primary,
                                    ),
                                  ),
                                const SizedBox(height: 2),
                                Text(
                                  l10n.homeMemorizedRatio(memorized, total),
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontSize: AppType.titleL,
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
                    child: AppSectionBand(
                      l10n.vocabWordsBand(words.length),
                      trailing: switch (viewMode) {
                        WordViewMode.both => null,
                        WordViewMode.wordOnly => Text(
                          l10n.vocabModeWordOnly,
                          style: theme.textTheme.bodySmall,
                        ),
                        WordViewMode.meaningOnly => Text(
                          l10n.vocabModeMeaningOnly,
                          style: theme.textTheme.bodySmall,
                        ),
                      },
                    ),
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
                              mode: viewMode,
                              onMore: (anchor) =>
                                  _showActions(context, anchor, ref, word),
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
                40,
                AppTokens.space12,
                40,
                AppTokens.space16,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: AppButton.secondary(
                      label: l10n.vocabAddWord,
                      quietBorder: true,
                      height: 54,
                      onPressed: () => _addWord(context, model),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: AppButton(
                      label: l10n.vocabTakeTest,
                      height: 54,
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

  /// 단어들에 가장 많은 원문 → 번역 언어 ("영어 → 한국어"). 알 수 없으면 null.
  String? _direction(List<VocabularyWord> words, String locale) {
    final counts = <(String, String), int>{};
    for (final w in words) {
      if (w.sourceLanguage == 'und') continue;
      final key = (w.sourceLanguage, w.targetLanguage);
      counts[key] = (counts[key] ?? 0) + 1;
    }
    if (counts.isEmpty) return null;
    final (from, to) = counts.entries
        .reduce((a, b) => b.value > a.value ? b : a)
        .key;
    return '${historyLanguageName(from, locale)} → '
        '${historyLanguageName(to, locale)}';
  }

  /// ⋮ 메뉴 (시안 "단어장 메뉴" 팝업): 이름 · 색 · 아이콘 편집 / 단어 정렬 / 보기 방식 / 단어장 삭제(확인창).
  Future<void> _showMenu(
    BuildContext context,
    BuildContext anchor,
    WidgetRef ref,
    Wordbook book,
  ) async {
    final l10n = AppLocalizations.of(context);
    final books = ref.read(wordbooksViewModelProvider.notifier);
    final detail = ref.read(wordbookDetailViewModelProvider(wordbookId));
    final sort = detail.value?.sort ?? WordSort.newest;
    final viewMode = ref.read(wordViewModeProvider);
    final action = await showAppMenu<_BookAction>(
      context,
      anchor: anchor,
      items: [
        AppMenuItem(
          value: _BookAction.edit,
          label: l10n.vocabMenuEdit,
          icon: Symbols.edit_rounded,
        ),
        AppMenuItem(
          value: _BookAction.sort,
          label: l10n.vocabMenuSort,
          icon: Symbols.swap_vert_rounded,
          trailing: _sortLabel(l10n, sort),
        ),
        AppMenuItem(
          value: _BookAction.view,
          label: l10n.vocabMenuView,
          icon: Symbols.visibility_rounded,
          trailing: _viewLabel(l10n, viewMode),
        ),
        AppMenuItem(
          value: _BookAction.delete,
          label: l10n.vocabMenuDeleteBook,
          icon: Symbols.delete_rounded,
          destructive: true,
        ),
      ],
    );
    if (action == null || !context.mounted) return;
    switch (action) {
      case _BookAction.edit:
        await context.push(AppRoutes.wordbookEditPath(book.id));
        await books.refresh();
      case _BookAction.sort:
        await _showSortSheet(context, ref);
      case _BookAction.view:
        await _showViewSheet(context, ref);
      case _BookAction.delete:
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

  String _sortLabel(AppLocalizations l10n, WordSort sort) => switch (sort) {
    WordSort.newest => l10n.vocabSortNewest,
    WordSort.oldest => l10n.vocabSortOldest,
    WordSort.alphabetical => l10n.vocabSortAlphabetical,
    WordSort.accuracyHigh => l10n.vocabSortAccuracyHigh,
    WordSort.accuracyLow => l10n.vocabSortAccuracyLow,
  };

  String _viewLabel(AppLocalizations l10n, WordViewMode mode) => switch (mode) {
    WordViewMode.both => l10n.vocabViewBoth,
    WordViewMode.wordOnly => l10n.vocabViewWordOnly,
    WordViewMode.meaningOnly => l10n.vocabViewMeaningOnly,
  };

  /// 시안 "단어 정렬" 시트: 정렬 기준 + 필터.
  Future<void> _showSortSheet(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final model = ref.read(
      wordbookDetailViewModelProvider(wordbookId).notifier,
    );
    final state = ref.read(wordbookDetailViewModelProvider(wordbookId)).value;
    final filters = {
      WordFilter.all: l10n.vocabFilterAll,
      WordFilter.notStudied: l10n.vocabFilterNotStudied,
      WordFilter.low: l10n.vocabFilterLow,
      WordFilter.mid: l10n.vocabFilterMid,
      WordFilter.high: l10n.vocabFilterHigh,
    };
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setState) {
          final sort =
              ref
                  .read(wordbookDetailViewModelProvider(wordbookId))
                  .value
                  ?.sort ??
              state?.sort ??
              WordSort.newest;
          final filter =
              ref
                  .read(wordbookDetailViewModelProvider(wordbookId))
                  .value
                  ?.filter ??
              WordFilter.all;
          return SafeArea(
            top: false,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppTokens.pagePadding,
                      0,
                      AppTokens.pagePadding,
                      AppTokens.space8,
                    ),
                    child: Text(
                      l10n.vocabSortSheetTitle,
                      style: Theme.of(sheetContext).textTheme.titleLarge,
                    ),
                  ),
                  for (final v in WordSort.values)
                    AppListTile(
                      title: _sortLabel(l10n, v),
                      selected: v == sort,
                      trailing: v == sort ? null : const SizedBox.shrink(),
                      onTap: () {
                        model.setSort(v);
                        setState(() {});
                      },
                    ),
                  AppSectionBand(l10n.vocabFilterLabel),
                  for (final entry in filters.entries)
                    AppListTile(
                      title: entry.value,
                      selected: entry.key == filter,
                      trailing: entry.key == filter
                          ? null
                          : const SizedBox.shrink(),
                      onTap: () {
                        model.setFilter(entry.key);
                        setState(() {});
                      },
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// 시안 "보기 방식" 시트: 단어와 뜻 모두 / 단어만 / 뜻만. 모든 단어 목록에 적용.
  Future<void> _showViewSheet(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      useSafeArea: true,
      builder: (sheetContext) => Consumer(
        builder: (sheetContext, ref, _) {
          final current = ref.watch(wordViewModeProvider);
          return SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppTokens.pagePadding,
                    0,
                    AppTokens.pagePadding,
                    AppTokens.space4,
                  ),
                  child: Text(
                    l10n.vocabMenuView,
                    style: Theme.of(sheetContext).textTheme.titleLarge,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppTokens.pagePadding,
                    0,
                    AppTokens.pagePadding,
                    AppTokens.space8,
                  ),
                  child: Text(
                    l10n.vocabViewHint,
                    style: Theme.of(sheetContext).textTheme.bodySmall,
                  ),
                ),
                for (final mode in WordViewMode.values)
                  AppListTile(
                    title: _viewLabel(l10n, mode),
                    selected: mode == current,
                    trailing: mode == current ? null : const SizedBox.shrink(),
                    onTap: () {
                      ref.read(wordViewModeProvider.notifier).set(mode);
                      Navigator.of(sheetContext).pop();
                    },
                  ),
              ],
            ),
          );
        },
      ),
    );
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
    BuildContext anchor,
    WidgetRef ref,
    VocabularyWord word,
  ) async {
    final l10n = AppLocalizations.of(context);
    final model = ref.read(
      wordbookDetailViewModelProvider(wordbookId).notifier,
    );
    final action = await showAppMenu<WordAction>(
      context,
      anchor: anchor,
      items: [
        AppMenuItem(
          value: WordAction.detail,
          label: l10n.vocabActionDetail,
          icon: Symbols.visibility_rounded,
        ),
        AppMenuItem(
          value: WordAction.memorize,
          label: word.memorized
              ? l10n.vocabActionUnmemorize
              : l10n.vocabActionMemorize,
          icon: Symbols.check_circle_rounded,
        ),
        AppMenuItem(
          value: WordAction.edit,
          label: l10n.vocabEditWord,
          icon: Symbols.edit_rounded,
        ),
        AppMenuItem(
          value: WordAction.move,
          label: l10n.vocabMove,
          icon: Symbols.drive_file_move_rounded,
        ),
        AppMenuItem(
          value: WordAction.addTo,
          label: l10n.vocabAddTo,
          icon: Symbols.library_add_rounded,
        ),
        AppMenuItem(
          value: WordAction.delete,
          label: l10n.vocabRemoveFromBook,
          icon: Symbols.delete_rounded,
          destructive: true,
        ),
      ],
      width: 248,
    );
    if (action == null || !context.mounted) return;
    switch (action) {
      case WordAction.detail:
        await context.push(AppRoutes.wordPath(word.id));
        await model.refresh();
      case WordAction.memorize:
        await model.setMemorized(word.id, memorized: !word.memorized);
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

enum _BookAction { edit, sort, view, delete }
