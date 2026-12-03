import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/vocabulary.dart';
import '../../../../app/theme/app_type.dart';

/// 단어장 한 줄 (AD-04, 새 시안 "내 단어장"): 파스텔 네모 + 이름 · 단어 수 · 정답률 + 오른쪽 외운 비율 링.
/// [AppTileGroup] 안에서 쓴다.
class WordbookCard extends StatelessWidget {
  const WordbookCard({
    super.key,
    required this.book,
    required this.pastel,
    required this.onTap,
    this.icon,
  });

  final IconData? icon;

  final Wordbook book;
  final AppPastel pastel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final memorizedRatio = book.wordCount == 0
        ? 0.0
        : book.memorizedCount / book.wordCount;
    final sub = [
      l10n.vocabWordCount(book.wordCount),
      if (book.accuracy case final accuracy?)
        l10n.vocabAccuracy((accuracy * 100).round()),
    ].join(' · ');

    return Pressable(
      onTap: onTap,
      scale: 0.99,
      semanticLabel: book.name,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTokens.pagePadding,
          vertical: AppTokens.space12,
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                gradient: context.tokens.pastel(pastel).surface,
                borderRadius: BorderRadius.circular(AppTokens.radiusButton),
              ),
              child: icon == null
                  ? null
                  : Icon(
                      icon,
                      size: 24,
                      color: context.tokens.pastel(pastel).text,
                    ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    book.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontSize: AppType.title,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppTokens.space4),
                  Text(sub, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            const SizedBox(width: AppTokens.space12),
            AppProgressRing(
              value: memorizedRatio,
              label: '${(memorizedRatio * 100).round()}',
              size: 36,
              strokeWidth: 4,
            ),
          ],
        ),
      ),
    );
  }
}
