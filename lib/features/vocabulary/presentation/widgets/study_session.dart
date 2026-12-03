import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../app/theme/app_type.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../view_models/study_result_view_model.dart';

/// 학습 화면(시안 "카드" · "테스트" · "학습 결과")이 같이 쓰는 조각.

/// 왼쪽 위 × (학습을 닫는다).
class StudyCloseButton extends StatelessWidget {
  const StudyCloseButton({super.key});

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: () => Navigator.of(context).maybePop(),
    semanticLabel: MaterialLocalizations.of(context).closeButtonTooltip,
    child: SizedBox.square(
      dimension: 28,
      child: Icon(
        LucideIcons.x,
        size: 22,
        color: Theme.of(context).colorScheme.onSurface,
      ),
    ),
  );
}

/// 상단 바: × + 진행 막대 + "3 / 10" + "정답 2".
class StudySessionHeader extends StatelessWidget {
  const StudySessionHeader({
    super.key,
    required this.progress,
    required this.position,
    required this.countLabel,
    required this.count,
  });

  /// 0~1.
  final double progress;

  /// "3 / 10".
  final String position;

  /// "정답" · "외움".
  final String countLabel;
  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final sub = theme.textTheme.bodySmall?.copyWith(fontSize: AppType.body);
    return AppHeader.custom(
      content: Row(
        children: [
          const StudyCloseButton(),
          const SizedBox(width: AppTokens.space12),
          Expanded(child: AppProgressBar(value: progress, height: 8)),
          const SizedBox(width: AppTokens.space12),
          Text(position, style: sub),
          const SizedBox(width: AppTokens.space12),
          Text.rich(
            TextSpan(
              text: '$countLabel ',
              style: sub,
              children: [
                TextSpan(
                  text: '$count',
                  style: sub?.copyWith(
                    fontSize: AppType.title,
                    fontWeight: FontWeight.w700,
                    color: colors.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 게임 상단 바: × + 제목 + 지난 시간 알약 + [trailing].
class StudyGameHeader extends StatelessWidget {
  const StudyGameHeader({super.key, required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => AppHeader(
    title: title,
    leading: const Padding(
      padding: EdgeInsets.only(left: AppTokens.space12),
      child: StudyCloseButton(),
    ),
    trailing: Padding(
      padding: const EdgeInsets.only(right: AppTokens.space12),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const _StudyTimer(),
          if (trailing != null) ...[
            const SizedBox(width: AppTokens.space12),
            trailing!,
          ],
        ],
      ),
    ),
  );
}

/// 화면에 들어온 뒤 지난 시간 "0:48".
class _StudyTimer extends StatefulWidget {
  const _StudyTimer();

  @override
  State<_StudyTimer> createState() => _StudyTimerState();
}

class _StudyTimerState extends State<_StudyTimer> {
  late final Timer _timer;
  int _seconds = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => setState(() => _seconds++),
    );
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Container(
      height: 30,
      padding: const EdgeInsets.symmetric(horizontal: 11),
      decoration: ShapeDecoration(
        shape: const StadiumBorder(),
        color: colors.primaryContainer,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(LucideIcons.clock, size: 14, color: colors.primary),
          const SizedBox(width: 5),
          Text(
            '${_seconds ~/ 60}:${(_seconds % 60).toString().padLeft(2, '0')}',
            style: theme.textTheme.labelLarge?.copyWith(
              fontSize: AppType.bodyL,
              fontWeight: FontWeight.w700,
              color: colors.primary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

/// "남은 4" · "3 / 10": 회색 글 + 굵은 초록 숫자.
class StudyStat extends StatelessWidget {
  const StudyStat({
    super.key,
    this.before = '',
    required this.value,
    this.after = '',
  });

  final String before;
  final String value;
  final String after;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.bodySmall?.copyWith(fontSize: AppType.body);
    return Text.rich(
      TextSpan(
        text: before,
        style: style,
        children: [
          TextSpan(
            text: value,
            style: style?.copyWith(
              fontSize: AppType.title,
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.primary,
            ),
          ),
          TextSpan(text: after),
        ],
      ),
    );
  }
}

/// 문제 띠 (시안 `.qb`): 화면 끝까지 민트 면 + 초록 안내 12 + 문제 38.
class StudyQuestionBand extends StatelessWidget {
  const StudyQuestionBand({
    super.key,
    required this.label,
    required this.text,
    this.verticalPadding = 42,
  });

  final String label;
  final String text;
  final double verticalPadding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mint = context.tokens.pastel(AppPastel.mint);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: AppTokens.pagePadding,
        vertical: verticalPadding,
      ),
      decoration: BoxDecoration(gradient: mint.surface),
      child: Column(
        children: [
          Text(
            label,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: AppType.caption,
              fontWeight: FontWeight.w700,
              color: mint.text,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            text,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineLarge?.copyWith(
              fontSize: AppType.score,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// 화면 아래 버튼 자리 (시안: 좌우 20, 아래 24).
class StudyBottom extends StatelessWidget {
  const StudyBottom({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppTokens.pagePadding,
      AppTokens.space12,
      AppTokens.pagePadding,
      AppTokens.space24,
    ),
    child: child,
  );
}

/// 결과에 나오는 단어 하나.
class StudyResultWord {
  const StudyResultWord({
    required this.wordId,
    required this.wordbookId,
    required this.word,
    required this.meaning,
    this.note,
  });

  final int wordId;
  final int wordbookId;
  final String word;
  final String meaning;

  /// 틀린 단어 오른쪽의 "내 답: …".
  final String? note;
}

/// 학습 결과 (AD-15, 시안 "학습 결과"): 점수 링 + 맞힌 단어(외움 표시) + 틀린 단어 + 버튼.
class StudyResultView extends ConsumerStatefulWidget {
  const StudyResultView({
    super.key,
    required this.score,
    required this.total,
    required this.correct,
    required this.wrong,
    required this.retryLabel,
    required this.onRetry,
    this.caption,
  });

  final int score;
  final int total;
  final List<StudyResultWord> correct;
  final List<StudyResultWord> wrong;

  /// 왼쪽 선 버튼 ("틀린 단어 다시 풀기" 등).
  final String retryLabel;
  final VoidCallback onRetry;

  /// 제목 아래 줄. 없으면 "틀린 단어 N개 · 연속 D일째".
  final String? caption;

  @override
  ConsumerState<StudyResultView> createState() => _StudyResultViewState();
}

class _StudyResultViewState extends ConsumerState<StudyResultView> {
  final _layer = GlobalKey<BurstLayerState>();
  final _ring = GlobalKey();

  @override
  void initState() {
    super.initState();
    if (widget.total > 0 && widget.score * 2 >= widget.total) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _layer.currentState?.burstAt(
          _ring,
          color: Theme.of(context).colorScheme.primary,
          count: 34,
          spread: 1.4,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final marks = ref.watch(studyResultViewModelProvider).value;
    final model = ref.read(studyResultViewModelProvider.notifier);
    final butter = context.tokens.pastel(AppPastel.butter).surface;
    final mint = context.tokens.pastel(AppPastel.mint).surface;
    final ratio = widget.total == 0 ? 0.0 : widget.score / widget.total;
    final headline = widget.wrong.isEmpty
        ? l10n.resultPerfect
        : ratio >= 0.5
        ? l10n.resultGood
        : l10n.resultKeepGoing;
    final streak = marks?.streak ?? 0;
    final caption =
        widget.caption ??
        [
          widget.wrong.isEmpty
              ? l10n.testPerfect
              : l10n.testWrongCount(widget.wrong.length),
          if (streak > 0) l10n.resultStreak(streak),
        ].join(' · ');

    Widget row(StudyResultWord w, {required Widget trailing}) => Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTokens.pagePadding,
        vertical: 9,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  w.word,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontSize: AppType.titleL,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  w.meaning,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontSize: AppType.caption,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppTokens.space12),
          trailing,
        ],
      ),
    );

    Widget mark(StudyResultWord w) {
      final on = marks?.memorized.contains(w.wordId) ?? false;
      final colors = theme.colorScheme;
      return Pressable(
        onTap: () => model.setMemorized(w.wordId, w.wordbookId, !on),
        selected: on,
        semanticLabel: '${w.word} ${l10n.resultMemorized}',
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.resultMemorized,
              style: theme.textTheme.labelSmall?.copyWith(
                fontSize: AppType.micro,
                fontWeight: FontWeight.w700,
                color: on ? colors.primary : context.tokens.mute,
              ),
            ),
            const SizedBox(width: AppTokens.space8),
            on
                ? const AppCheckDot(size: 24)
                : Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: quietLineColor(colors),
                        width: 2,
                      ),
                    ),
                  ),
          ],
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            AppHeaderColumn(
              children: [
                AppHeader(
                  title: l10n.resultTitle,
                  leading: const Padding(
                    padding: EdgeInsets.only(left: AppTokens.space12),
                    child: StudyCloseButton(),
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.only(bottom: AppTokens.space16),
                    children: [
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              butter.colors.first,
                              butter.colors.last,
                              mint.colors.first,
                            ],
                            stops: const [0, 0.55, 1],
                          ),
                        ),
                        child: Column(
                          children: [
                            AppProgressRing(
                              key: _ring,
                              value: ratio,
                              label: '${widget.score}/${widget.total}',
                              size: 84,
                              strokeWidth: 10,
                              labelSize: AppType.heading,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              headline,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontSize: AppType.tile,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              caption,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontSize: AppType.caption,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (widget.correct.isNotEmpty)
                        AppRowSection(
                          title: l10n.resultCorrect(widget.correct.length),
                          trailing: Pressable(
                            onTap: () => model.memorizeAll([
                              for (final w in widget.correct)
                                (w.wordId, w.wordbookId),
                            ]),
                            child: Text(
                              l10n.resultMemorizeAll,
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontSize: AppType.body,
                                fontWeight: FontWeight.w700,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ),
                          children: [
                            for (final w in widget.correct)
                              row(w, trailing: mark(w)),
                          ],
                        ),
                      if (widget.wrong.isNotEmpty)
                        AppRowSection(
                          title: l10n.resultWrong(widget.wrong.length),
                          children: [
                            for (final w in widget.wrong)
                              row(
                                w,
                                trailing: w.note == null
                                    ? const SizedBox.shrink()
                                    : ConstrainedBox(
                                        constraints: const BoxConstraints(
                                          maxWidth: 140,
                                        ),
                                        child: Text(
                                          w.note!,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          textAlign: TextAlign.end,
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                                fontSize: AppType.caption,
                                                color: theme.colorScheme.error,
                                              ),
                                        ),
                                      ),
                              ),
                          ],
                        ),
                    ],
                  ),
                ),
                StudyBottom(
                  child: Row(
                    children: [
                      Expanded(
                        child: AppButton.secondary(
                          label: widget.retryLabel,
                          height: 52,
                          onPressed: widget.onRetry,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: AppButton(
                          label: l10n.testDone,
                          height: 52,
                          onPressed: () => context.pop(),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Positioned.fill(
              child: IgnorePointer(child: BurstLayer(key: _layer)),
            ),
          ],
        ),
      ),
    );
  }
}
