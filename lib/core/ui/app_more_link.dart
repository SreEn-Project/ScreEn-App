import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/theme/app_tokens.dart';
import '../../app/theme/app_type.dart';
import 'pressable.dart';

/// 다른 화면으로 가는 작은 링크 (시안 `.more`): 글자 12 + 오른쪽 › 아이콘 14.
/// "전체 보기" · "복습하기" · "목표 설정" · "변경"에 같이 쓴다. 글자에 ›를 직접 넣지 않는다.
class AppMoreLink extends StatelessWidget {
  const AppMoreLink(
    this.label, {
    super.key,
    this.onTap,
    this.color,
    this.weight = FontWeight.w500,
    this.fontSize = AppType.caption,
    this.chevron = true,
    this.padding = const EdgeInsets.symmetric(vertical: AppTokens.space4),
  });

  final String label;

  /// 없으면 모양만 그린다 (줄 전체를 부모가 누르게 할 때).
  final VoidCallback? onTap;

  /// 기본은 primary.
  final Color? color;
  final FontWeight weight;
  final double fontSize;

  /// 이동이 아닌 동작("전체 삭제")은 › 없이 쓴다.
  final bool chevron;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ink = color ?? theme.colorScheme.primary;
    final content = Padding(
      padding: padding,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: fontSize,
              fontWeight: weight,
              color: ink,
            ),
          ),
          if (chevron) ...[
            const SizedBox(width: AppTokens.linkIconGap),
            Icon(
              LucideIcons.chevronRight,
              size: AppTokens.linkIconSize,
              color: ink,
            ),
          ],
        ],
      ),
    );
    if (onTap == null) return content;
    return Pressable(onTap: onTap, semanticLabel: label, child: content);
  }
}
