import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../../app/router.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../view_models/wordbooks_view_model.dart';
import '../widgets/wordbook_card.dart';
import 'wordbook_form_screen.dart';
import '../../../../app/theme/app_type.dart';

/// 단어장 목록 (X-03, AD-04, 새 시안 "단어장").
/// 검색 칸(전체 단어로) → 전체 단어 카드 → 내 단어장 묶음(파스텔 네모 + 외운 비율 링) → 새 단어장.
/// 이름 변경 · 삭제는 단어장 상세의 ⋮ 메뉴에서 한다.
class WordbooksScreen extends ConsumerWidget {
  const WordbooksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final model = ref.read(wordbooksViewModelProvider.notifier);
    final books = ref.watch(wordbooksViewModelProvider).value;
    final totalWords = books?.fold<int>(0, (sum, b) => sum + b.wordCount) ?? 0;

    Future<void> create() async {
      await context.push(AppRoutes.wordbookNew);
      await model.refresh();
    }

    const side = EdgeInsets.symmetric(horizontal: AppTokens.pagePadding);

    final newRow = Pressable(
      onTap: create,
      semanticLabel: l10n.vocabNewBook,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTokens.pagePadding,
          vertical: AppTokens.space16,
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
      // 시안 "단어장": 바 안에 검색 칸 (누르면 전체 단어 검색).
      header: AppHeader.custom(
        content: _SearchLink(
          hint: l10n.vocabSearchHint,
          onTap: () => context.push(AppRoutes.allWords),
        ),
      ),
      withBottomNav: true,
      padding: EdgeInsets.zero,
      children: [
        const SizedBox(height: AppTokens.space8),
        Padding(
          padding: side,
          child: AppCard.elevated(
            onTap: () => context.push(AppRoutes.allWords),
            padding: const EdgeInsets.all(AppTokens.space16),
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
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Icon(
                  Symbols.chevron_right_rounded,
                  color: colors.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppTokens.space24),
        Padding(
          padding: side,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.vocabMyBooks,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontSize: AppType.caption,
                    fontWeight: FontWeight.w700,
                    color: colors.primary,
                  ),
                ),
              ),
              AppIconButton(
                icon: Symbols.add_rounded,
                tooltip: l10n.vocabNewBook,
                size: 32,
                onPressed: create,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppTokens.space8),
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
              onPressed: create,
            ),
          )
        else ...[
          AppTileGroup(
            children: [
              for (final (i, book) in books.indexed)
                WordbookCard(
                  book: book,
                  icon: wordbookIcons[book.icon],
                  pastel: book.color == null
                      ? AppPastels.cycle(i)
                      : AppPastel.values[book.color!.clamp(0, 5)],
                  onTap: () async {
                    await context.push(AppRoutes.wordbookPath(book.id));
                    // 안에서 단어를 지우거나 옮겼을 수 있다.
                    await model.refresh();
                  },
                ),
            ],
          ),
          newRow,
        ],
      ],
    );
  }
}

/// 누르면 전체 단어(검색)로 가는 검색 칸 모양.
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
        padding: const EdgeInsets.symmetric(horizontal: AppTokens.space16),
        decoration: BoxDecoration(
          color: colors.surfaceContainer,
          borderRadius: BorderRadius.circular(AppTokens.radiusButton),
        ),
        child: Row(
          children: [
            Icon(
              Symbols.search_rounded,
              size: 20,
              color: colors.onSurfaceVariant,
            ),
            const SizedBox(width: AppTokens.space8),
            Text(
              hint,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontSize: AppType.bodyL,
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
