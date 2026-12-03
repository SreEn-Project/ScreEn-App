import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../app/theme/app_type.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/falling_game.dart';
import '../../domain/entities/vocabulary.dart';
import '../view_models/falling_view_model.dart';
import '../widgets/study_widgets.dart';
import '../widgets/study_session.dart';

/// 하강형 타이핑 (L-06, AD-12): 방식 고르기 → 떨어지는 블록을 입력으로 파괴 → 결과.
class FallingScreen extends ConsumerWidget {
  const FallingScreen({super.key, required this.selection});

  final WordbookSelection selection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(fallingViewModelProvider(selection)).value;
    if (state == null) {
      return AppPage(title: l10n.fallTitle, children: const []);
    }
    return switch (state.phase) {
      FallingPhase.setup => _Setup(selection: selection, state: state),
      FallingPhase.playing => _Playing(
        selection: selection,
        // 새 판마다 새 상태로 시작하려고 게임 객체를 키로 쓴다.
        key: ObjectKey(state.game),
        game: state.game!,
      ),
      FallingPhase.over => _Result(selection: selection, state: state),
    };
  }
}

class _Setup extends ConsumerWidget {
  const _Setup({required this.selection, required this.state});

  final WordbookSelection selection;
  final FallingState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final model = ref.read(fallingViewModelProvider(selection).notifier);
    final count = state.book?.wordCount ?? 0;

