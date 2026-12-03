import 'package:flutter/material.dart';

import '../../app/theme/app_tokens.dart';
import '../../app/theme/app_type.dart';
import 'pressable.dart';

/// [AppPillButton] 모양: soft 연한 초록, muted 회색(상태 표시), outline 흰 면 + 선, danger 위험 선.
enum AppPillKind { soft, muted, outline, danger }

/// 줄 오른쪽의 작은 버튼 (시안 `.pbtn`): 12 · 700, 모서리 10, 여백 6 · 12.
class AppPillButton extends StatelessWidget {
  const AppPillButton({
    super.key,
    required this.label,
    this.kind = AppPillKind.soft,
    this.onPressed,
  });

  final String label;
  final AppPillKind kind;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final (face, ink, line) = switch (kind) {
      AppPillKind.soft => (colors.primaryContainer, colors.primary, null),
      AppPillKind.muted => (
        colors.surfaceContainerHigh,
        colors.onSurfaceVariant,
        null,
      ),
      AppPillKind.outline => (
        colors.surface,
        colors.onSurfaceVariant,
        colors.surfaceContainerHighest,
      ),
      AppPillKind.danger => (
        colors.surface,
        colors.error,
        colors.error.withValues(alpha: 0.3),
      ),
    };
    final pill = Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: face,
        borderRadius: BorderRadius.circular(AppTokens.radiusChip),
        border: line == null ? null : Border.all(color: line),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelLarge?.copyWith(
          fontSize: AppType.caption,
          fontWeight: FontWeight.w700,
          color: ink,
        ),
      ),
    );
    if (onPressed == null) return pill;
    return Pressable(
      onTap: onPressed,
      scale: 0.95,
      semanticLabel: label,
      child: pill,
    );
  }
}
