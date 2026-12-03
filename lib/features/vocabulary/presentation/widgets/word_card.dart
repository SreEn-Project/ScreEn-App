import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/vocabulary.dart';
import '../view_models/word_view_mode.dart';
import '../../../../app/theme/app_type.dart';

/// 단어장 상세의 단어 한 줄 (AD-05, 새 시안 "단어장 상세"): 단어(굵게) + 발음 · 뜻,
/// 외운 단어는 연한 초록 면 + 체크 표시. 오른쪽 ⋮ 에서 상세 · 외움 · 수정 · 이동 · 넣기 · 빼기.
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
    final accuracy = word.accuracy;
    final masked = widget.mode != WordViewMode.both && !_revealed;
    final hideWord = masked && widget.mode == WordViewMode.meaningOnly;
    final hideMeaning = masked && widget.mode == WordViewMode.wordOnly;
    final mute = context.tokens.mute;

    Widget hidden() => Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(AppTokens.radiusS),
      ),
      child: Text('· · ·', style: theme.textTheme.bodySmall),
    );

    return Pressable(
      onTap: widget.mode == WordViewMode.both
          ? widget.onTap
          : () => setState(() => _revealed = !_revealed),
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
                  if (hideWord)
                    hidden()
                  else
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        if (word.memorized) ...[
                          Icon(
                            Symbols.check_circle_rounded,
                            size: 16,
                            color: colors.primary,
                          ),
                          const SizedBox(width: 6),
                        ],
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
                                fontSize: AppType.caption,
                                color: mute,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  const SizedBox(height: 3),
                  if (hideMeaning)
                    hidden()
                  else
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
            Builder(
              builder: (anchor) => AppIconButton(
                icon: Symbols.more_vert_rounded,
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
