import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_tokens.dart';
import 'app_type.dart';

/// 흰 바탕 + 초록 주색 + 파스텔 면 테마 (docs/design.md, 새 시안).
/// 화면은 `lib/core/ui/` 자체 컴포넌트로 그린다 (D-015). 여기 Material 컴포넌트 테마는
/// 라이선스 화면 · 대화상자처럼 Flutter 기본 위젯이 뜨는 곳을 팔레트에 맞추는 용도다.
abstract final class AppTheme {
  static ThemeData get light => _build(AppColors.light, AppTokens.light);
  static ThemeData get dark => _build(AppColors.dark, AppTokens.dark);

  static ThemeData _build(ColorScheme colors, AppTokens tokens) {
    const pill = StadiumBorder();
    final rounded = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppTokens.radiusButton),
    );
    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppTokens.radiusInput),
      borderSide: BorderSide(color: colors.outline),
    );
    // 컴포넌트 글자 스타일은 textTheme에서 파생해 글꼴 설정을 물려받게 한다.
    final textTheme = _noTracking(
      ThemeData(
        useMaterial3: true,
        brightness: colors.brightness,
      ).textTheme.merge(_textTheme(colors)),
    );
    final buttonText = textTheme.labelLarge!.copyWith(fontSize: AppType.titleL);

    return ThemeData(
      useMaterial3: true,
      colorScheme: colors,
      scaffoldBackgroundColor: tokens.background,
      extensions: [tokens],
      // 물결(ripple) 대신 자체 컴포넌트의 눌림 효과(Pressable)를 쓴다.
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: tokens.background,
        foregroundColor: colors.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge!.copyWith(
          fontSize: AppType.heading,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        color: colors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.surfaceContainer,
        elevation: 0,
        showDragHandle: true,
        modalBarrierColor: AppColors.scrim,
        dragHandleColor: colors.surfaceContainerHighest,
        dragHandleSize: const Size(36, 4),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppTokens.radiusBottomSheet),
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, AppTokens.largeButtonHeight),
          padding: const EdgeInsets.symmetric(horizontal: 28),
          shape: rounded,
          backgroundColor: tokens.accentFill,
          foregroundColor: colors.onTertiary,
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, AppTokens.largeButtonHeight),
          padding: const EdgeInsets.symmetric(horizontal: 28),
          shape: rounded,
          side: BorderSide(color: colors.primary, width: 1.5),
          foregroundColor: colors.primary,
          textStyle: buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          shape: pill,
          textStyle: textTheme.labelLarge,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusS),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusChip),
        ),
        side: BorderSide.none,
        backgroundColor: colors.surface,
        selectedColor: colors.primaryContainer,
        labelStyle: textTheme.bodyMedium!.copyWith(fontSize: AppType.bodyL),
        secondaryLabelStyle: textTheme.labelLarge!.copyWith(
          fontSize: AppType.bodyL,
          color: colors.onPrimaryContainer,
        ),
        showCheckmark: false,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: colors.onSurface),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: colors.onSurfaceVariant,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppTokens.pagePadding,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: colors.outline,
        thickness: 1,
        space: 1,
      ),
      switchTheme: SwitchThemeData(
        trackOutlineColor: WidgetStatePropertyAll(colors.outline),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surface,
        border: inputBorder,
        enabledBorder: inputBorder,
      ),
    );
  }

  /// 시안은 자간을 주지 않는다: Material 기본 자간(0.1~0.5)을 모두 0으로 둔다.
  static TextTheme _noTracking(TextTheme t) {
    TextStyle? flat(TextStyle? s) => s?.copyWith(letterSpacing: 0);
    return t.copyWith(
      displayLarge: flat(t.displayLarge),
      displayMedium: flat(t.displayMedium),
      displaySmall: flat(t.displaySmall),
      headlineLarge: flat(t.headlineLarge),
      headlineMedium: flat(t.headlineMedium),
      headlineSmall: flat(t.headlineSmall),
      titleLarge: flat(t.titleLarge),
      titleMedium: flat(t.titleMedium),
      titleSmall: flat(t.titleSmall),
      bodyLarge: flat(t.bodyLarge),
      bodyMedium: flat(t.bodyMedium),
      bodySmall: flat(t.bodySmall),
      labelLarge: flat(t.labelLarge),
      labelMedium: flat(t.labelMedium),
      labelSmall: flat(t.labelSmall),
    );
  }

  static TextTheme _textTheme(ColorScheme colors) {
    return TextTheme(
      headlineLarge: TextStyle(
        fontSize: AppType.headline,
        height: 1.25,
        fontWeight: FontWeight.w700,
        color: colors.onSurface,
      ),
      headlineSmall: TextStyle(
        fontSize: AppType.h1,
        height: 1.3,
        fontWeight: FontWeight.w700,
        color: colors.onSurface,
      ),
      titleLarge: TextStyle(
        fontSize: AppType.tile,
        fontWeight: FontWeight.w600,
        color: colors.onSurface,
      ),
      titleMedium: TextStyle(
        fontSize: AppType.titleL,
        fontWeight: FontWeight.w600,
        color: colors.onSurface,
      ),
      bodyLarge: TextStyle(
        fontSize: AppType.title,
        height: 1.5,
        color: colors.onSurface,
      ),
      bodyMedium: TextStyle(
        fontSize: AppType.title,
        height: 1.5,
        color: colors.onSurface,
      ),
      bodySmall: TextStyle(
        fontSize: AppType.body,
        color: colors.onSurfaceVariant,
      ),
      labelLarge: TextStyle(
        fontSize: AppType.title,
        fontWeight: FontWeight.w600,
        color: colors.onSurface,
      ),
    );
  }
}
