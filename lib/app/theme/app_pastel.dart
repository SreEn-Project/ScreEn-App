import 'package:flutter/material.dart';

/// 파스텔 6색 (시안 "파스텔 색 지정", docs/design.md).
/// 단어장 아이콘 네모 · 학습 방식 카드 · 홈 카드가 돌려 쓴다. 한 단어장 · 한 기능에는 한 색만.
enum AppPastel { mint, peach, sky, lilac, butter, rose }

/// 파스텔 한 색의 면 · 글자 · 그림자. 화면에서는 `context.tokens.pastel(AppPastel.x)`로 가져온다.
@immutable
class PastelStyle {
  const PastelStyle({
    required this.surface,
    required this.tile,
    required this.text,
    required this.shadow,
    this.sub = const Color(0xFF5F6F66),
  });

  /// 한 색 면 (단어장 네모 · 작은 칸). 번짐 없이 같은 색 하나 (다크는 채도를 낮춘 어두운 면).
  final Gradient surface;

  /// 눌러서 들어가는 큰 타일(홈 바로가기 · 학습 방식 · 짝 맞추기 카드)의 옅은 면.
  final Color tile;

  /// 면 위 글자 · 아이콘 색.
  final Color text;

  /// 면 위 보조 글자 (바로가기 타일 설명).
  final Color sub;

  /// 타일 그림자: 색이 번지지 않는 옅은 회색 그림자 (라이트만, 다크는 빈 목록).
  final List<BoxShadow> shadow;

  /// 면의 대표 단색 (작은 점 · 테두리용).
  Color get solid => (surface as LinearGradient).colors.first;
}

LinearGradient _g(int a, int b) => LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(a), Color(b)],
);

/// 한 색 면 (두 색이 같은 그라데이션).
LinearGradient _flat(int a) => _g(a, a);

/// 눌러서 들어가는 타일의 옅은 회색 그림자 (2026-12-24 시안: 색 번짐 없음).
const List<BoxShadow> _tileShadow = [
  BoxShadow(color: Color(0x12141E28), offset: Offset(0, 1), blurRadius: 3),
  BoxShadow(color: Color(0x1A141E28), offset: Offset(0, 6), blurRadius: 16),
];

abstract final class AppPastels {
  static final Map<AppPastel, PastelStyle> light = {
    AppPastel.mint: PastelStyle(
      surface: _flat(0xFFD3EFDB),
      tile: const Color(0xFFE6F5EB),
      text: const Color(0xFF2F8A52),
      shadow: _tileShadow,
    ),
    AppPastel.peach: PastelStyle(
      surface: _flat(0xFFFBDFCD),
      tile: const Color(0xFFFDEEE4),
      text: const Color(0xFFC4651A),
      shadow: _tileShadow,
    ),
    AppPastel.sky: PastelStyle(
      surface: _flat(0xFFD2E5F3),
      tile: const Color(0xFFE5F0F9),
      text: const Color(0xFF2F6AA3),
      shadow: _tileShadow,
    ),
    AppPastel.lilac: PastelStyle(
      surface: _flat(0xFFE2D9F3),
      tile: const Color(0xFFEFEAFA),
      text: const Color(0xFF6C4FB0),
      shadow: _tileShadow,
    ),
    AppPastel.butter: PastelStyle(
      surface: _flat(0xFFF7EDC0),
      tile: const Color(0xFFFBF4D9),
      text: const Color(0xFF8A6D12),
      shadow: _tileShadow,
    ),
    AppPastel.rose: PastelStyle(
      surface: _flat(0xFFF6D9DF),
      tile: const Color(0xFFFBE9EC),
      text: const Color(0xFFB0473F),
      shadow: _tileShadow,
    ),
  };

  static final Map<AppPastel, PastelStyle> dark = {
    AppPastel.mint: PastelStyle(
      surface: _flat(0xFF1F3A2B),
      tile: const Color(0xFF1F3A2B),
      text: const Color(0xFF5CC486),
      shadow: const [],
      sub: const Color(0xFF9AA7A0),
    ),
    AppPastel.peach: PastelStyle(
      surface: _flat(0xFF3D2A1F),
      tile: const Color(0xFF3D2A1F),
      text: const Color(0xFFF2B27A),
      shadow: const [],
      sub: const Color(0xFF9AA7A0),
    ),
    AppPastel.sky: PastelStyle(
      surface: _flat(0xFF1F3347),
      tile: const Color(0xFF1F3347),
      text: const Color(0xFF7DB6E6),
      shadow: const [],
      sub: const Color(0xFF9AA7A0),
    ),
    AppPastel.lilac: PastelStyle(
      surface: _flat(0xFF2D2742),
      tile: const Color(0xFF2D2742),
      text: const Color(0xFFB9A6EA),
      shadow: const [],
      sub: const Color(0xFF9AA7A0),
    ),
    AppPastel.butter: PastelStyle(
      surface: _flat(0xFF3A3418),
      tile: const Color(0xFF3A3418),
      text: const Color(0xFFE3CF6E),
      shadow: const [],
      sub: const Color(0xFF9AA7A0),
    ),
    AppPastel.rose: PastelStyle(
      surface: _flat(0xFF3D2229),
      tile: const Color(0xFF3D2229),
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
