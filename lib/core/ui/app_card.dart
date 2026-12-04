import 'package:flutter/material.dart';

import '../../app/theme/app_tokens.dart';
import 'pressable.dart';

/// 모서리 16dp 흰 카드 + 1dp 옅은 테두리 (docs/design.md).
/// [AppCard.elevated]는 시안의 떠 있는 흰 카드: 짧은 그림자(라이트) 또는 구분선(다크).
/// 반복 목록 행마다 감싸지 말고, 목록은 카드 하나 안에 행 + 구분선으로 묶는다.
/// [gradient]를 주면 배경 대신 그라데이션을 쓴다 (홈 상단 카드 전용).
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppTokens.pagePadding),
    this.color,
    this.gradient,
    this.onTap,
    this.radius = AppTokens.radiusCard,
    this.shadow = false,
    this.bordered = true,
    this.elevated = false,
  });

  /// 떠 보이는 흰 카드 (라이트: 짧은 그림자 + 아주 옅은 테두리, 다크: 그림자 없이 구분선). 화면에 붙은 구역 아래에서 덩어리 하나만 띄울 때 쓴다.
  const AppCard.elevated({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppTokens.pagePadding),
    this.onTap,
    this.radius = AppTokens.radiusCard,
  }) : color = null,
       gradient = null,
       shadow = false,
       bordered = false,
       elevated = true;

  /// 테두리 · 그림자 · 배경 없는 평평한 구역. 카드 대신 구역을 선(구분선)과 큰 글자로 나눌 때 쓴다.
  const AppCard.flat({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.onTap,
  }) : color = Colors.transparent,
       gradient = null,
       radius = AppTokens.radiusCard,
       shadow = false,
       bordered = false,
       elevated = false;

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final Gradient? gradient;
  final VoidCallback? onTap;
  final double radius;
  final bool shadow;

  /// true면 짧고 진한 그림자로 화면 위에 확실히 떠 보인다.
  final bool elevated;

  /// 1dp 옅은 테두리. 그림자를 약하게 한 대신 표면 경계를 나눈다 (그라데이션 카드엔 안 그린다).
  final bool bordered;

  bool get isFlat =>
      bordered == false && shadow == false && color == Colors.transparent;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final tokens = context.tokens;
    final Border? border;
    if (gradient != null) {
      border = null;
    } else if (elevated) {
      border = Border.all(color: floatEdgeColor(colors));
    } else if (bordered) {
      border = Border.all(color: cardEdgeColor(colors));
    } else {
      border = null;
    }
    final card = DecoratedBox(
      decoration: BoxDecoration(
        color: gradient == null ? (color ?? colors.surface) : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(radius),
        border: border,
        boxShadow: elevated || shadow ? tokens.cardShadow : null,
      ),
      child: Padding(padding: padding, child: child),
    );

    final body = isFlat ? FlatScope(child: card) : card;
    if (onTap == null) return body;
    return Pressable(onTap: onTap, scale: 0.98, child: body);
  }
}

/// [AppCard.flat] 안임을 알린다: 안쪽 목록 행 · 구분선은 페이지 여백에 맞춰 좌우 패딩을 줄인다.
class FlatScope extends InheritedWidget {
  const FlatScope({super.key, required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FlatScope>() != null;

  /// 평평한 구역 안 행의 좌우 패딩.
  static const double rowPaddingH = AppTokens.space4;

  @override
  bool updateShouldNotify(FlatScope oldWidget) => false;
}

/// 보통 카드 테두리: 라이트는 옅은 선(--line2), 다크는 그림자가 없어 구분선(--line)으로 층을 나눈다.
Color cardEdgeColor(ColorScheme colors) => colors.brightness == Brightness.light
    ? colors.outlineVariant
    : colors.outline;

/// 떠 보이는 카드 테두리: 라이트는 그림자를 돕는 아주 옅은 선, 다크는 구분선(층 나눔).
Color floatEdgeColor(ColorScheme colors) =>
    colors.brightness == Brightness.light
    ? const Color(0x1414281E)
    : colors.outline;

/// 떠 보이는 카드 · tile 묶음의 그림자 (라이트만, 다크는 빈 목록).
List<BoxShadow> tileShadow(BuildContext context) => context.tokens.cardShadow;
