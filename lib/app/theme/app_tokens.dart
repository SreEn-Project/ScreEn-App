import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_pastel.dart';

export 'app_pastel.dart';

/// ColorScheme에 없는 디자인 토큰 (docs/design.md).
/// 화면에서는 `context.tokens`로 가져온다.
@immutable
class AppTokens extends ThemeExtension<AppTokens> {
  const AppTokens({
    required this.background,
    required this.accent,
    required this.accentFill,
    required this.mute,
    required this.warn,
    required this.warnBg,
    required this.toast,
    required this.heroGradient,
    required this.cardShadow,
    required this.floatShadow,
    required this.barShadow,
    required this.glowShadow,
    required this.pastels,
    required this.week,
  });

  /// 화면 배경 (--bg).
  final Color background;

  /// 상태 점 등 아주 작은 강조 (주색과 같은 초록).
  final Color accent;

  /// 주요 버튼 · 선택 칸 · 진행 막대 면 (--accent-fill). 위 글자는 흰색.
  final Color accentFill;

  /// 흐린 글자 (--mute): 비활성 · 자리 표시.
  final Color mute;

  /// 경고 글자 · 면 (--warn / --warn-bg).
  final Color warn;
  final Color warnBg;

  /// 토스트 면.
  final Color toast;

  /// 홈 요약 카드 면 (민트 파스텔).
  final Gradient heroGradient;

  /// 흰 카드가 떠 보이는 짧은 그림자 (라이트만).
  final List<BoxShadow> cardShadow;

  /// 팝업 · 확인창 · 토스트 그림자.
  final List<BoxShadow> floatShadow;

  /// 헤더(아래로) · 하단 탭바(위로) 그림자. 아래로 퍼지는 값이며 탭바는 y를 뒤집어 쓴다.
  final List<BoxShadow> barShadow;

  /// 예전 primary 버튼 빛. 새 시안에는 없어서 빈 목록.
  final List<BoxShadow> glowShadow;

  final Map<AppPastel, PastelStyle> pastels;

  PastelStyle pastel(AppPastel p) => pastels[p]!;

  /// 홈 주간 칸 색.
  final WeekCellColors week;

  /// 모서리: XS 8(토스트 · 안내 띠 · 작은 배지) · S 12(입력 · 아이콘 네모 · 확인창)
  /// · 버튼 14 · M 16(카드) · 시트 18(아래 시트 22) · L 20(하단 탭바).
  static const double radiusXs = 8;
  static const double radiusChip = 10;
  static const double radiusS = 12;
  static const double radiusButton = 14;
  static const double radiusM = 16;
  static const double radiusL = 20;
  static const double radiusCard = 16;
  static const double radiusSheet = 18;

  /// 아래 시트의 윗모서리 (시안 `.sh` 22).
  static const double radiusBottomSheet = 22;
  static const double radiusInput = 12;

  /// 작은 링크("전체 보기")의 › 아이콘 크기와 글자 사이 (시안 14).
  static const double linkIconSize = 14;
  static const double linkIconGap = 2;

  static const double pagePadding = 20;

  /// 플로팅 버튼 미리보기 색 (라이트 · 다크 공통).
  static const hostScreen = AppColors.hostScreen;
  static const floatingFill = AppColors.floatingFill;
  static const floatingInk = AppColors.floatingInk;

  /// 입력 화면(단어장 · 단어 편집)의 칸 · 버튼 좌우 여백 (시안: 40).
  static const double formInset = 40;

  /// 간격 토큰 (8 배수 기준, 4 보조). margin · gap · padding은 이 값만 쓴다.
  static const double space4 = 4;
  static const double space8 = 8;
  static const double space12 = 12;
  static const double space16 = 16;
  static const double space24 = 24;

  /// 섹션 띠(AppSectionBand) 높이.
  static const double bandHeight = 44;

  /// 카드 사이 간격 (시안: 14).
  static const double cardGap = 14;

  /// 설정 줄 최소 높이 (시안 `.st` 54).
  static const double rowHeight = 54;

  /// 카드 안 목록 한 줄의 좌우 · 위아래 패딩, 카드 위아래 패딩, 구분선 들여쓰기.
  static const double rowPaddingH = pagePadding;
  static const double rowPaddingV = 14;
  static const double cardListPaddingV = 6;

  /// 섹션 사이 간격 · 섹션 제목과 카드 사이 간격 · 제목 왼쪽 들여쓰기.
  static const double sectionGap = space24;
  static const double sectionTitleGap = 10;
  static const double sectionTitleIndent = 6;
  static const double largeButtonHeight = 56;
  static const double headerHeight = 64;

  /// 하단 탭바 높이 (시안 72).
  static const double bottomNavHeight = 72;

  /// 하단 탭바 높이 + 여백. 스크롤 화면 아래쪽에 이만큼 비워 둔다.
  static const double bottomNavSpace = 96;

  static final light = AppTokens(
    background: AppColors.lightBackground,
    accent: AppColors.light.primary,
    accentFill: AppColors.lightAccentFill,
    mute: AppColors.lightMute,
    warn: AppColors.lightWarn,
    warnBg: AppColors.lightWarnBg,
    toast: AppColors.lightToast,
    heroGradient: AppPastels.light[AppPastel.mint]!.surface,
    cardShadow: [
      BoxShadow(
        color: AppColors.shadowInk.withValues(alpha: 0.14),
        offset: const Offset(0, 2),
        blurRadius: 3,
      ),
      BoxShadow(
        color: AppColors.shadowInk.withValues(alpha: 0.20),
        offset: const Offset(0, 8),
        blurRadius: 18,
        spreadRadius: -2,
      ),
    ],
    floatShadow: [
      BoxShadow(
        color: AppColors.shadowInk.withValues(alpha: 0.28),
        offset: const Offset(0, 8),
        blurRadius: 22,
      ),
    ],
    barShadow: [
      BoxShadow(
        color: AppColors.shadowGreen.withValues(alpha: 0.13),
        offset: const Offset(0, 5),
        blurRadius: 14,
      ),
    ],
    glowShadow: const [],
    pastels: AppPastels.light,
    week: WeekCellColors.light,
  );

