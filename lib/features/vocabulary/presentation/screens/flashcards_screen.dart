import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/vocabulary.dart';
import '../view_models/flashcards_view_model.dart';
import '../widgets/study_session.dart';
import '../../../../app/theme/app_type.dart';

/// 카드 학습 (L-02, AD-08): 카드를 탭해 뒤집고, 좌우로 밀어 외움 · 못 외움을 기록한다.
class FlashcardsScreen extends ConsumerWidget {
  const FlashcardsScreen({super.key, required this.selection});

  final WordbookSelection selection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(flashcardsViewModelProvider(selection)).value;
    if (state == null) {
      return AppPage(title: l10n.cardsTitle, children: const []);
    }
    return state.finished
        ? _Result(selection: selection, state: state)
        : _Deck(selection: selection, state: state);
  }
}

class _Deck extends ConsumerStatefulWidget {
  const _Deck({required this.selection, required this.state});

  final WordbookSelection selection;
  final FlashcardsState state;

  @override
  ConsumerState<_Deck> createState() => _DeckState();
}

class _DeckState extends ConsumerState<_Deck> {
  var _cardKey = GlobalKey<_SwipeCardState>();
  var _cardIndex = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final state = widget.state;
    final model = ref.read(
      flashcardsViewModelProvider(widget.selection).notifier,
    );
    final word = state.current;
    // 카드마다 새 상태(뒤집힘 · 드래그 위치 초기화)로 시작한다.
    if (state.doneCount != _cardIndex) {
      _cardIndex = state.doneCount;
      _cardKey = GlobalKey<_SwipeCardState>();
    }

