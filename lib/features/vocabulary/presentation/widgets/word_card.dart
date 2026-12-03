import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/vocabulary.dart';
import '../view_models/word_view_mode.dart';
import '../../../../app/theme/app_type.dart';

/// 단어장 상세의 단어 한 줄 (AD-05, 새 시안 "단어장 상세"): 단어(굵게) + 발음 · 뜻,
/// 외운 단어는 연한 초록 면. 오른쪽 ⋮ 에서 상세 · 외움 · 수정 · 이동 · 넣기 · 빼기.
/// [mode]가 단어만 / 뜻만이면 가린 쪽을 눌러서 확인한다. [AppTileGroup] 안에서 쓴다.
class WordCard extends StatefulWidget {
  const WordCard({
    super.key,
    required this.word,
    required this.onTap,
    required this.onMore,
    this.mode = WordViewMode.both,
  });

  final VocabularyWord word;
  final VoidCallback onTap;
  final void Function(BuildContext anchor) onMore;
  final WordViewMode mode;

  @override
  State<WordCard> createState() => _WordCardState();
}

class _WordCardState extends State<WordCard> {
  bool _revealed = false;

  @override
  void didUpdateWidget(WordCard old) {
    super.didUpdateWidget(old);
    if (old.mode != widget.mode) _revealed = false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final word = widget.word;
    final both = widget.mode == WordViewMode.both;
    // 한쪽만 보기에서는 누르면 반대쪽으로 뒤집힌다.
    final flipped = !both && _revealed;
    final showWord =
        both || (widget.mode == WordViewMode.wordOnly) != _revealed;
    final showMeaning =
        both || (widget.mode == WordViewMode.meaningOnly) != _revealed;
    final mute = context.tokens.mute;
    final head = theme.textTheme.titleMedium?.copyWith(
      fontSize: AppType.titleL,
      fontWeight: FontWeight.w700,
      color: flipped ? colors.tertiary : null,
    );

    return Pressable(
      onTap: both ? widget.onTap : () => setState(() => _revealed = !_revealed),
      scale: 0.99,
      child: Container(
        color: flipped
            ? colors.surfaceContainerHigh
            : word.memorized
            ? colors.primaryContainer.withValues(alpha: 0.7)
            : null,
        padding: EdgeInsets.fromLTRB(
          AppTokens.pagePadding,
          both ? 13 : 6,
          AppTokens.space8,
          both ? 13 : 6,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (showWord)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Flexible(
                          child: Text(
                            word.word,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: head,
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
                                fontSize: AppType.caption,
                                color: mute,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  if (both) const SizedBox(height: 3),
                  if (showMeaning)
                    Text(
                      word.meaning,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: both
                          ? theme.textTheme.bodySmall?.copyWith(
                              fontSize: AppType.body,
                              color: colors.onSurfaceVariant,
                            )
                          : head,
                    ),
                ],
              ),
            ),
            Builder(
              builder: (anchor) => AppIconButton(
                icon: LucideIcons.ellipsisVertical,
                iconSize: 18,
                color: mute,
                tooltip: l10n.vocabMenu,
                plain: true,
                size: 40,
                onPressed: () => widget.onMore(anchor),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
