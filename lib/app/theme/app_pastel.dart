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
    this.sub = const Color(0xFF5F6F66),
  });

  /// 135° 그라데이션 면 (다크는 채도를 낮춘 어두운 면).
  final Gradient surface;

  /// 면 위 글자 · 아이콘 색.
  final Color text;

  /// 면 위 보조 글자 (바로가기 타일 설명).
  final Color sub;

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

/// 짧은 진한 그림자(.18) + 넓게 번지는 같은 계열 그림자(.50) 두 겹 (시안 "colored glow shadows").
List<BoxShadow> _glow(Color near, Color far, [double strength = 0.50]) => [
  BoxShadow(
    color: near.withValues(alpha: 0.18),
    offset: const Offset(0, 2),
    blurRadius: 3,
  ),
  BoxShadow(
    color: far.withValues(alpha: strength),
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
      shadow: _glow(const Color(0xFF3C8C5F), const Color(0xFF6EC896)),
    ),
    AppPastel.peach: PastelStyle(
      surface: _g(0xFFFBDFCD, 0xFFFDF1E8),
      text: const Color(0xFFC4651A),
      shadow: _glow(const Color(0xFFBE6E46), const Color(0xFFF5A06E)),
    ),
    AppPastel.sky: PastelStyle(
      surface: _g(0xFFD2E5F3, 0xFFEEF6FB),
      text: const Color(0xFF2F6AA3),
      shadow: _glow(const Color(0xFF4678A0), const Color(0xFF6EAAE1)),
    ),
    AppPastel.lilac: PastelStyle(
      surface: _g(0xFFE2D9F3, 0xFFF4F0FB),
      text: const Color(0xFF6C4FB0),
      shadow: _glow(const Color(0xFF785FAA), const Color(0xFFAA8CE6)),
    ),
    AppPastel.butter: PastelStyle(
      surface: _g(0xFFF7EDC0, 0xFFFCF8E3),
      text: const Color(0xFF8A6D12),
      shadow: _glow(const Color(0xFFA08228), const Color(0xFFE6C85A), 0.45),
    ),
    AppPastel.rose: PastelStyle(
      surface: _g(0xFFF6D9DF, 0xFFFCEEF1),
      text: const Color(0xFFB0473F),
      shadow: _glow(const Color(0xFFBE6478), const Color(0xFFDC788C)),
    ),
  };

  static final Map<AppPastel, PastelStyle> dark = {
    AppPastel.mint: PastelStyle(
      surface: _g(0xFF1F3A2B, 0xFF18271F),
      text: const Color(0xFF5CC486),
      shadow: const [],
      sub: const Color(0xFF9AA7A0),
    ),
    AppPastel.peach: PastelStyle(
      surface: _g(0xFF3D2A1F, 0xFF2A1D15),
      text: const Color(0xFFF2B27A),
      shadow: const [],
      sub: const Color(0xFF9AA7A0),
    ),
    AppPastel.sky: PastelStyle(
      surface: _g(0xFF1F3347, 0xFF16222F),
      text: const Color(0xFF7DB6E6),
      shadow: const [],
      sub: const Color(0xFF9AA7A0),
    ),
    AppPastel.lilac: PastelStyle(
      surface: _g(0xFF2D2742, 0xFF201C30),
      text: const Color(0xFFB9A6EA),
      shadow: const [],
      sub: const Color(0xFF9AA7A0),
    ),
    AppPastel.butter: PastelStyle(
      surface: _g(0xFF3A3418, 0xFF28240F),
      text: const Color(0xFFE3CF6E),
      shadow: const [],
      sub: const Color(0xFF9AA7A0),
    ),
    AppPastel.rose: PastelStyle(
      surface: _g(0xFF3D2229, 0xFF2B171C),
      text: const Color(0xFFF19A91),
      shadow: const [],
      sub: const Color(0xFF9AA7A0),
    ),
  };

  /// 목록에서 차례로 색을 돌려 쓸 때 (단어장 아이콘 등).
  static AppPastel cycle(int index) =>
      AppPastel.values[index % AppPastel.values.length];
}

/// 홈 주간 칸 색 (시안 `.cells`): 목표 달성률만큼 아래부터 채운다.
@immutable
class WeekCellColors {
  const WeekCellColors({
    required this.base,
    required this.fill,
    required this.line,
    required this.text,
    required this.done,
    required this.doneLine,
    required this.doneText,
    required this.todayFill,
    required this.todayLine,
    required this.todayText,
  });

  final Color base;
  final Color fill;
  final Color line;
  final Color text;

  /// 100% 달성한 날의 면.
  final Gradient done;
  final Color doneLine;
  final Color doneText;
  final Color todayFill;
  final Color todayLine;
  final Color todayText;

  static final light = WeekCellColors(
    base: const Color(0xFFFFFFFF),
    fill: const Color(0xFFC4E8D1),
    line: const Color(0xFFB3D6C0),
    text: const Color(0xFF3D5A49),
    done: _g(0xFFD3F0DE, 0xFFB6E3C8),
    doneLine: const Color(0xFF72C08F),
    doneText: const Color(0xFF1F6B3F),
    todayFill: const Color(0xFFFFE3CB),
    todayLine: const Color(0xFFF59A3C),
    todayText: const Color(0xFFC4651A),
  );

  static final dark = WeekCellColors(
    base: const Color(0xFF1B211E),
    fill: const Color(0xFF27503A),
    line: const Color(0xFF31503F),
    text: const Color(0xFFBFD3C7),
    done: _g(0xFF2A5740, 0xFF214632),
    doneLine: const Color(0xFF4E9A6E),
    doneText: const Color(0xFFB9EBCD),
    todayFill: const Color(0xFF4A331C),
    todayLine: const Color(0xFFF59A3C),
    todayText: const Color(0xFFF2B27A),
  );
}
