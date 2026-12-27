import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../../app/router.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/l10n/korean.dart';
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
import '../widgets/word_list_sheets.dart';
import '../../../../app/theme/app_type.dart';

/// 단어장 상세 (X-04, AD-05): "단어 N" 띠 위 칩으로 정렬 · 보기 방식, 이동 · 삭제 · 외운 단어 체크, 탭하면 단어 상세.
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
    final sort = ref.watch(wordSortProvider);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: AppHeaderColumn(
          children: [
            AppHeader(
              title: name ?? l10n.vocabTitle,
              trailing: Builder(
                builder: (anchor) => AppIconButton(
                  icon: LucideIcons.ellipsisVertical,
                  iconSize: 22,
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
                  // 정렬 · 보기 방식: 모든 단어 목록에 같이 적용된다.
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppTokens.pagePadding,
                        vertical: AppTokens.space8,
                      ),
                      child: Wrap(
                        alignment: WrapAlignment.end,
                        spacing: AppTokens.space8,
                        runSpacing: AppTokens.space8,
                        children: [
                          AppPopupMenu<WordSort>(
                            label: wordSortLabel(l10n, sort),
                            values: WordSort.values,
                            selected: sort,
                            itemLabel: (v) => wordSortLabel(l10n, v),
                            onSelected: ref.read(wordSortProvider.notifier).set,
                            pillMargin: EdgeInsets.zero,
                          ),
                          AppPopupMenu<WordViewMode>(
                            label: wordViewShortLabel(l10n, viewMode),
                            values: WordViewMode.values,
                            selected: viewMode,
                            itemLabel: (v) => wordViewLabel(l10n, v),
                            onSelected: ref
                                .read(wordViewModeProvider.notifier)
                                .set,
                            pillMargin: EdgeInsets.zero,
                          ),
                        ],
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: AppSectionBand(l10n.vocabWordsBand(words.length)),
                  ),
                  if (words.isEmpty)
                    // 띠 아래부터 아래 단추 위까지 남은 영역의 정가운데.
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: state == null
                          ? const SizedBox.shrink()
                          : Center(
                              child: AppEmptyState(
                                icon: Symbols.menu_book_rounded,
                                title: state.filtered
                                    ? l10n.vocabNoResult
                                    : l10n.vocabNoWords,
                              ),
                            ),
                    )
                  else
                    // 기본 제공 단어장은 수천 개라 보이는 줄만 그린다.
                    AppTileSliver(
                      itemCount: words.length,
                      itemBuilder: (context, i) {
                        final word = words[i];
                        return WordCard(
                          key: ValueKey(word.id),
                          word: word,
                          onTap: () async {
                            await context.push(AppRoutes.wordPath(word.id));
                            // 상세에서 지우거나 옮겼을 수 있다.
                            await model.refresh();
                          },
                          mode: viewMode,
                          onMore: (anchor) =>
                              _showActions(context, anchor, ref, word),
                        );
                      },
                    ),
                  if (words.isNotEmpty)
                    const SliverToBoxAdapter(
                      child: SizedBox(height: AppTokens.sectionGap),
                    ),
                ],
              ),
            ),
            // 단어 추가 · 테스트 보기는 목록과 따로 아래에 고정한다.
            AppBottomBar(
              child: Row(
                children: [
                  // 기본 제공 단어장에는 단어를 직접 담지 않는다 (AD-24).
                  if (!(book?.isBuiltIn ?? false)) ...[
                    Expanded(
                      child: AppButton.secondary(
                        label: l10n.vocabAddWord,
                        quietBorder: true,
                        height: 52,
                        onPressed: () => _addWord(context, model),
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: AppButton(
                      label: l10n.vocabTakeTest,
                      height: 52,
                      onPressed: total == 0
                          ? null
                          // 학습 시작에서 이 단어장을 골라 둔 채 학습 방식을 고른다.
                          : () => context.push(
                              AppRoutes.learningWith(wordbookId),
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

  /// ⋮ 메뉴: 이름 · 색 · 아이콘 편집 / 단어장 삭제(확인창). 정렬 · 보기 방식은 목록 위 칩에 있다.
  Future<void> _showMenu(
    BuildContext context,
    BuildContext anchor,
    WidgetRef ref,
    Wordbook book,
  ) async {
    final l10n = AppLocalizations.of(context);
    final books = ref.read(wordbooksViewModelProvider.notifier);
    final action = await showAppMenu<_BookAction>(
      context,
      anchor: anchor,
      items: [
        if (!book.isBuiltIn)
          AppMenuItem(value: _BookAction.edit, label: l10n.vocabMenuEdit),
        AppMenuItem(
          value: _BookAction.delete,
          label: l10n.vocabMenuDeleteBook,
          destructive: true,
        ),
      ],
    );
    if (action == null || !context.mounted) return;
    switch (action) {
      case _BookAction.edit:
        await context.push(AppRoutes.wordbookEditPath(book.id));
        await books.refresh();
      case _BookAction.delete:
        final confirmed = await showDeleteConfirmSheet(
          context,
          title: l10n.vocabDeleteBookTitle(
            Localizations.localeOf(context).languageCode == 'ko'
                ? '${book.name}${objectParticle(book.name)}'
                : book.name,
          ),
          body: book.isBuiltIn
              ? l10n.builtInDeleteBody
              : l10n.vocabDeleteBookBody,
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
        AppMenuItem(value: WordAction.detail, label: l10n.vocabActionDetail),
        AppMenuItem(
          value: WordAction.memorize,
          label: word.memorized
              ? l10n.vocabActionUnmemorize
              : l10n.vocabActionMemorize,
        ),
        AppMenuItem(
          value: WordAction.delete,
          label: l10n.vocabRemoveFromBook,
          destructive: true,
        ),
      ],
      width: 210,
    );
    if (action == null || !context.mounted) return;
    switch (action) {
      case WordAction.detail:
        await context.push(AppRoutes.wordPath(word.id));
        await model.refresh();
      case WordAction.memorize:
        await model.setMemorized(word.id, memorized: !word.memorized);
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

enum _BookAction { edit, delete }
