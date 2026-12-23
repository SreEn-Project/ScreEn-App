import 'package:flutter/material.dart';

import '../../app/theme/app_tokens.dart';
import '../../app/theme/app_type.dart';
import 'pressable.dart';

enum AppButtonVariant {
  /// 초록 면 + 흰 글자 (모서리 14, 높이 56). 화면의 주요 동작 하나에만.
  primary,

  /// 흰 면 + 1.5dp 초록 테두리, 글자 초록.
  secondary,

  /// 빨간 면 + 흰 글자. 되돌릴 수 없는 삭제 확인에만.
  danger,

  /// 흰 면 + 회녹색 선 + 빨간 글자 ("키 삭제" · "받기 취소").
  dangerOutline,

  /// 연한 회녹색 면 + 회색 글자. 확인창의 취소처럼 가벼운 동작.
  tonal,

  /// 연한 위험 면 + 위험 글자. "아직 몰라요"처럼 부정이지만 되돌릴 수 있는 선택.
  dangerTonal,

  /// 배경 없는 글자 버튼.
  text,
}

/// 앱 버튼 (D-015). Material 버튼 대신 쓴다. 모양은 시안 "구조와 모양 규칙".
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.leading,
    this.trailingIcon,
    this.expand = true,
    this.height = AppTokens.largeButtonHeight,
  }) : quietBorder = false,
       mutedLabel = false;

  const AppButton.secondary({
    super.key,
    required this.label,
    required this.onPressed,
    this.leading,
    this.trailingIcon,
    this.expand = true,
    this.height = AppTokens.largeButtonHeight,
    this.quietBorder = false,
    this.mutedLabel = false,
  }) : variant = AppButtonVariant.secondary;

  const AppButton.danger({
    super.key,
    required this.label,
    required this.onPressed,
    this.leading,
    this.trailingIcon,
    this.expand = true,
    this.height = AppTokens.largeButtonHeight,
  }) : variant = AppButtonVariant.danger,
       quietBorder = false,
       mutedLabel = false;

  const AppButton.dangerOutline({
    super.key,
    required this.label,
    required this.onPressed,
    this.leading,
    this.trailingIcon,
    this.expand = true,
    this.height = AppTokens.largeButtonHeight,
  }) : variant = AppButtonVariant.dangerOutline,
       quietBorder = false,
       mutedLabel = false;

  const AppButton.tonal({
    super.key,
    required this.label,
    required this.onPressed,
    this.leading,
    this.trailingIcon,
    this.expand = true,
    this.height = AppTokens.largeButtonHeight,
  }) : variant = AppButtonVariant.tonal,
       quietBorder = false,
       mutedLabel = false;

  const AppButton.dangerTonal({
    super.key,
    required this.label,
    required this.onPressed,
    this.leading,
    this.trailingIcon,
    this.expand = true,
    this.height = AppTokens.largeButtonHeight,
  }) : variant = AppButtonVariant.dangerTonal,
       quietBorder = false,
       mutedLabel = false;

  const AppButton.text({
    super.key,
    required this.label,
    required this.onPressed,
    this.leading,
    this.trailingIcon,
    this.expand = false,
    this.height = 40,
  }) : variant = AppButtonVariant.text,
       quietBorder = false,
       mutedLabel = false;

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;

  /// 글자 앞에 붙는 위젯 (아이콘, 상태 점 등).
  final Widget? leading;
  final IconData? trailingIcon;
  final bool expand;
  final double height;

  /// secondary의 테두리를 회색 1dp로 (시안 "단어장 상세"의 단어 추가).
  final bool quietBorder;

  /// secondary의 글자를 회색으로 (시트의 "취소").
  final bool mutedLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final tokens = context.tokens;
    final enabled = onPressed != null;

    final (Color? background, Color foreground) = switch (variant) {
      AppButtonVariant.primary => (
        enabled ? tokens.accentFill : colors.surfaceContainerHighest,
        enabled ? colors.onTertiary : tokens.mute,
      ),
      AppButtonVariant.secondary => (
        colors.surface,
        !enabled
            ? tokens.mute
            : mutedLabel
            ? colors.onSurfaceVariant
            : colors.primary,
      ),
      AppButtonVariant.danger => (
        enabled ? colors.error : colors.surfaceContainerHighest,
        enabled ? colors.onError : tokens.mute,
      ),
      AppButtonVariant.tonal => (
        colors.surfaceContainerHigh,
        enabled ? colors.onSurfaceVariant : tokens.mute,
      ),
      AppButtonVariant.dangerOutline => (
        colors.surface,
        enabled ? colors.error : tokens.mute,
      ),
      AppButtonVariant.dangerTonal => (
        colors.errorContainer,
        enabled ? colors.onErrorContainer : tokens.mute,
      ),
      AppButtonVariant.text => (null, enabled ? colors.primary : tokens.mute),
    };

    final content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (leading != null) ...[
          // 색을 정하지 않은 아이콘은 글자색을 따른다.
          IconTheme.merge(
            data: IconThemeData(color: foreground),
            child: leading!,
          ),
          const SizedBox(width: 10),
        ],
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelLarge?.copyWith(
              color: foreground,
              fontSize: AppType.title,
            ),
          ),
        ),
        if (trailingIcon != null) ...[
          const SizedBox(width: 8),
          Icon(trailingIcon, size: 20, color: foreground),
        ],
      ],
    );

    return Pressable(
      onTap: onPressed,
      semanticLabel: label,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: height,
        padding: EdgeInsets.symmetric(
          horizontal: variant == AppButtonVariant.text ? 12 : 20,
        ),
        decoration: ShapeDecoration(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              variant == AppButtonVariant.text
                  ? AppTokens.radiusS
                  : AppTokens.radiusButton,
            ),
            side:
                variant == AppButtonVariant.dangerOutline ||
                    variant == AppButtonVariant.secondary && quietBorder
                ? BorderSide(color: quietLineColor(colors), width: 1.5)
                : variant == AppButtonVariant.secondary
                ? BorderSide(
                    color: enabled ? colors.primary : colors.outline,
                    width: 1.5,
                  )
                : BorderSide.none,
          ),
          color: background,
        ),
        child: content,
      ),
    );
  }
}
