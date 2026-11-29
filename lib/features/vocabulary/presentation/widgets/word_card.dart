import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/vocabulary.dart';

/// 단어장 상세의 단어 한 줄 (AD-05, 새 시안 "단어장 상세"): 단어(굵게) + 발음 · 뜻,
/// 외운 단어는 연한 초록 면. 오른쪽에 외움 체크 · ⋮(수정 · 이동 · 넣기 · 빼기).
/// [AppTileGroup] 안에서 쓴다.
class WordCard extends StatelessWidget {
  const WordCard({
    super.key,
    required this.word,
    required this.onTap,
    required this.onToggleMemorized,
    required this.onMore,
  });

  final VocabularyWord word;
  final VoidCallback onTap;
  final VoidCallback onToggleMemorized;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final accuracy = word.accuracy;

    return Pressable(
      onTap: onTap,
      scale: 0.99,
      child: Container(
        color: word.memorized
            ? colors.primaryContainer.withValues(alpha: 0.6)
            : null,
        padding: const EdgeInsets.fromLTRB(
          AppTokens.pagePadding,
          AppTokens.space12,
          AppTokens.space8,
          AppTokens.space12,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Flexible(
                        child: Text(
                          word.word,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (word.pronunciation?.isNotEmpty ?? false) ...[
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            word.pronunciation!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontSize: 12,
                              color: context.tokens.mute,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    [
                      word.meaning,
                      if (accuracy != null)
                        l10n.vocabAccuracy((accuracy * 100).round()),
                    ].join(' · '),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            AppIconButton(
              icon: word.memorized
                  ? Symbols.check_circle_rounded
                  : Symbols.radio_button_unchecked_rounded,
              tooltip: l10n.vocabMemorizedLabel,
              plain: true,
              size: 40,
              onPressed: onToggleMemorized,
            ),
            AppIconButton(
              icon: Symbols.more_vert_rounded,
              tooltip: l10n.vocabMove,
              plain: true,
              size: 40,
              onPressed: onMore,
            ),
          ],
        ),
      ),
    );
  }
}
