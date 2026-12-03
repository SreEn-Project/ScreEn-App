import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/theme/app_tokens.dart';
import '../../app/theme/app_type.dart';
import 'app_section.dart';
import 'pressable.dart';

/// 설정 줄 (시안 `.st`): 제목 15 · 600 + 설명 12, 오른쪽에 회색 값 13 + ›.
/// [trailing](스위치 등)을 주면 › 대신 그것을 보인다. 아이콘은 없다.
class AppSettingRow extends StatelessWidget {
  const AppSettingRow({
    super.key,
    required this.title,
    this.subtitle,
    this.value,
    this.trailing,
    this.onTap,
    this.enabled = true,
  });

  final String title;
  final String? subtitle;
  final String? value;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppTokens.rowHeight),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTokens.pagePadding,
          vertical: AppTokens.rowPaddingV,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title, style: rowTitleStyle(theme)),
                  if (subtitle != null) ...[
                    const SizedBox(height: 3),
                    Text(
                      subtitle!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: AppType.caption,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (value != null) ...[
              const SizedBox(width: AppTokens.space12),
              Text(
                value!,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontSize: AppType.body,
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
            if (trailing != null) ...[
              const SizedBox(width: AppTokens.space12),
              trailing!,
            ] else if (onTap != null) ...[
              const SizedBox(width: AppTokens.space8),
              Icon(
                LucideIcons.chevronRight,
                size: 16,
                color: context.tokens.mute,
              ),
            ],
          ],
        ),
      ),
    );

    final body = enabled ? row : Opacity(opacity: 0.45, child: row);
    if (onTap == null || !enabled) return body;
    return Pressable(onTap: onTap, scale: 1, child: body);
  }
}

/// 설정 줄 · 언어 줄의 제목 글자 (15 · 600).
TextStyle? rowTitleStyle(ThemeData theme) => theme.textTheme.titleMedium
    ?.copyWith(fontSize: AppType.title, fontWeight: FontWeight.w600);

/// 구역: 화면 끝까지 닿는 띠 제목 + 행 묶음 (시안 `.sbn` + `.gcard`). 구역 사이에 빈틈이 없다.
class AppRowSection extends StatelessWidget {
  const AppRowSection({
    super.key,
    required this.title,
    required this.children,
    this.count,
    this.trailing,
    this.onTitleTap,
    this.expanded = true,
  });

  final String title;

  /// 제목 옆 회색 개수 ("받은 언어 3개").
  final String? count;
  final Widget? trailing;
  final VoidCallback? onTitleTap;

  /// false면 띠만 보인다 (접힘).
  final bool expanded;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionBand(
          title,
          count: count,
          trailing: trailing,
          onTap: onTitleTap,
        ),
        if (expanded && children.isNotEmpty) AppTileGroup(children: children),
      ],
    );
  }
}
