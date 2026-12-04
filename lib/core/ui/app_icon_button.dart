import 'package:flutter/material.dart';

import '../../app/theme/app_tokens.dart';
import 'pressable.dart';

/// 원형 아이콘 버튼.
/// [filled] false(기본): 흰 원 + 1dp 테두리. true: 초록 원 (재생 버튼 같은 강조용).
/// [soft] true: 연한 초록 원.
/// [plain] true: 배경 없이 아이콘만 (헤더의 닫기 · 뒤로가기).
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.filled = false,
    this.plain = false,
    this.soft = false,
    this.size = 48,
    this.iconSize,
    this.color,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool filled;
  final bool plain;

  /// 연한 초록 원 + 초록 아이콘 (시안 `.spk` · `.addb`).
  final bool soft;
  final double size;
  final double? iconSize;

  /// 아이콘 색을 따로 정할 때 (줄 끝의 흐린 ⋮ 등).
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final tokens = context.tokens;

    final Color? background = plain
        ? null
        : filled
        ? tokens.accentFill
        : soft
        ? colors.primaryContainer
        : colors.surface;
    final Color foreground = filled
        ? colors.onTertiary
        : plain
        ? colors.onSurface
        : colors.primary;

    return Tooltip(
      message: tooltip,
      child: Pressable(
        onTap: onPressed,
        scale: 0.92,
        semanticLabel: tooltip,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: background,
            border: plain || filled || soft
                ? null
                : Border.all(color: colors.outline),
          ),
          child: Icon(
            icon,
            size: iconSize ?? size * 0.46,
            color: color ?? foreground,
          ),
        ),
      ),
    );
  }
}
