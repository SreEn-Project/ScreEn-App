import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../app/theme/app_type.dart';
import '../../../../core/ui/ui.dart';
import '../../domain/entities/vocabulary.dart';
import 'highlight_text.dart';

/// 전체 단어 · 검색 결과의 단어 한 줄 (시안 `.wr`): 단어 16 + 발음 12 · 뜻 13.
/// 외운 단어는 연초록 면. [tag]가 있으면 오른쪽에 단어장 이름표.
class WordLine extends StatelessWidget {
  const WordLine({
    super.key,
    required this.word,
    required this.onTap,
    this.query = '',
    this.tag,
  });

  final VocabularyWord word;
  final VoidCallback onTap;
  final String query;
  final String? tag;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Pressable(
      onTap: onTap,
      scale: 0.99,
      child: Container(
        color: word.memorized
            ? colors.primaryContainer.withValues(alpha: 0.7)
            : null,
        padding: const EdgeInsets.symmetric(
          horizontal: AppTokens.pagePadding,
          vertical: 13,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HighlightText(
                    text: word.word,
                    query: query,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontSize: AppType.titleL,
                      fontWeight: FontWeight.w700,
                    ),
                    trailing: word.pronunciation?.isNotEmpty ?? false
                        ? TextSpan(
                            text: '  ${word.pronunciation!}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontSize: AppType.caption,
                              fontWeight: FontWeight.w400,
                              color: context.tokens.mute,
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(height: 3),
                  HighlightText(
                    text: word.meaning,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontSize: AppType.body,
                    ),
                  ),
                ],
              ),
            ),
            if (tag != null) ...[
              const SizedBox(width: AppTokens.space12),
              Container(
                constraints: const BoxConstraints(maxWidth: 120),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTokens.space8,
                  vertical: AppTokens.space4,
                ),
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(AppTokens.radiusXs),
                ),
                child: Text(
                  tag!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontSize: AppType.micro,
                    color: colors.onPrimaryContainer,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