    if (word == null) {
      return AppPage(
        title: l10n.cardsTitle,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: AppTokens.sectionGap),
            child: Column(
              children: [
                const IconBadge(icon: Symbols.style_rounded, size: 48),
                const SizedBox(height: AppTokens.space12),
                Text(
                  l10n.learnTestNeedWords,
                  style: theme.textTheme.titleMedium,
                ),
              ],
            ),
          ),
        ],
      );
    }

    final swipeStyle = theme.textTheme.bodySmall?.copyWith(
      fontSize: AppType.caption,
      fontWeight: FontWeight.w700,
    );

    // 뒤에 겹쳐 보이는 빈 카드 (시안 `.back1` · `.back2`).
    Widget behind(double top, double scale, double opacity) => Positioned(
      left: 0,
      right: 0,
      top: top,
      bottom: 0,
      child: Opacity(
        opacity: opacity,
        child: Transform.scale(
          scale: scale,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(AppTokens.space24),
              border: context.tokens.usesBorders
                  ? Border.all(color: colors.outline)
                  : null,
              boxShadow: context.tokens.cardShadow,
            ),
          ),
        ),
      ),
    );

    return Scaffold(
      body: SafeArea(
        child: AppHeaderColumn(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            StudySessionHeader(
              progress: state.doneCount / state.deck.length,
              position: l10n.cardsProgress(
                state.doneCount + 1,
                state.deck.length,
              ),
              countLabel: l10n.cardsKnownLabel,
              count: state.known.length,
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppTokens.pagePadding,
                  22,
                  AppTokens.pagePadding,
                  0,
                ),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    behind(26, 0.90, 0.55),
                    behind(14, 0.95, 0.8),
                    Positioned.fill(
                      bottom: 28,
                      child: _SwipeCard(
                        key: _cardKey,
                        word: word,
                        bookName: widget.selection.isWrongBook
                            ? l10n.learnWrongBook
                            : state.bookName,
                        onSpeak: () => model.speak(word),
                        onSwiped: (known) => model.mark(memorized: known),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 6, 24, 2),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '‹ ${l10n.cardsUnknown}',
                    style: swipeStyle?.copyWith(color: colors.error),
                  ),
                  Text(
                    '${l10n.cardsKnown} ›',
                    style: swipeStyle?.copyWith(color: colors.primary),
                  ),
                ],
              ),
            ),
            StudyBottom(
              child: Row(
                children: [
                  Expanded(
                    child: AppButton.dangerTonal(
                      label: l10n.cardsUnknown,
                      leading: Icon(
                        LucideIcons.x,
                        size: 20,
                        color: colors.onErrorContainer,
                      ),
                      onPressed: () => _cardKey.currentState?.fling(false),
                    ),
                  ),
                  const SizedBox(width: AppTokens.space12),
                  Expanded(
                    child: AppButton(
                      label: l10n.cardsKnown,
                      leading: Icon(
                        LucideIcons.check,
                        size: 20,
                        color: colors.onTertiary,
                      ),
                      onPressed: () => _cardKey.currentState?.fling(true),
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

/// 탭하면 뒤집히고, 좌우로 밀면 넘어가는 카드 한 장.
class _SwipeCard extends StatefulWidget {
  const _SwipeCard({
    super.key,
    required this.word,
    required this.bookName,
    required this.onSpeak,
    required this.onSwiped,
  });

  final VocabularyWord word;
  final String bookName;
  final VoidCallback onSpeak;

  /// true = 오른쪽(외움), false = 왼쪽(못 외움).
  final ValueChanged<bool> onSwiped;

  @override
  State<_SwipeCard> createState() => _SwipeCardState();
}

class _SwipeCardState extends State<_SwipeCard> with TickerProviderStateMixin {
  static const _commitFraction = 0.3;
  static const _flingVelocity = 700.0;

  late final AnimationController _flip = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 280),
  );
  late final AnimationController _out = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
  );
  double _dx = 0;
  bool _leaving = false;

  @override
  void dispose() {
    _flip.dispose();
    _out.dispose();
    super.dispose();
  }

  void _toggleFlip() {
    if (_leaving) return;
    _flip.isCompleted || _flip.velocity > 0 ? _flip.reverse() : _flip.forward();
  }

  /// 카드를 [known] 쪽으로 날려 보내고 끝나면 알린다. 버튼 · 스와이프 둘 다 이걸 쓴다.
  Future<void> fling(bool known) async {
    if (_leaving) return;
    _leaving = true;
    final width = MediaQuery.sizeOf(context).width;
    final from = _dx;
    final to = (known ? 1 : -1) * width * 1.2;
    _out.addListener(() {
      setState(
        () => _dx = from + (to - from) * Curves.easeIn.transform(_out.value),
      );
    });
    await _out.forward();
    if (mounted) widget.onSwiped(known);
  }

  void _onDragEnd(DragEndDetails details, double width) {
    final velocity = details.primaryVelocity ?? 0;
    if (_dx.abs() > width * _commitFraction ||
        velocity.abs() > _flingVelocity) {
      final known = velocity.abs() > _flingVelocity ? velocity > 0 : _dx > 0;
      fling(known);
    } else {
      setState(() => _dx = 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final tilt = (_dx / width) * 0.35;
    final progress = (_dx.abs() / (width * _commitFraction)).clamp(0.0, 1.0);
    final known = _dx > 0;

    return GestureDetector(
      onTap: _toggleFlip,
      onHorizontalDragUpdate: _leaving
          ? null
          : (d) => setState(() => _dx += d.delta.dx),
      onHorizontalDragEnd: _leaving ? null : (d) => _onDragEnd(d, width),
      child: Transform.translate(
        offset: Offset(_dx, 0),
        child: Transform.rotate(
          angle: tilt,
          child: SizedBox.expand(
            child: Stack(
              fit: StackFit.expand,
              children: [
                AnimatedBuilder(
                  animation: _flip,
                  builder: (context, _) {
                    final angle = _flip.value * math.pi;
                    final showBack = angle > math.pi / 2;
                    return Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, 0.001)
                        ..rotateY(angle),
                      child: Transform(
                        // 뒷면은 거울상으로 보이지 않게 한 번 더 뒤집는다.
                        alignment: Alignment.center,
                        transform: Matrix4.rotationY(showBack ? math.pi : 0),
                        child: _Face(
                          word: widget.word,
                          bookName: widget.bookName,
                          onSpeak: widget.onSpeak,
                          back: showBack,
                        ),
                      ),
                    );
                  },
                ),
                if (progress > 0.05)
                  Positioned(
                    top: AppTokens.space16,
                    left: known ? AppTokens.space16 : null,
                    right: known ? null : AppTokens.space16,
                    child: Opacity(
                      opacity: progress,
                      child: _SwipeTag(
                        label: known ? l10n.cardsKnown : l10n.cardsUnknown,
                        color: known ? colors.primary : colors.error,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 카드 앞면(단어, 민트) · 뒷면(뜻 · 품사 · 예문, 버터). 모서리 24.
class _Face extends StatelessWidget {
  const _Face({
    required this.word,
    required this.bookName,
    required this.onSpeak,
    required this.back,
  });

  final VocabularyWord word;
  final String bookName;
  final VoidCallback onSpeak;
  final bool back;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final mint = context.tokens.pastel(AppPastel.mint);
    final butter = context.tokens.pastel(AppPastel.butter);
    final style = back ? butter : mint;
    final pronunciation = word.pronunciation ?? '';
    final part = word.partOfSpeech ?? '';
    final extra = back
        ? part
        : [
            if (pronunciation.isNotEmpty) pronunciation,
            if (part.isNotEmpty) part,
          ].join(' · ');
    final sub = theme.textTheme.bodyMedium?.copyWith(
      fontSize: AppType.title,
      color: style.sub,
    );
    final chip = colors.surface.withValues(alpha: 0.8);

    return Container(
      decoration: BoxDecoration(
        gradient: back
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  (butter.surface as LinearGradient).colors.first,
                  (butter.surface as LinearGradient).colors.last,
                  (mint.surface as LinearGradient).colors.last,
                ],
                stops: const [0, 0.6, 1],
              )
            : mint.surface,
        borderRadius: BorderRadius.circular(AppTokens.space24),
        boxShadow: style.shadow,
      ),
      child: Stack(
        children: [
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTokens.space24,
                vertical: 64,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    back ? word.meaning : word.word,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.displaySmall?.copyWith(
                      fontSize: back ? AppType.score : AppType.hero,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (extra.isNotEmpty) ...[
                    const SizedBox(height: AppTokens.space12),
                    Text(extra, textAlign: TextAlign.center, style: sub),
                  ],
                  if (back && (word.sentence?.isNotEmpty ?? false)) ...[
                    const SizedBox(height: 26),
                    Text(
                      word.sentence!,
                      textAlign: TextAlign.center,
                      style: sub?.copyWith(color: colors.onSurface),
                    ),
                  ],
                  if (back && (word.contextMeaning?.isNotEmpty ?? false)) ...[
                    const SizedBox(height: AppTokens.space12),
                    Text(
                      word.contextMeaning!,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: AppType.body,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (bookName.isNotEmpty)
            Positioned(
              top: 22,
              left: 22,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: chip,
                  borderRadius: BorderRadius.circular(AppTokens.radiusChip),
                ),
                child: Text(
                  bookName,
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontSize: AppType.caption,
                    fontWeight: FontWeight.w700,
                    color: colors.primary,
                  ),
                ),
              ),
            ),
          Positioned(
            top: 16,
            right: 16,
            child: Pressable(
              onTap: onSpeak,
              semanticLabel: l10n.cardsSpeak,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(shape: BoxShape.circle, color: chip),
                child: Icon(
                  LucideIcons.volume2,
                  size: 20,
                  color: colors.primary,
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 18,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(LucideIcons.refreshCw, size: 18, color: style.sub),
                const SizedBox(width: 6),
                Text(
                  back ? l10n.cardsFlipBackHint : l10n.cardsFlipHint,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontSize: AppType.body,
                    color: style.sub,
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

class _Result extends ConsumerWidget {
  const _Result({required this.selection, required this.state});

  final WordbookSelection selection;
  final FlashcardsState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final model = ref.read(flashcardsViewModelProvider(selection).notifier);
    StudyResultWord item(VocabularyWord w) => StudyResultWord(
      wordId: w.id,
      wordbookId: w.wordbookId,
      word: w.word,
      meaning: w.meaning,
    );
    final unknown = state.unknown;
    return StudyResultView(
      score: state.known.length,
      total: state.deck.length,
      correct: [for (final w in state.known) item(w)],
      wrong: [for (final w in unknown) item(w)],
      retryLabel: unknown.isEmpty ? l10n.cardsRestart : l10n.testRetryWrong,
      onRetry: unknown.isEmpty ? model.restart : model.reviewUnknown,
    );
  }
}

/// 스와이프 중 카드 모서리에 뜨는 "외웠어요" · "못 외웠어요" 표시.
class _SwipeTag extends StatelessWidget {
  const _SwipeTag({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTokens.space12,
        vertical: AppTokens.space4,
      ),
      decoration: ShapeDecoration(
        shape: StadiumBorder(side: BorderSide(color: color, width: 2)),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(color: color),
      ),
    );
  }
}
