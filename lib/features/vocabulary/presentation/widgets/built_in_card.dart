import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../app/theme/app_type.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';

/// 기본 제공 단어장 한 개. 아직 담긴 단어장이 없어 화면 모양만 있다 (UI 전용).
class BuiltInWordbook {
  const BuiltInWordbook({
    required this.title,
    required this.subtitle,
    required this.memorized,
    required this.words,
  });

  final String title;
  final String subtitle;
  final int memorized;
  final int words;
}

/// 앱에 담긴 기본 제공 단어장. 데이터가 준비되면 여기를 채운다.
const builtInWordbooks = <BuiltInWordbook>[];

/// 기본 제공 단어장 카드 (시안 "단어장" `.fc`): 232×150, 아래에 제목 19 · 설명 · 검은 진행 막대 · "외움 n / m".
class BuiltInCard extends StatelessWidget {
  const BuiltInCard({super.key, required this.book});

  final BuiltInWordbook book;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final sub = theme.textTheme.bodySmall?.copyWith(fontSize: AppType.caption);
    return SizedBox(
      width: 232,
      child: AppCard.elevated(
        padding: const EdgeInsets.all(AppTokens.space16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              book.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleLarge?.copyWith(
                fontSize: AppType.featureTitle,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 3),
            Text(book.subtitle, maxLines: 1, style: sub),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: SizedBox(
                height: 4,
                child: ColoredBox(
                  color: colors.surfaceContainerHigh,
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: book.words == 0
                        ? 0
                        : (book.memorized / book.words).clamp(0, 1),
                    child: ColoredBox(color: colors.onSurface),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.vocabBuiltInMemorized(book.memorized, book.words),
              style: sub,
            ),
          ],
        ),
      ),
    );
  }
}
