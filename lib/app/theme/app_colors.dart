import 'package:flutter/material.dart';

/// 색 토큰. 값의 근거와 용도는 docs/design.md 참고 (시안 "다크 모드 색 토큰" · "파스텔 색 지정").
/// 화면 코드에서는 이 파일을 직접 쓰지 말고 `Theme.of(context)` · `context.tokens`로 가져온다.
abstract final class AppColors {
  // --bg
  static const lightBackground = Color(0xFFFFFFFF);
  static const darkBackground = Color(0xFF121614);

  // --mute (흐린 글자)
  static const lightMute = Color(0xFFB5B5B5);
  static const darkMute = Color(0xFF667169);

  // --accent-fill (주요 버튼 · 선택 칸 면). 다크는 글자용 주색보다 한 단계 어둡다.
  static const lightAccentFill = Color(0xFF2F8A52);
  static const darkAccentFill = Color(0xFF3E9B5F);

  // --warn / --warn-bg
  static const lightWarn = Color(0xFFC4651A);
  static const darkWarn = Color(0xFFF2B27A);
  static const lightWarnBg = Color(0xFFFBE6D6);
  static const darkWarnBg = Color(0xFF3A2B1C);

  // 토스트: 어두운 면 + 흰 글자 (라이트 · 다크 공통 모양, 다크는 표면보다 밝게).
  static const lightToast = Color(0xFF2B312E);
  static const darkToast = Color(0xFF323B36);
  static const toastAction = Color(0xFF8FD9AD);
  static const toastSuccess = Color(0xFF3E9B5F);
  static const toastError = Color(0xFFD9776B);
  static const toastInfo = Color(0xFF5A9BD0);

  // 입력칸 · 확인창 취소 버튼의 선 (시안 `.fld2` · `.dlg`).
  static const lightBodyInk = Color(0xFF555555);
  static const lightFieldLine = Color(0xFFCFDCD4);
  static const lightQuietLine = Color(0xFFC9D6CE);

  // 플로팅 버튼 미리보기 (시안 `.pv`): 다른 앱 화면 · 버튼 면 · 버튼 아이콘 (라이트 · 다크 공통).
  static const hostScreen = Color(0xFF2B2F2D);
  static const floatingFill = Color(0xFFFFFFFF);
  static const floatingInk = Color(0xFF044B39);

  // 확인창 뒤 어둡게 덮는 막 rgba(15,31,26,.45).
  static const scrim = Color(0x730F1F1A);

  // 그림자 바탕색 (라이트 전용, 다크는 그림자 없이 선으로 층을 나눈다).
  static const shadowInk = Color(0xFF14281E); // rgb(20,40,30)
  static const shadowGreen = Color(0xFF1E3C2D); // rgb(30,60,45)

  static const light = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF2F8A52),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFE3F4E8),
    onPrimaryContainer: Color(0xFF1F6B3F),
    secondary: Color(0xFF757575),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFF4F7F5),
    onSecondaryContainer: Color(0xFF1C1C1C),
    tertiary: Color(0xFF3E9B5F),
    onTertiary: Color(0xFFFFFFFF),
    surface: Color(0xFFFFFFFF),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFF8FAF9),
    surfaceContainer: Color(0xFFF4F7F5),
    surfaceContainerHigh: Color(0xFFEEF2F0),
    surfaceContainerHighest: Color(0xFFE3EAE6),
    onSurface: Color(0xFF1C1C1C),
    onSurfaceVariant: Color(0xFF757575),
    outline: Color(0xFFE3E9E5),
    outlineVariant: Color(0xFFEEF1EF),
    shadow: Color(0xFF000000),
    error: Color(0xFFB0473F),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFBE6E3),
    onErrorContainer: Color(0xFFB0473F),
  );

  static const dark = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFF5CC486),
    onPrimary: Color(0xFF0E2418),
    primaryContainer: Color(0xFF1F3A2B),
    onPrimaryContainer: Color(0xFF5CC486),
    secondary: Color(0xFF9AA7A0),
    onSecondary: Color(0xFF121614),
    secondaryContainer: Color(0xFF242C28),
    onSecondaryContainer: Color(0xFFE8EEEA),
    tertiary: Color(0xFF3E9B5F),
    onTertiary: Color(0xFFFFFFFF),
    surface: Color(0xFF1B211E),
    surfaceContainerLowest: Color(0xFF121614),
    surfaceContainerLow: Color(0xFF171C1A),
    surfaceContainer: Color(0xFF242C28),
    surfaceContainerHigh: Color(0xFF2A322E),
    surfaceContainerHighest: Color(0xFF2F3A34),
    onSurface: Color(0xFFE8EEEA),
    onSurfaceVariant: Color(0xFF9AA7A0),
    outline: Color(0xFF2F3A34),
    outlineVariant: Color(0xFF262E2A),
    shadow: Color(0xFF000000),
    error: Color(0xFFF19A91),
    onError: Color(0xFF3A2220),
    errorContainer: Color(0xFF3A2220),
    onErrorContainer: Color(0xFFF19A91),
  );
}
