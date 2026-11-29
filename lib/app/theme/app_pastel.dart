import 'package:flutter/material.dart';

/// 파스텔 6색 (시안 "파스텔 색 지정", docs/design.md).
/// 단어장 아이콘 네모 · 학습 방식 카드 · 홈 카드가 돌려 쓴다. 한 단어장 · 한 기능에는 한 색만.
enum AppPastel { mint, peach, sky, lilac, butter, rose }

/// 파스텔 한 색의 면 · 글자 · 그림자. 화면에서는 `context.tokens.pastel(AppPastel.x)`로 가져온다.
@immutable
class PastelStyle {
  const PastelStyle({
    required this.surface,
    required this.text,
    required this.shadow,
  });

  /// 135° 그라데이션 면 (다크는 채도를 낮춘 어두운 면).
  final Gradient surface;

  /// 면 위 글자 · 아이콘 색.
  final Color text;

  /// 번짐 그림자 (라이트만 두 겹, 다크는 빈 목록).
  final List<BoxShadow> shadow;

  /// 면의 대표 단색 (작은 점 · 테두리용).
  Color get solid => (surface as LinearGradient).colors.first;
}

LinearGradient _g(int a, int b) => LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(a), Color(b)],
);

/// rgb(그림자)를 .18 / .45 두 겹으로 (시안 규칙).
List<BoxShadow> _glow(int r, int g, int b) => [
  BoxShadow(
    color: Color.fromRGBO(r, g, b, 0.18),
    offset: const Offset(0, 2),
    blurRadius: 3,
  ),
  BoxShadow(
    color: Color.fromRGBO(r, g, b, 0.45),
    offset: const Offset(0, 14),
    blurRadius: 30,
    spreadRadius: 2,
  ),
];

abstract final class AppPastels {
  static final Map<AppPastel, PastelStyle> light = {
    AppPastel.mint: PastelStyle(
      surface: _g(0xFFD3EFDB, 0xFFEEF9F1),
      text: const Color(0xFF2F8A52),
      shadow: _glow(60, 160, 100),
    ),
    AppPastel.peach: PastelStyle(
      surface: _g(0xFFFBDFCD, 0xFFFDF1E8),
      text: const Color(0xFFC4651A),
      shadow: _glow(235, 150, 100),
    ),
    AppPastel.sky: PastelStyle(
      surface: _g(0xFFD2E5F3, 0xFFEEF6FB),
      text: const Color(0xFF2F6AA3),
      shadow: _glow(90, 150, 200),
    ),
    AppPastel.lilac: PastelStyle(
      surface: _g(0xFFE2D9F3, 0xFFF4F0FB),
      text: const Color(0xFF6C4FB0),
      shadow: _glow(150, 120, 210),
    ),
    AppPastel.butter: PastelStyle(
      surface: _g(0xFFF7EDC0, 0xFFFCF8E3),
      text: const Color(0xFF8A6D12),
      shadow: _glow(210, 180, 60),
    ),
    AppPastel.rose: PastelStyle(
      surface: _g(0xFFF6D9DF, 0xFFFCEEF1),
      text: const Color(0xFFB0473F),
      shadow: _glow(220, 120, 140),
    ),
  };

  static final Map<AppPastel, PastelStyle> dark = {
    AppPastel.mint: PastelStyle(
      surface: _g(0xFF1F3A2B, 0xFF18271F),
      text: const Color(0xFF5CC486),
      shadow: const [],
    ),
    AppPastel.peach: PastelStyle(
      surface: _g(0xFF3D2A1F, 0xFF2A1D15),
      text: const Color(0xFFF2B27A),
      shadow: const [],
    ),
    AppPastel.sky: PastelStyle(
      surface: _g(0xFF1F3347, 0xFF16222F),
      text: const Color(0xFF7DB6E6),
      shadow: const [],
    ),
    AppPastel.lilac: PastelStyle(
      surface: _g(0xFF2D2742, 0xFF201C30),
      text: const Color(0xFFB9A6EA),
      shadow: const [],
    ),
    AppPastel.butter: PastelStyle(
      surface: _g(0xFF3A3418, 0xFF28240F),
      text: const Color(0xFFE3CF6E),
      shadow: const [],
    ),
    AppPastel.rose: PastelStyle(
      surface: _g(0xFF3D2229, 0xFF2B171C),
      text: const Color(0xFFF19A91),
      shadow: const [],
    ),
  };

  /// 목록에서 차례로 색을 돌려 쓸 때 (단어장 아이콘 등).
  static AppPastel cycle(int index) =>
      AppPastel.values[index % AppPastel.values.length];
}
