import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../../app/router.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../app/theme/app_type.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../view_models/built_in_wordbooks_view_model.dart';
import '../view_models/wordbooks_view_model.dart';
import '../widgets/built_in_card.dart';
import '../widgets/wordbook_card.dart';

/// 단어장 목록 (X-03, AD-04, 시안 "단어장").
/// 검색 칸(바) → 전체 단어 카드 → 기본 제공 → 광고 자리 → 내 단어장(+ · 전체 보기) → 새 단어장.
/// 이름 변경 · 삭제는 단어장 상세의 ⋮ 메뉴에서 한다.
class WordbooksScreen extends ConsumerWidget {
  const WordbooksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final model = ref.read(wordbooksViewModelProvider.notifier);
    final books = ref.watch(myWordbooksProvider).value;
    final builtIn = ref.watch(builtInWordbooksProvider).value ?? const [];
    final samples = ref.watch(wordbookSamplesProvider).value ?? const {};
    final totalWords = books?.fold<int>(0, (sum, b) => sum + b.wordCount) ?? 0;

    Future<void> open(String path) async {
      await context.push(path);
      // 안에서 단어를 지우거나 옮겼을 수 있다.
      await model.refresh();
    }

    const side = EdgeInsets.symmetric(horizontal: AppTokens.pagePadding);

    final newRow = Pressable(
      onTap: () => open(AppRoutes.wordbookNew),
      semanticLabel: l10n.vocabNewBook,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTokens.pagePadding,
          vertical: 14,
        ),
        child: Row(
          children: [
            Icon(Symbols.add_rounded, size: 18, color: colors.primary),
            const SizedBox(width: 10),
            Text(
              l10n.vocabNewBook,
              style: theme.textTheme.labelLarge?.copyWith(
                fontSize: AppType.bodyL,
                fontWeight: FontWeight.w700,
                color: colors.primary,
              ),
            ),
          ],
        ),
      ),
    );

    return AppPage(
      // 시안 "단어장": 바 안에 검색 칸 (누르면 단어 · 단어장 검색).
      header: AppHeader.custom(
        content: _SearchLink(
          hint: l10n.vocabSearchHint,
          onTap: () => open(AppRoutes.wordSearch),
        ),
      ),
      withBottomNav: true,
      padding: EdgeInsets.zero,
      topPadding: 18,
      children: [
        Padding(
          padding: side,
          child: AppCard.elevated(
            onTap: () => open(AppRoutes.allWords),
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.vocabAllWords,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontSize: AppType.bodyL,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        l10n.homeStudySummary(books?.length ?? 0, totalWords),
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: AppType.caption,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Symbols.chevron_right_rounded,
                  size: 18,
                  color: colors.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppTokens.space24),
        Padding(
          padding: side,
          child: SectionLabel(
            l10n.vocabBuiltIn,
            actionLabel: l10n.vocabSeeAll,
            onAction: () => context.push(AppRoutes.builtInWordbooks),
          ),
        ),
        const SizedBox(height: AppTokens.space8),
        if (builtIn.isEmpty)
          AppEmptyState(
            icon: Symbols.library_books_rounded,
            title: l10n.vocabBuiltInEmpty,
          )
        else
          SizedBox(
            height: 182,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(
                AppTokens.pagePadding,
                AppTokens.space8,
                AppTokens.pagePadding,
                AppTokens.space24,
              ),
              itemCount: builtIn.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(width: AppTokens.space12),
              itemBuilder: (_, i) => BuiltInCard(book: builtIn[i]),
            ),
          ),
        const SizedBox(height: AppTokens.space8),
        const Padding(
          padding: side,
          child: AppAdSlot(size: '320×100', height: 100),
        ),
        const SizedBox(height: AppTokens.space16),
        Padding(
          padding: side,
          child: SectionLabel(
            l10n.vocabMyBooks,
            leadingAction: AppIconButton(
              icon: Symbols.add_rounded,
              tooltip: l10n.vocabNewBook,
              soft: true,
              size: 28,
              iconSize: 18,
              onPressed: () => open(AppRoutes.wordbookNew),
            ),
            actionLabel: l10n.vocabSeeAll,
            onAction: () => open(AppRoutes.myWordbooks),
          ),
        ),
        const SizedBox(height: AppTokens.space12),
        if (books == null)
          const SizedBox.shrink()
        else if (books.isEmpty)
          AppEmptyState(
            icon: Symbols.menu_book_rounded,
            title: l10n.vocabEmpty,
            message: l10n.vocabEmptyHint,
            action: AppButton(
              label: l10n.vocabNewBook,
              expand: false,
              onPressed: () => open(AppRoutes.wordbookNew),
            ),
          )
        else ...[
          AppTileGroup(
            children: [
              for (final (i, book) in books.indexed)
                WordbookCard(
                  book: book,
                  pastel: wordbookPastel(book, i),
                  samples: samples[book.id] ?? const [],
                  onTap: () => open(AppRoutes.wordbookPath(book.id)),
                ),
            ],
          ),
          newRow,
        ],
      ],
    );
  }
}

/// 누르면 검색 화면으로 가는 검색 칸 모양 (시안 `.search`: 아이콘 없이 안내 글만).
class _SearchLink extends StatelessWidget {
  const _SearchLink({required this.hint, required this.onTap});

  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Pressable(
      onTap: onTap,
      scale: 0.99,
      semanticLabel: hint,
      child: Container(
        height: 48,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: AppTokens.space16),
        decoration: BoxDecoration(
          color: colors.surfaceContainer,
          borderRadius: BorderRadius.circular(AppTokens.radiusButton),
        ),
        child: Text(
          hint,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontSize: AppType.bodyL,
            color: colors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
