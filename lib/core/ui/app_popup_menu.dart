import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../app/theme/app_tokens.dart';
import '../../app/theme/app_type.dart';

/// 정렬 · 필터처럼 항목 하나를 고르는 작은 팝업 메뉴. 흰 둥근 카드 + 그림자, 고른 항목에 체크.
/// 닫혀 있을 때는 [label] 알약(+ 아래 화살표)이 보인다. [active]면 강조 색.
class AppPopupMenu<T> extends StatelessWidget {
  const AppPopupMenu({
    super.key,
    this.icon,
    required this.label,
    required this.values,
    required this.selected,
    required this.itemLabel,
    required this.onSelected,
    this.active = false,
    this.pillMargin = const EdgeInsets.only(right: AppTokens.space12),
  });

  /// 없으면 테두리 알약 (시안 `.pill2`: 상단 바의 정렬 선택).
  final IconData? icon;
  final String label;
  final List<T> values;
  final T selected;
  final String Function(T) itemLabel;
  final ValueChanged<T> onSelected;

  /// 기본값이 아닌 조건이 걸려 있다 (필터가 켜진 상태 등).
  final bool active;

  /// 알약 바깥 여백. 기본은 상단 바 오른쪽 끝에 둘 때의 값.
  final EdgeInsets pillMargin;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return PopupMenuButton<T>(
      tooltip: label,
      position: PopupMenuPosition.under,
      offset: const Offset(0, 6),
      color: colors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 8,
      shadowColor: Colors.black26,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTokens.radiusInput),
        side: BorderSide(color: colors.outline),
      ),
      clipBehavior: Clip.antiAlias,
      onSelected: onSelected,
      itemBuilder: (context) => [
        for (final (i, v) in values.indexed) ...[
          if (i > 0)
            PopupMenuDivider(
              height: 1,
              color: colors.outlineVariant,
              indent: 12,
              endIndent: 12,
            ),
          PopupMenuItem<T>(
            value: v,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    itemLabel(v),
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: v == selected ? colors.primary : null,
                      fontWeight: v == selected ? FontWeight.w700 : null,
                    ),
                  ),
                ),
                if (v == selected)
                  Icon(Symbols.check_rounded, size: 20, color: colors.primary),
              ],
            ),
          ),
        ],
      ],
      child: icon == null ? _pill(theme) : _chip(theme),
    );
  }

  Widget _pill(ThemeData theme) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    margin: pillMargin,
    decoration: BoxDecoration(
      color: theme.colorScheme.surface,
      border: Border.all(color: theme.colorScheme.outline),
      borderRadius: BorderRadius.circular(AppTokens.radiusChip),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: theme.textTheme.labelLarge?.copyWith(
            fontSize: AppType.caption,
            fontWeight: FontWeight.w500,
            color: theme.colorScheme.onSurface,
          ),
        ),
        const SizedBox(width: AppTokens.space4),
        const Icon(Symbols.keyboard_arrow_down_rounded, size: 16),
      ],
    ),
  );

  Widget _chip(ThemeData theme) {
    final colors = theme.colorScheme;
    final color = active ? colors.onPrimaryContainer : colors.onSurfaceVariant;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
      decoration: ShapeDecoration(
        shape: const StadiumBorder(),
        color: active ? colors.primaryContainer : colors.surface,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: theme.textTheme.labelLarge?.copyWith(
              fontSize: AppType.body,
              color: color,
            ),
          ),
          Icon(Symbols.arrow_drop_down_rounded, size: 20, color: color),
        ],
      ),
    );
  }
}
