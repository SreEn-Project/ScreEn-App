import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../app/theme/app_type.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/vocabulary.dart';
import '../screens/wordbook_form_screen.dart';
import 'highlight_text.dart';

/// 단어장의 파스텔 색: 고른 색이 있으면 그것, 없으면 목록 순서대로 돌려 쓴다.
AppPastel wordbookPastel(Wordbook book, int index) => book.color == null
    ? AppPastels.cycle(index)
    : AppPastel.values[book.color!.clamp(0, AppPastel.values.length - 1)];

/// 단어장 한 줄 (AD-04, 시안 "단어장" · "내 단어장" · "검색 결과"):
/// 파스텔 네모(52) + 이름 14 + 단어가 하나씩 넘어가는 줄 13, 오른쪽에 외운 단어 수 링 + "N단어".
/// 링은 외운 수 / 전체 단어만큼 찬다. [AppTileGroup] 안에서 쓴다.
class WordbookCard extends StatelessWidget {
  const WordbookCard({
    super.key,
    required this.book,
    required this.pastel,
    required this.onTap,
    this.samples = const [],
    this.query = '',
    this.swatchSize = 52,
    this.ringSize = 42,
    this.verticalPadding = 14,
    this.selected,
  });

  final Wordbook book;
  final AppPastel pastel;
  final VoidCallback onTap;

  /// "단어 · 뜻" 몇 개.
  final List<String> samples;

  /// 이름에서 강조할 검색어.
  final String query;

  /// 파스텔 네모 · 링 크기 (학습 시작은 44 · 36).
  final double swatchSize;
  final double ringSize;
  final double verticalPadding;

  /// 고르기 목록에서: true면 연한 초록 바탕 + 네모에 체크. null이면 고르는 목록이 아니다.
  final bool? selected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final style = context.tokens.pastel(pastel);
    final icon = wordbookIcons[book.icon];
    final ratio = book.wordCount == 0
        ? 0.0
        : book.memorizedCount / book.wordCount;

    final small = ringSize < 42;
    final on = selected ?? false;

    Widget swatch = Container(
      width: swatchSize,
      height: swatchSize,
      decoration: BoxDecoration(
        gradient: style.surface,
        borderRadius: BorderRadius.circular(AppTokens.radiusButton),
      ),
      child: icon == null ? null : Icon(icon, size: 22, color: style.text),
    );
    if (on) {
      swatch = Stack(
        clipBehavior: Clip.none,
        children: [
          swatch,
          const Positioned(right: -5, bottom: -5, child: AppCheckDot()),
        ],
      );
    }

    return Pressable(
      onTap: onTap,
      scale: 0.99,
      semanticLabel: book.name,
      selected: selected,
      child: Container(
        color: on ? theme.colorScheme.primaryContainer : null,
        padding: EdgeInsets.symmetric(
          horizontal: AppTokens.pagePadding,
          vertical: verticalPadding,
        ),
        child: Row(
          children: [
            swatch,
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HighlightText(
                    text: book.name,
                    query: query,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontSize: AppType.bodyL,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  _Ticker(
                    lines: samples.isEmpty ? [l10n.vocabNoSample] : samples,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppTokens.space12),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppProgressRing(
                  value: ratio,
                  label: '${book.memorizedCount}',
                  size: ringSize,
                  strokeWidth: 4,
                  labelSize: small ? AppType.tiny : AppType.body,
                ),
                const SizedBox(height: AppTokens.space4),
                Text(
                  l10n.vocabWordsShort(book.wordCount),
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontSize: AppType.micro,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// 한 줄짜리 글을 3초마다 위로 넘겨 가며 보여 준다 (시안 `.tick`). 애니메이션을 끈 기기에서는 첫 줄만.
class _Ticker extends StatefulWidget {
  const _Ticker({required this.lines});

  final List<String> lines;

  @override
  State<_Ticker> createState() => _TickerState();
}

class _TickerState extends State<_Ticker> {
  Timer? _timer;
  int _index = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(_Ticker old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    final moving =
        widget.lines.length > 1 && !MediaQuery.disableAnimationsOf(context);
    if (!moving) {
      _timer?.cancel();
      _timer = null;
      _index = 0;
    } else {
      _timer ??= Timer.periodic(
        const Duration(seconds: 3),
        (_) => setState(() => _index++),
      );
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final i = _index % widget.lines.length;
    final height = MediaQuery.textScalerOf(context).scale(20);
    return ClipRect(
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          layoutBuilder: (current, previous) => Stack(
            alignment: Alignment.centerLeft,
            children: [...previous, ?current],
          ),
          transitionBuilder: (child, animation) => SlideTransition(
            position: Tween(
              begin: Offset(0, child.key == ValueKey(i) ? 1 : -1),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
          child: SizedBox(
            key: ValueKey(i),
            width: double.infinity,
            child: Text(
              widget.lines[i],
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: AppType.body,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
