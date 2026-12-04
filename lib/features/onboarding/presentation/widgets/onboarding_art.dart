import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../app/theme/app_type.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';

/// 소개 4장의 그림 (시안 "Onboarding" ~ "Onboarding4" `.art`). 번짐 원 위에 올린다.
class OnboardingArt extends StatelessWidget {
  const OnboardingArt(this.page, {super.key});

  final int page;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = Theme.of(context).colorScheme;
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: SizedBox(
        width: 300,
        height: 320,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.surfaceContainer,
              ),
            ),
            for (final (p, a) in [
              (AppPastel.mint, const Alignment(-0.4, -0.4)),
              (AppPastel.peach, const Alignment(0.5, -0.3)),
              (AppPastel.sky, const Alignment(0.1, 0.6)),
            ])
              Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    center: a,
                    radius: 0.6,
                    colors: [
                      tokens.pastel(p).solid,
                      tokens.pastel(p).solid.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            switch (page) {
              0 => const _Phone(selecting: false),
              1 => const _Phone(selecting: true),
              2 => const _WordCards(),
              _ => const _Progress(),
            },
          ],
        ),
      ),
    );
  }
}

/// 휴대폰 모형: 번역 칸이 뜬 모습, 또는 영역을 고르는 모습.
class _Phone extends StatelessWidget {
  const _Phone({required this.selecting});

  final bool selecting;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final tokens = context.tokens;
    final mint = tokens.pastel(AppPastel.mint);

    Widget line(double factor) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: FractionallySizedBox(
        widthFactor: factor,
        alignment: Alignment.centerLeft,
        child: Container(
          height: 8,
          decoration: BoxDecoration(
            color: colors.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ),
    );

    Widget chip(String label, {required bool on}) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: ShapeDecoration(
        shape: StadiumBorder(
          side: !on && tokens.usesBorders
              ? BorderSide(color: colors.outline)
              : BorderSide.none,
        ),
        color: on ? tokens.accentFill : colors.surface,
        shadows: tokens.cardShadow,
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          fontSize: AppType.micro,
          fontWeight: FontWeight.w700,
          color: on ? colors.onTertiary : colors.primary,
        ),
      ),
    );

    final phone = Container(
      width: 176,
      height: 300,
      padding: const EdgeInsets.fromLTRB(14, 22, 14, 14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(26),
        border: tokens.usesBorders ? Border.all(color: colors.outline) : null,
        boxShadow: tokens.cardShadow,
      ),
      // 글꼴이 커져 줄이 늘면 아래가 잘려 보이게 둔다.
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Column(
          children: [
            line(0.8),
            line(1),
            line(0.6),
            if (selecting) ...[
              for (final f in [1.0, 0.8, 1.0, 0.6, 1.0, 0.8]) line(f),
            ] else ...[
              Container(
                width: double.infinity,
                margin: const EdgeInsets.fromLTRB(0, 8, 0, 18),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  gradient: mint.surface,
                  borderRadius: BorderRadius.circular(AppTokens.radiusS),
                  boxShadow: mint.shadow,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.onboardingArtLangs,
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontSize: AppType.tiny,
                        color: mint.text,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.onboardingArtTranslated,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: AppType.caption,
                        fontWeight: FontWeight.w700,
                        color: colors.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
              line(1),
              line(0.8),
              line(0.6),
              line(1),
            ],
          ],
        ),
      ),
    );
    if (!selecting) return phone;

    return SizedBox(
      width: 188,
      height: 328,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          phone,
          Positioned(
            left: 9,
            right: 9,
            top: 100,
            height: 106,
            child: CustomPaint(painter: _SelectionPainter(colors.tertiary)),
          ),
          Positioned(
            bottom: 0,
            child: Row(
              children: [
                chip(l10n.onboardingArtDrag, on: true),
                const SizedBox(width: 6),
                chip(l10n.onboardingArtFull, on: false),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 영역 선택 틀: 옅은 면 + 점선 + 네 모서리 점.
class _SelectionPainter extends CustomPainter {
  const _SelectionPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(AppTokens.radiusChip),
    );
    canvas.drawRRect(rect, Paint()..color = color.withValues(alpha: 0.07));
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (final PathMetric metric in (Path()..addRRect(rect)).computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 10) {
        canvas.drawPath(metric.extractPath(d, d + 6), stroke);
      }
    }
    final dot = Paint()..color = color;
    for (final p in [
      Offset.zero,
      Offset(size.width, 0),
      Offset(0, size.height),
      Offset(size.width, size.height),
    ]) {
      canvas.drawCircle(p, 4, dot);
    }
  }

  @override
  bool shouldRepaint(_SelectionPainter old) => old.color != color;
}

/// 겹친 단어 카드 3장.
class _WordCards extends StatelessWidget {
  const _WordCards();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;

    Widget card(AppPastel pastel, {Widget? child}) {
      final style = tokens.pastel(pastel);
      return Container(
        width: 190,
        height: 118,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: style.surface,
          borderRadius: BorderRadius.circular(20),
          boxShadow: style.shadow,
        ),
        child: child,
      );
    }

    return SizedBox(
      width: 240,
      height: 260,
      child: Stack(
        children: [
          Positioned(
            left: 30,
            top: 0,
            child: Transform.rotate(
              angle: -0.105,
              child: Opacity(opacity: 0.75, child: card(AppPastel.sky)),
            ),
          ),
          Positioned(
            left: 20,
            top: 56,
            child: Transform.rotate(
              angle: 0.07,
              child: Opacity(opacity: 0.9, child: card(AppPastel.lilac)),
            ),
          ),
          Positioned(
            left: 24,
            top: 120,
            child: card(
              AppPastel.mint,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'borrow',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontSize: AppType.heading,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    AppLocalizations.of(context).onboardingArtWordHint,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontSize: AppType.body,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 8/10 고리 + 요일 칸.
class _Progress extends StatelessWidget {
  const _Progress();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final tokens = context.tokens;
    final days = MaterialLocalizations.of(context).narrowWeekdays;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: colors.surface,
            boxShadow: tokens.pastel(AppPastel.mint).shadow,
          ),
          child: const AppProgressRing(
            value: 0.8,
            label: '8/10',
            size: 140,
            strokeWidth: 16,
            labelSize: AppType.display,
          ),
        ),
        const SizedBox(height: 18),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 월 ~ 일 (일요일은 아직).
            for (final i in [1, 2, 3, 4, 5, 6, 0])
              Container(
                width: 28,
                height: 36,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: i == 0 ? colors.surface : colors.tertiary,
                  borderRadius: BorderRadius.circular(AppTokens.radiusChip),
                  border: i == 0 && tokens.usesBorders
                      ? Border.all(color: colors.outline)
                      : null,
                  boxShadow: tokens.cardShadow,
                ),
                child: Text(
                  days[i],
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontSize: AppType.caption,
                    fontWeight: FontWeight.w700,
                    color: i == 0 ? colors.onSurfaceVariant : colors.onTertiary,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
