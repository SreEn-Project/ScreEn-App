import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../app/theme/app_type.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/vocabulary.dart';
import '../../domain/entities/word_assembly.dart';
import '../../domain/usecases/vocabulary_usecases.dart';
import '../view_models/assembly_view_model.dart';
import '../widgets/study_widgets.dart';
import '../widgets/study_session.dart';

/// 단어 조립 (L-07, AD-13): 뜻을 보고 조각 · 글자 카드를 끌어 넣어(또는 눌러서) 단어를 완성한다.
class AssemblyScreen extends ConsumerWidget {
  const AssemblyScreen({super.key, required this.selection});

  final WordbookSelection selection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(assemblyViewModelProvider(selection)).value;
    if (state == null) {
      return AppPage(title: l10n.assembleTitle, children: const []);
    }
    return switch (state.phase) {
      AssemblyPhase.setup => _Setup(selection: selection, state: state),
      AssemblyPhase.running => _Running(selection: selection, state: state),
      AssemblyPhase.finished => _Result(selection: selection, state: state),
    };
  }
}

class _Setup extends ConsumerWidget {
  const _Setup({required this.selection, required this.state});

  final WordbookSelection selection;
  final AssemblyState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final model = ref.read(assemblyViewModelProvider(selection).notifier);
    final count = state.book?.wordCount ?? 0;
    final questionCount = count < CreateAssemblyGame.maxQuestions
        ? count
        : CreateAssemblyGame.maxQuestions;

    return AppPage(
      title: l10n.assembleTitle,
      bottom: AppButton(
        label: l10n.testStart,
        onPressed: count == 0 ? null : model.start,
      ),
      children: [
        StudySetupHeader(
          icon: Symbols.extension_rounded,
          title: selection.isWrongBook
              ? l10n.learnWrongBook
              : (state.book?.name ?? ''),
          subtitle: l10n.testQuestionCount(questionCount),
        ),
        const SizedBox(height: AppTokens.sectionGap),
        StudyModeCard<AssemblyMode>(
          values: AssemblyMode.values,
          selected: state.mode,
          label: (m) => m == AssemblyMode.pieces
              ? l10n.assembleModePieces
              : l10n.assembleModeLetters,
          hint: state.mode == AssemblyMode.pieces
              ? l10n.assembleModePiecesHint
              : l10n.assembleModeLettersHint,
          onChanged: model.setMode,
          notes: [
            if (state.failedToStart)
              StudyNote(l10n.testCannotStart, error: true),
          ],
        ),
      ],
    );
  }
}

/// 끌어 놓을 카드 하나. [fromSlot]이면 이미 완성 칸에 있던 카드.
class _DragTile {
  const _DragTile(this.id, {required this.fromSlot});

  final int id;
  final bool fromSlot;
}

/// 카드 한 장 (모양만). [slot]이면 완성 칸에 놓인 초록 칸, 아니면 아래 조각 칸.
class _TileCard extends StatelessWidget {
  const _TileCard({
    required this.text,
    required this.slot,
    this.color,
    this.width,
    this.lifted = false,
    this.used = false,
  });

  final String text;
  final bool slot;
  final Color? color;
  final double? width;

  /// 끄는 중 손가락 위에 뜬 모양.
  final bool lifted;