  static final dark = AppTokens(
    background: AppColors.darkBackground,
    accent: AppColors.dark.primary,
    accentFill: AppColors.darkAccentFill,
    mute: AppColors.darkMute,
    warn: AppColors.darkWarn,
    warnBg: AppColors.darkWarnBg,
    toast: AppColors.darkToast,
    heroGradient: AppPastels.dark[AppPastel.mint]!.surface,
    // 다크는 그림자 없이 표면 색 차이와 구분선으로 층을 나눈다 (시안 규칙).
    cardShadow: const [],
    floatShadow: const [
      BoxShadow(color: Color(0x66000000), offset: Offset(0, 8), blurRadius: 22),
    ],
    barShadow: const [],
    glowShadow: const [],
    pastels: AppPastels.dark,
    week: WeekCellColors.dark,
  );

  /// 다크 모드면 그림자 대신 테두리를 그린다.
  bool get usesBorders => cardShadow.isEmpty;

  @override
  AppTokens copyWith({
    Color? background,
    Color? accent,
    Color? accentFill,
    Color? mute,
    Color? warn,
    Color? warnBg,
    Color? toast,
    Gradient? heroGradient,
    List<BoxShadow>? cardShadow,
    List<BoxShadow>? floatShadow,
    List<BoxShadow>? barShadow,
    List<BoxShadow>? glowShadow,
    Map<AppPastel, PastelStyle>? pastels,
    WeekCellColors? week,
  }) {
    return AppTokens(
      background: background ?? this.background,
      accent: accent ?? this.accent,
      accentFill: accentFill ?? this.accentFill,
      mute: mute ?? this.mute,
      warn: warn ?? this.warn,
      warnBg: warnBg ?? this.warnBg,
      toast: toast ?? this.toast,
      heroGradient: heroGradient ?? this.heroGradient,
      cardShadow: cardShadow ?? this.cardShadow,
      floatShadow: floatShadow ?? this.floatShadow,
      barShadow: barShadow ?? this.barShadow,
      glowShadow: glowShadow ?? this.glowShadow,
      pastels: pastels ?? this.pastels,
      week: week ?? this.week,
    );
  }

  @override
  AppTokens lerp(AppTokens? other, double t) {
    if (other == null) return this;
    final near = t < 0.5 ? this : other;
    return AppTokens(
      background: Color.lerp(background, other.background, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentFill: Color.lerp(accentFill, other.accentFill, t)!,
      mute: Color.lerp(mute, other.mute, t)!,
      warn: Color.lerp(warn, other.warn, t)!,
      warnBg: Color.lerp(warnBg, other.warnBg, t)!,
      toast: Color.lerp(toast, other.toast, t)!,
      heroGradient: Gradient.lerp(heroGradient, other.heroGradient, t)!,
      cardShadow: BoxShadow.lerpList(cardShadow, other.cardShadow, t)!,
      floatShadow: BoxShadow.lerpList(floatShadow, other.floatShadow, t)!,
      barShadow: BoxShadow.lerpList(barShadow, other.barShadow, t)!,
      glowShadow: BoxShadow.lerpList(glowShadow, other.glowShadow, t)!,
      pastels: near.pastels,
      week: near.week,
    );
  }
}

extension AppTokensContext on BuildContext {
  AppTokens get tokens => Theme.of(this).extension<AppTokens>()!;
}

/// 헤더 · 하단 탭바와 본문을 나누는 선 색 (시안 #dfe7e2 / 다크 구분선).
Color barLineColor(ColorScheme colors) => colors.brightness == Brightness.light
    ? const Color(0xFFDFE7E2)
    : colors.outline;

/// 입력칸 선 (시안 `.fld2` #cfdcd4).
Color fieldLineColor(ColorScheme colors) =>
    colors.brightness == Brightness.light
    ? AppColors.lightFieldLine
    : colors.outline;

/// 흰 면 버튼의 회녹색 선 (시안 `.dlg` 취소 #c9d6ce).
Color quietLineColor(ColorScheme colors) =>
    colors.brightness == Brightness.light
    ? AppColors.lightQuietLine
    : colors.outline;

/// 입력칸이 살짝 떠 보이는 그림자 (시안 `.fld2`, 라이트만).
List<BoxShadow> fieldShadow(ColorScheme colors) =>
    colors.brightness == Brightness.light
    ? [
        BoxShadow(
          color: AppColors.shadowGreen.withValues(alpha: 0.06),
          offset: const Offset(0, 2),
          blurRadius: 4,
        ),
        BoxShadow(
          color: AppColors.shadowGreen.withValues(alpha: 0.12),
          offset: const Offset(0, 6),
          blurRadius: 16,
        ),
      ]
    : const [];

/// 예문 · 설명처럼 본문보다 한 단계 옅은 글자 (시안 #555).
Color bodyInkColor(ColorScheme colors) => colors.brightness == Brightness.light
    ? AppColors.lightBodyInk
    : colors.onSurfaceVariant;