    return AppPage(
      title: l10n.fallTitle,
      bottom: AppButton(
        label: l10n.testStart,
        onPressed: count == 0 ? null : model.start,
      ),
      children: [
        StudySetupHeader(
          icon: Symbols.keyboard_rounded,
          title: selection.isWrongBook
              ? l10n.learnWrongBook
              : (state.book?.name ?? ''),
          subtitle: l10n.fallRules,
        ),
        const SizedBox(height: AppTokens.sectionGap),
        StudyModeCard<FallingMode>(
          values: FallingMode.values,
          selected: state.mode,
          label: (m) => m == FallingMode.meaning
              ? l10n.fallModeMeaning
              : l10n.fallModeSpelling,
          hint: state.mode == FallingMode.meaning
              ? l10n.fallModeMeaningHint
              : l10n.fallModeSpellingHint,
          onChanged: model.setMode,
          notes: [
            if (state.failedToStart)
              StudyNote(l10n.testCannotStart, error: true),
          ],
        ),
        const SizedBox(height: AppTokens.sectionGap),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    l10n.fallSpeed,
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const Spacer(),
                  Text(
                    l10n.fallSpeedValue(state.speedScale.toStringAsFixed(1)),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ],
              ),
              const SizedBox(height: AppTokens.space8),
              AppSlider(
                value: state.speedScale,
                min: 0.5,
                max: 2.0,
                divisions: 15,
                onChanged: model.setSpeed,
              ),
              Row(
                children: [
                  Text(
                    l10n.fallSlow,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const Spacer(),
                  Text(
                    l10n.fallFast,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Playing extends ConsumerStatefulWidget {
  const _Playing({super.key, required this.selection, required this.game});

  final WordbookSelection selection;
  final FallingGame game;

  @override
  ConsumerState<_Playing> createState() => _PlayingState();
}

class _PlayingState extends ConsumerState<_Playing>
    with SingleTickerProviderStateMixin {
  static const _blockHeight = 44.0;
  static const _blockMaxWidth = 150.0;
  static const _hudHeight = 56.0;
  static const _floorHeight = 56.0;

  /// 블록의 위쪽 좌표: 점수 줄 아래에서 시작해 바닥 선에 닿는다.
  static double _top(double y, double height) =>
      _hudHeight + y * (height - _hudHeight - _floorHeight - _blockHeight);

  late final Ticker _ticker;
  final _input = TextEditingController();
  final _burst = GlobalKey<BurstLayerState>();
  Duration _last = Duration.zero;
  bool _finishing = false;
  Size _area = Size.zero;
  int _shake = 0;
  int _lives = 0;
  int _wrong = 0;
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _lives = widget.game.lives;
    _ticker = createTicker(_onTick)..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _input.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onTick(Duration elapsed) {
    // 화면이 잠깐 멈췄다 돌아올 때 블록이 한꺼번에 떨어지지 않게 한 틱을 0.1초로 제한한다.
    final dt = ((elapsed - _last).inMicroseconds / 1e6).clamp(0.0, 0.1);
    _last = elapsed;
    widget.game.update(dt);
    // 바닥에 떨어진 블록은 붉은 조각으로 깨지고 화면이 흔들린다.
    for (final b in widget.game.landedNow) {
      _burstBlock(b, Theme.of(context).colorScheme.error, count: 14);
    }
    if (widget.game.lives != _lives) {
      _lives = widget.game.lives;
      _shake++;
      HapticFeedback.heavyImpact();
    }
    setState(() {});
    if (widget.game.over && !_finishing) {
      _finishing = true;
      _ticker.stop();
      ref.read(fallingViewModelProvider(widget.selection).notifier).finish();
    }
  }

  /// 블록이 있던 자리에서 [color] 조각을 터뜨린다.
  void _burstBlock(FallingBlock b, Color color, {int count = 22}) {
    if (_area.isEmpty) return;
    final width = (_area.width / 2.2).clamp(0.0, _blockMaxWidth);
    final center = Offset(
      b.lane * (_area.width - width) + width / 2,
      _top(b.y.clamp(0.0, 1.0), _area.height) + _blockHeight / 2,
    );
    _burst.currentState?.burst(center, color: color, count: count);
  }

  /// 글자가 바뀔 때마다 맞는지 본다 (맞으면 바로 파괴).
  void _onChanged(String text) => _submit(text, explicit: false);

  /// 전송 버튼 · 엔터로도 낸다. 직접 낸 오답은 입력창과 화면이 흔들린다.
  void _submit(String text, {required bool explicit}) {
    if (text.trim().isEmpty) {
      if (explicit) _focus.requestFocus();
      return;
    }
    if (!widget.game.submit(text)) {
      if (explicit) {
        HapticFeedback.heavyImpact();
        setState(() {
          _wrong++;
          _shake++;
        });
        _focus.requestFocus();
      }
      return;
    }
    _input.clear();
    final hit = widget.game.lastDestroyed;
    if (hit != null) {
      _burstBlock(
        hit,
        Theme.of(context).colorScheme.primary,
        count: 18 + widget.game.combo.clamp(0, 10) * 3,
      );
    }
    HapticFeedback.lightImpact();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final game = widget.game;

    final typed = _input.text.trim().toLowerCase();
    final scoreStyle = theme.textTheme.bodySmall?.copyWith(
      fontSize: AppType.body,
    );

    final hud = Row(
      children: [
        PopEffect(
          trigger: game.score,
          child: Text.rich(
            TextSpan(
              text: '${l10n.gameScoreLabel} ',
              style: scoreStyle,
              children: [
                TextSpan(
                  text: '${game.score}',
                  style: scoreStyle?.copyWith(
                    fontSize: AppType.heading,
                    fontWeight: FontWeight.w800,
                    color: colors.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < game.maxLives; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 1),
                  child: Icon(
                    Symbols.favorite_rounded,
                    fill: i < game.lives ? 1 : 0,
                    size: 22,
                    color: i < game.lives
                        ? colors.error.withValues(alpha: 0.82)
                        : context.tokens.mute,
                  ),
                ),
            ],
          ),
        ),
        Visibility(
          visible: game.combo >= 2,
          maintainSize: true,
          maintainAnimation: true,
          maintainState: true,
          child: PopEffect(
            trigger: game.combo,
            scale: 1.3,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: context.tokens.pastel(AppPastel.butter).solid,
                borderRadius: BorderRadius.circular(AppTokens.radiusChip),
              ),
              child: Text(
                l10n.fallCombo(game.combo),
                style: theme.textTheme.labelSmall?.copyWith(
                  fontSize: AppType.caption,
                  fontWeight: FontWeight.w700,
                  color: context.tokens.pastel(AppPastel.butter).text,
                ),
              ),
            ),
          ),
        ),
      ],
    );

    final floor = Container(
      height: _floorHeight,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            colors.error.withValues(alpha: 0.10),
            colors.error.withValues(alpha: 0.02),
          ],
        ),
      ),
      child: Text(
        l10n.gameFloor,
        style: theme.textTheme.bodySmall?.copyWith(
          fontSize: AppType.caption,
          color: colors.error,
        ),
      ),
    );

    return Scaffold(
      body: SafeArea(
        child: AppHeaderColumn(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            StudyGameHeader(title: l10n.fallTitle),
            Expanded(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      colors.primaryContainer.withValues(alpha: 0.3),
                      colors.primaryContainer.withValues(alpha: 0.55),
                    ],
                  ),
                ),
                child: LayoutBuilder(
                  builder: (context, box) {
                    _area = Size(box.maxWidth, box.maxHeight);
                    final blockWidth = (box.maxWidth / 2.2).clamp(
                      0.0,
                      _blockMaxWidth,
                    );
                    return ShakeEffect(
                      trigger: _shake,
                      amplitude: 8,
                      child: Stack(
                        clipBehavior: Clip.hardEdge,
                        children: [
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 0,
                            child: floor,
                          ),
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: _floorHeight,
                            height: 2,
                            child: CustomPaint(
                              painter: _DashLine(
                                colors.error.withValues(alpha: 0.6),
                              ),
                            ),
                          ),
                          for (final b in game.blocks)
                            Positioned(
                              key: ValueKey(b.id),
                              left:
                                  AppTokens.pagePadding +
                                  b.lane *
                                      (box.maxWidth -
                                          blockWidth -
                                          AppTokens.pagePadding * 2),
                              top: _top(b.y, box.maxHeight),
                              width: blockWidth,
                              height: _blockHeight,
                              child: Center(
                                child: _BlockCard(
                                  text: b.text,
                                  pastel: AppPastels.cycle(b.id),
                                  // 입력 중인 글과 앞부분이 맞는 블록에 초록 테두리.
                                  hit:
                                      typed.isNotEmpty &&
                                      b.answers.any((a) => a.startsWith(typed)),
                                  // 바닥에 가까워질수록 붉게 달아오른다.
                                  danger: ((b.y - 0.6) / 0.35).clamp(0.0, 1.0),
                                ),
                              ),
                            ),
                          Positioned(
                            left: AppTokens.pagePadding,
                            right: AppTokens.pagePadding,
                            top: 14,
                            child: hud,
                          ),
                          Positioned.fill(
                            child: IgnorePointer(
                              child: BurstLayer(key: _burst),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
            AppBottomBar(
              child: Row(
                children: [
                  Expanded(
                    child: ShakeEffect(
                      trigger: _wrong,
                      child: AppTextField(
                        controller: _input,
                        focusNode: _focus,
                        textInputAction: TextInputAction.send,
                        hint: game.mode == FallingMode.meaning
                            ? l10n.fallInputMeaning
                            : l10n.fallInputSpelling,
                        autofocus: true,
                        highlighted: true,
                        textStyle: theme.textTheme.titleMedium?.copyWith(
                          fontSize: AppType.appBar,
                          fontWeight: FontWeight.w700,
                          color: colors.primary,
                        ),
                        onChanged: _onChanged,
                        onSubmitted: (t) => _submit(t, explicit: true),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Pressable(
                    onTap: () => _submit(_input.text, explicit: true),
                    semanticLabel: l10n.fallSend,
                    child: Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: context.tokens.accentFill,
                        borderRadius: BorderRadius.circular(
                          AppTokens.radiusButton,
                        ),
                      ),
                      child: Icon(
                        LucideIcons.arrowRight,
                        size: 22,
                        color: colors.onTertiary,
                      ),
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

/// 떨어지는 블록 하나 (파스텔 칩). 나타날 때 커지며 등장하고, 바닥에 가까우면 붉어진다.
class _BlockCard extends StatelessWidget {
  const _BlockCard({
    required this.text,
    required this.pastel,
    required this.danger,
    required this.hit,
  });

  final String text;
  final AppPastel pastel;
  final double danger;
  final bool hit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final style = context.tokens.pastel(pastel);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutBack,
      builder: (context, t, child) => Opacity(
        opacity: t.clamp(0.0, 1.0),
        child: Transform.scale(scale: 0.6 + 0.4 * t, child: child),
      ),
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        decoration: BoxDecoration(
          gradient: style.surface,
          borderRadius: BorderRadius.circular(AppTokens.radiusButton),
          border: Border.all(
            width: 2,
            color: hit ? colors.primary : Colors.transparent,
          ),
          boxShadow: context.tokens.cardShadow,
        ),
        child: Center(
          widthFactor: 1,
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium?.copyWith(
              fontSize: AppType.titleL,
              fontWeight: FontWeight.w700,
              color: Color.lerp(colors.onSurface, colors.error, danger * 0.8),
            ),
          ),
        ),
      ),
    );
  }
}

/// 바닥 위의 붉은 점선.
class _DashLine extends CustomPainter {
  const _DashLine(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2;
    for (var x = 0.0; x < size.width; x += 10) {
      canvas.drawLine(Offset(x, 1), Offset(x + 6, 1), paint);
    }
  }

  @override
  bool shouldRepaint(_DashLine old) => old.color != color;
}

class _Result extends ConsumerWidget {
  const _Result({required this.selection, required this.state});

  final WordbookSelection selection;
  final FallingState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final model = ref.read(fallingViewModelProvider(selection).notifier);
    final game = state.game!;
    final missed = game.missedWords;
    return StudyResultView(
      score: game.destroyed,
      total: game.destroyed + missed.length,
      caption:
          '${l10n.matchScore(game.score)} · '
          '${l10n.fallDestroyed(game.destroyed)}',
      correct: const [],
      wrong: [
        for (final w in missed)
          StudyResultWord(
            wordId: w.id,
            wordbookId: w.wordbookId,
            word: w.word,
            meaning: w.meaning,
          ),
      ],
      retryLabel: l10n.matchRetry,
      onRetry: model.start,
    );
  }
}
