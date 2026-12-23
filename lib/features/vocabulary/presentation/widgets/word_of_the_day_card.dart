import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../../app/router.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../app/theme/app_type.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/vocabulary.dart';
import '../view_models/word_of_the_day_view_model.dart';

/// 홈의 오늘의 단어 카드 (S-03, AD-14, 새 시안 "홈"): 제목 + 아이콘 버튼 둘(다른 단어 · 발음 듣기),
/// 옆으로 넘겨 보는 단어(큰 단어 · 발음 · 뜻 · 품사 · 예문), 아래 쪽 점. 저장한 단어가 없으면 그리지 않는다.
class WordOfTheDayCard extends ConsumerStatefulWidget {
  const WordOfTheDayCard({super.key});

  @override
  ConsumerState<WordOfTheDayCard> createState() => _WordOfTheDayCardState();
}

class _WordOfTheDayCardState extends ConsumerState<WordOfTheDayCard> {
  final _controller = PageController();

  static const double _pageHeight = 92;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(wordOfTheDayViewModelProvider).value;
    if (state == null || state.words.isEmpty) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final model = ref.read(wordOfTheDayViewModelProvider.notifier);
    // 글자 크기를 키운 기기에서도 잘리지 않게 높이도 같이 키운다.
    final scale = MediaQuery.textScalerOf(context).scale(1);

    Widget action(IconData icon, String tooltip, VoidCallback onTap) => Padding(
      padding: const EdgeInsets.only(left: AppTokens.space4),
      child: AppIconButton(
        icon: icon,
        tooltip: tooltip,
        size: 30,
        iconSize: 18,
        soft: true,
        onPressed: onTap,
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(top: 2, bottom: AppTokens.space4),
      child: AppCard.elevated(
        radius: AppTokens.radiusL,
        padding: const EdgeInsets.fromLTRB(0, 16, 0, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.wotdTitle,
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontSize: AppType.body,
                        fontWeight: FontWeight.w600,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                  action(Symbols.refresh_rounded, l10n.wotdAnother, () async {
                    await model.another();
                    if (_controller.hasClients) _controller.jumpToPage(0);
                  }),
                  action(
                    Symbols.volume_up_rounded,
                    l10n.wotdSpeak,
                    model.speak,
                  ),
                ],
              ),
            ),
            SizedBox(
              height: _pageHeight * scale,
              child: PageView.builder(
                controller: _controller,
                itemCount: state.words.length,
                onPageChanged: model.setPage,
                itemBuilder: (context, i) => _WordPage(word: state.words[i]),
              ),
            ),
            if (state.words.length > 1)
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 0),
                child: Row(
                  children: [
                    for (var i = 0; i < state.words.length; i++)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        margin: const EdgeInsets.only(right: 6),
                        width: i == state.page ? 16 : 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: i == state.page
                              ? colors.primary
                              : colors.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(3),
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
}

class _WordPage extends StatelessWidget {
  const _WordPage({required this.word});

  final VocabularyWord word;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mute = context.tokens.mute;
    final sentence = word.sentence ?? word.meanings.firstOrNull?.sentence ?? '';
    final meaning = [
      word.meaning,
      if (word.partOfSpeech?.isNotEmpty ?? false) word.partOfSpeech!,
    ].join(' · ');

    return Pressable(
      onTap: () => context.push(AppRoutes.wordPath(word.id)),
      scale: 0.99,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: word.word,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontSize: AppType.display,
                      height: 1.15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (word.pronunciation?.isNotEmpty ?? false)
                    TextSpan(
                      text: '  ${word.pronunciation!}',
                      style: theme.textTheme.bodySmall?.copyWith(color: mute),
                    ),
                ],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 3),
            Text(
              meaning,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium?.copyWith(
                fontSize: AppType.title,
              ),
            ),
            if (sentence.isNotEmpty) ...[
              const SizedBox(height: 3),
              Text(
                sentence,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(color: mute),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