  /// 이미 완성 칸에 올라간 조각 (흐리게).
  final bool used;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final face = slot || lifted
        ? color ?? colors.primaryContainer
        : used
        ? colors.surfaceContainerHigh
        : colors.surface;
    return Opacity(
      opacity: used ? 0.35 : 1,
      child: Container(
        width: width,
        height: slot ? 62 : 58,
        constraints: const BoxConstraints(minWidth: 48),
        padding: const EdgeInsets.symmetric(horizontal: AppTokens.space8),
        decoration: BoxDecoration(
          color: face,
          borderRadius: BorderRadius.circular(AppTokens.radiusButton),
          border: slot
              ? Border.all(color: colors.tertiary, width: 2)
              : context.tokens.usesBorders
              ? Border.all(color: colors.outline)
              : null,
          boxShadow: slot || used ? null : context.tokens.cardShadow,
        ),
        child: Center(
          widthFactor: width == null ? 1 : null,
          child: Text(
            text,
            style: theme.textTheme.titleLarge?.copyWith(
              fontSize: slot ? AppType.heading : AppType.featureTitle,
              fontWeight: FontWeight.w700,
              color: slot ? colors.onPrimaryContainer : colors.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

/// 끌 수 있고 누를 수도 있는 카드.
class _DraggableTile extends StatelessWidget {
  const _DraggableTile({
    super.key,
    required this.data,
    required this.text,
    required this.slot,
    required this.onTap,
    this.color,
    this.width,
    this.enabled = true,
  });

  final _DragTile data;
  final String text;
  final bool slot;
  final VoidCallback? onTap;
  final Color? color;
  final double? width;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final card = _TileCard(text: text, slot: slot, color: color, width: width);
    if (!enabled) return card;
    return Draggable<_DragTile>(
      data: data,
      maxSimultaneousDrags: 1,
      onDragStarted: HapticFeedback.selectionClick,
      // 손가락에 가리지 않게 카드를 손가락 위쪽에 띄운다.
      dragAnchorStrategy: (draggable, ctx, position) => const Offset(28, 64),
      feedback: Material(
        type: MaterialType.transparency,
        child: Transform.scale(
          scale: 1.12,
          child: _TileCard(text: text, slot: slot, width: 62, lifted: true),
        ),
      ),
      childWhenDragging: Opacity(opacity: 0.25, child: card),
      child: Pressable(onTap: onTap, scale: 0.94, child: card),
    );
  }
}

class _Running extends ConsumerStatefulWidget {
  const _Running({required this.selection, required this.state});

  final WordbookSelection selection;
  final AssemblyState state;

  @override
  ConsumerState<_Running> createState() => _RunningState();
}

class _RunningState extends ConsumerState<_Running> {
  final _burst = GlobalKey<BurstLayerState>();
  final _slotKey = GlobalKey();
  int _shake = 0;

  /// 글자 정렬형에서 눌러 고른 카드 (다음에 누른 자리로 옮긴다).
  int? _selected;

  @override
  void didUpdateWidget(_Running old) {
    super.didUpdateWidget(old);
    final s = widget.state;
    if (!old.state.revealed && s.revealed) {
      // 확인한 순간: 맞으면 조각이 터지고, 틀리면 흔들린다.
      if (s.lastResult?.correct ?? false) {
        HapticFeedback.mediumImpact();
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          _burst.currentState?.burstAt(
            _slotKey,
            color: Theme.of(context).colorScheme.primary,
            count: 30,
            spread: 1.3,
          );
        });
      } else {
        HapticFeedback.heavyImpact();
        _shake++;
      }
    }
  }

  AssemblyViewModel get _model =>
      ref.read(assemblyViewModelProvider(widget.selection).notifier);

  /// 카드를 [at] 자리에 끼운다 (없으면 끝).
  void _drop(_DragTile drag, {int? at}) {
    HapticFeedback.lightImpact();
    _selected = null;
    _model.place(drag.id, at: at);
  }

  /// 글자 정렬형: 한 장을 누르고 다른 장을 누르면 그 자리로 옮긴다.
  void _tapLetter(int id, int index) {
    HapticFeedback.selectionClick();
    final from = _selected;
    setState(() => _selected = from == id ? null : (from == null ? id : null));
    if (from != null && from != id) _model.place(from, at: index);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final state = widget.state;
    final model = _model;
    final question = state.current;
    if (question == null) {
      return AppPage(title: l10n.assembleTitle, children: const []);
    }
    final revealed = state.revealed;
    final correct = state.lastResult?.correct ?? false;
    final isLast = state.index + 1 >= state.questions.length;
    final letters = question.mode == AssemblyMode.letters;
    final slotColor = !revealed
        ? null
        : correct
        ? studyFill(colors, correct: true)
        : studyFill(colors, correct: false);

    final slotWidth = letters ? 48.0 : 62.0;

    Widget placedChip(int i) {
      final id = state.placed[i];
      return DragTarget<_DragTile>(
        key: ValueKey('placed-$id'),
        onWillAcceptWithDetails: (d) => !revealed && d.data.id != id,
        onAcceptWithDetails: (d) => _drop(d.data, at: i),
        builder: (context, candidates, _) => AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOut,
          // 끌어 온 카드가 이 앞에 들어갈 자리를 벌려 보여 준다.
          padding: EdgeInsets.only(left: candidates.isEmpty ? 0 : 24),
          child: _DraggableTile(
            data: _DragTile(id, fromSlot: true),
            text: question.tile(id).text,
            slot: true,
            color:
                slotColor ??
                (_selected == id ? colors.surfaceContainerHigh : null),
            width: question.tile(id).text.length > 3 ? null : slotWidth,
            enabled: !revealed,
            onTap: revealed
                ? null
                : letters
                ? () => _tapLetter(id, i)
                : () => model.remove(id),
          ),
        ),
      );
    }

    final empty = question.slotCount - state.placed.length;
    // 완성 칸: 놓은 카드 + 남은 자리(점선).
    final slots = ShakeEffect(
      trigger: _shake,
      child: DragTarget<_DragTile>(
        onWillAcceptWithDetails: (_) => !revealed,
        // 칸 빈 곳에 놓으면 맨 뒤로 보낸다.
        onAcceptWithDetails: (d) =>
            _drop(d.data, at: letters ? state.placed.length : null),
        builder: (context, candidates, _) => Container(
          key: const ValueKey('assembly-slots'),
          width: double.infinity,
          color: candidates.isEmpty
              ? Colors.transparent
              : colors.primaryContainer.withValues(alpha: 0.4),
          padding: const EdgeInsets.fromLTRB(
            AppTokens.pagePadding,
            26,
            AppTokens.pagePadding,
            22,
          ),
          child: Wrap(
            key: _slotKey,
            alignment: WrapAlignment.center,
            spacing: 10,
            runSpacing: 10,
            children: [
              for (var i = 0; i < state.placed.length; i++) placedChip(i),
              for (var i = 0; i < empty; i++)
                CustomPaint(
                  painter: _DashedSlot(quietLineColor(colors)),
                  child: SizedBox(width: slotWidth, height: 62),
                ),
            ],
          ),
        ),
      ),
    );

    // 조각 칸 3열: 눌러서 채우거나 끌어서 넣는다. 완성 칸의 카드를 여기로 끌어오면 빠진다.
    final pool = DragTarget<_DragTile>(
      onWillAcceptWithDetails: (d) => !revealed && d.data.fromSlot,
      onAcceptWithDetails: (d) {
        HapticFeedback.selectionClick();
        model.remove(d.data.id);
      },
      builder: (context, candidates, _) => Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTokens.pagePadding,
          vertical: 18,
        ),
        child: LayoutBuilder(
          builder: (context, box) {
            final width = (box.maxWidth - AppTokens.space12 * 2) / 3;
            return Wrap(
              spacing: AppTokens.space12,
              runSpacing: AppTokens.space12,
              children: [
                for (final tile in question.tiles)
                  if (state.placed.contains(tile.id))
                    ExcludeSemantics(
                      child: _TileCard(
                        text: tile.text,
                        slot: false,
                        used: true,
                        width: width,
                      ),
                    )
                  else
                    _DraggableTile(
                      key: ValueKey('tile-${tile.id}'),
                      data: _DragTile(tile.id, fromSlot: false),
                      text: tile.text,
                      slot: false,
                      width: width,
                      enabled: !revealed,
                      onTap: revealed
                          ? null
                          : () {
                              HapticFeedback.selectionClick();
                              model.place(tile.id);
                            },
                    ),
              ],
            );
          },
        ),
      ),
    );

    final main = AppButton(
      label: !revealed
          ? l10n.testSubmit
          : isLast
          ? l10n.testSeeResult
          : l10n.testNext,
      onPressed: revealed
          ? model.next
          : state.placed.isEmpty
          ? null
          : model.check,
    );

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            AppHeaderColumn(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                StudyGameHeader(
                  title: l10n.assembleTitle,
                  trailing: StudyStat(
                    value: '${state.index + 1}',
                    after: ' / ${state.questions.length}',
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      StudyQuestionBand(
                        label: l10n.assemblePrompt,
                        text: question.meaning,
                        verticalPadding: 36,
                      ),
                      slots,
                      if (revealed)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 18),
                          child: Text(
                            correct
                                ? l10n.testCorrect
                                : l10n.testWrong(question.word),
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontSize: AppType.body,
                              fontWeight: FontWeight.w700,
                              color: correct ? colors.primary : colors.error,
                            ),
                          ),
                        ),
                      AppSectionBand(
                        letters ? l10n.assembleSortTitle : l10n.assemblePick,
                        trailing: letters
                            ? null
                            : Text(
                                l10n.assembleTrap,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontSize: AppType.body,
                                  color: colors.primary,
                                ),
                              ),
                      ),
                      if (letters)
                        Padding(
                          padding: const EdgeInsets.all(AppTokens.pagePadding),
                          child: Text(
                            l10n.assembleSortHint,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall,
                          ),
                        )
                      else
                        pool,
                    ],
                  ),
                ),
                StudyBottom(
                  child: letters
                      ? main
                      : Row(
                          children: [
                            AppButton.secondary(
                              label: l10n.assembleUndo,
                              expand: false,
                              leading: Icon(
                                LucideIcons.undo2,
                                size: 18,
                                color: colors.primary,
                              ),
                              onPressed: revealed || state.placed.isEmpty
                                  ? null
                                  : model.undo,
                            ),
                            const SizedBox(width: 10),
                            Expanded(child: main),
                          ],
                        ),
                ),
              ],
            ),
            Positioned.fill(
              child: IgnorePointer(child: BurstLayer(key: _burst)),
            ),
          ],
        ),
      ),
    );
  }
}

/// 빈 완성 칸의 점선 테두리.
class _DashedSlot extends CustomPainter {
  const _DashedSlot(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(1),
          const Radius.circular(AppTokens.radiusButton),
        ),
      );
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (final metric in path.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 10) {
        canvas.drawPath(metric.extractPath(d, d + 6), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedSlot old) => old.color != color;
}

class _Result extends ConsumerWidget {
  const _Result({required this.selection, required this.state});

  final WordbookSelection selection;
  final AssemblyState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final model = ref.read(assemblyViewModelProvider(selection).notifier);
    StudyResultWord item(AssemblyResult r) => StudyResultWord(
      wordId: r.question.wordId,
      wordbookId: r.question.wordbookId,
      word: r.question.word,
      meaning: r.question.meaning,
      note: r.correct || r.given.isEmpty ? null : l10n.testYourAnswer(r.given),
    );
    final wrong = state.wrongResults;
    return StudyResultView(
      score: state.correctCount,
      total: state.questions.length,
      correct: [
        for (final r in state.results)
          if (r.correct) item(r),
      ],
      wrong: [for (final r in wrong) item(r)],
      retryLabel: l10n.testRetry,
      onRetry: model.retry,
    );
  }
}
