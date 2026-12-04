import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../app/theme/app_type.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';

/// 그 해에서 기록이 있는 달(1~12).
typedef RecordedMonths = Future<Set<int>> Function(int year);

/// 달력 제목을 눌러 연 · 월을 빠르게 고르는 가운데 창.
/// 연도는 ‹ › 로 옮기고 달은 12칸에서 고른다. 확인하면 그 달 1일, 취소하면 null.
/// [enabled]가 false인 달은 누를 수 없고, [recorded]가 있으면 기록이 있는 달만 민트색,
/// 없는 달은 흐리게 보인다.
Future<DateTime?> showYearMonthPicker(
  BuildContext context, {
  required DateTime initial,
  bool Function(DateTime month)? enabled,
  RecordedMonths? recorded,
}) => showAppDialog<DateTime>(
  context,
  barrierLabel: AppLocalizations.of(context).vocabCancel,
  builder: (_) => _YearMonthDialog(
    initial: DateTime(initial.year, initial.month),
    enabled: enabled ?? (_) => true,
    recorded: recorded,
  ),
);

class _YearMonthDialog extends StatefulWidget {
  const _YearMonthDialog({
    required this.initial,
    required this.enabled,
    required this.recorded,
  });

  final DateTime initial;
  final bool Function(DateTime month) enabled;
  final RecordedMonths? recorded;

  @override
  State<_YearMonthDialog> createState() => _YearMonthDialogState();
}

class _YearMonthDialogState extends State<_YearMonthDialog> {
  late int _year = widget.initial.year;

  /// 고른 달. 처음 달이 고를 수 없는 달이면 이번 달.
  late DateTime _selected = widget.enabled(widget.initial)
      ? widget.initial
      : DateTime(DateTime.now().year, DateTime.now().month);

  final _records = <int, Future<Set<int>>>{};

  bool _hasMonth(int year) =>
      [for (var m = 1; m <= 12; m++) DateTime(year, m)].any(widget.enabled);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final locale = Localizations.localeOf(context).toString();

    Widget move(IconData icon, String tooltip, int delta) {
      final on = _hasMonth(_year + delta);
      return Pressable(
        onTap: on ? () => setState(() => _year += delta) : null,
        semanticLabel: tooltip,
        child: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: colors.surfaceContainer,
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            size: 18,
            color: on ? colors.onSurfaceVariant : colors.outlineVariant,
          ),
        ),
      );
    }

    final load = widget.recorded == null
        ? null
        : _records[_year] ??= widget.recorded!(_year);

    return AppDialogFrame(
      title: l10n.recordPickMonth,
      cancelLabel: l10n.vocabCancel,
      confirmLabel: l10n.settingsSheetConfirm,
      onCancel: () => Navigator.of(context).pop(),
      onConfirm: () => Navigator.of(context).pop(_selected),
      child: Column(
        children: [
          Row(
            children: [
              move(LucideIcons.chevronLeft, l10n.recordPrevYear, -1),
              Expanded(
                child: Text(
                  DateFormat.y(locale).format(DateTime(_year)),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontSize: AppType.title,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              move(LucideIcons.chevronRight, l10n.recordNextYear, 1),
            ],
          ),
          const SizedBox(height: AppTokens.space12),
          FutureBuilder<Set<int>>(
            key: ValueKey(_year),
            future: load,
            builder: (context, snapshot) => Column(
              children: [
                for (var row = 0; row < 3; row++) ...[
                  if (row > 0) const SizedBox(height: AppTokens.space8),
                  Row(
                    children: [
                      for (var i = 0; i < 4; i++) ...[
                        if (i > 0) const SizedBox(width: AppTokens.space8),
                        Expanded(child: _cell(row * 4 + i + 1, snapshot.data)),
                      ],
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _cell(int number, Set<int>? recorded) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final tokens = context.tokens;
    final mint = tokens.pastel(AppPastel.mint);
    final month = DateTime(_year, number);
    final on = widget.enabled(month);
    final selected = month == _selected;
    final hasRecord = recorded?.contains(number) ?? false;
    final empty = recorded != null && !hasRecord;
    final label = DateFormat.MMM(Localizations.localeOf(context).toString())
        .format(month);
    return Pressable(
      onTap: on ? () => setState(() => _selected = month) : null,
      semanticLabel: label,
      selected: selected,
      child: Container(
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppTokens.radiusButton),
          color: selected
              ? tokens.accentFill
              : !on
              ? null
              : hasRecord
              ? mint.solid
              : colors.surfaceContainer,
        ),
        child: Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            fontSize: AppType.bodyL,
            fontWeight: selected || hasRecord
                ? FontWeight.w800
                : FontWeight.w500,
            color: selected
                ? colors.surface
                : !on
                ? tokens.mute.withValues(alpha: 0.5)
                : hasRecord
                ? mint.text
                : empty
                ? tokens.mute
                : colors.onSurface,
          ),
        ),
      ),
    );
  }
}
