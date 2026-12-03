import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/study_goal.dart';
import '../../../../app/theme/app_type.dart';

extension GoalKindLabels on AppLocalizations {
  String goalName(GoalKind kind) => switch (kind) {
    GoalKind.memorized => goalMemorized,
    GoalKind.minutes => goalMinutes,
    GoalKind.sessions => goalSessions,
    GoalKind.custom => '',
  };

  String goalHint(GoalKind kind) => switch (kind) {
    GoalKind.memorized => goalMemorizedHint,
    GoalKind.minutes => goalMinutesHint,
    GoalKind.sessions => goalSessionsHint,
    GoalKind.custom => '',
  };

  String goalTarget(GoalKind kind, int n) => switch (kind) {
    GoalKind.memorized => goalTargetWords(n),
    GoalKind.minutes => goalTargetMinutes(n),
    GoalKind.sessions => goalTargetSessions(n),
    GoalKind.custom => '',
  };

  String goalValue(GoalKind kind, int value, int target) => switch (kind) {
    GoalKind.memorized => goalValueWords(value, target),
    GoalKind.minutes => goalValueMinutes(value, target),
    GoalKind.sessions => goalValueSessions(value, target),
    GoalKind.custom => '',
  };
}

/// 한 달 달력 (새 시안 "기록"): 날짜 원이 그 날 목표 달성률만큼 아래부터 채워진다.
/// 오늘은 초록 테두리, 고른 날은 초록 면, 그 날만의 목표가 있는 날은 아래 점.
class GoalCalendar extends StatelessWidget {
  const GoalCalendar({
    super.key,
    required this.month,
    required this.selected,
    required this.ratios,
    required this.dayGoalDates,
    required this.onSelect,
    required this.onMoveMonth,
  });

  final DateTime month;
  final DateTime selected;
  final Map<DateTime, double?> ratios;
  final Set<DateTime> dayGoalDates;
  final ValueChanged<DateTime> onSelect;
  final ValueChanged<int> onMoveMonth;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final tokens = context.tokens;
    final locale = Localizations.localeOf(context).toString();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final first = DateTime(month.year, month.month);
    final days = DateTime(month.year, month.month + 1, 0).day;
    // 일요일 시작.
    final lead = first.weekday % 7;
    final weekdays = [
      for (var i = 0; i < 7; i++)
        DateFormat.E(locale).format(DateTime(2023, 1, 1 + i)),
    ];

    // 시안 "기록" 달력 칸: 38×42 둥근 사각(12). 달성률만큼 아래에서 위로 차오르고(100%는 한 면),
    // 오늘은 테두리, 고른 날은 진한 초록 면 + 흰 글자, 그 날만의 목표가 있으면 아래 점.
    Widget cell(int dayNumber) {
      final date = DateTime(month.year, month.month, dayNumber);
      final ratio = (ratios[date] ?? 0).clamp(0.0, 1.0);
      final isToday = date == today;
      final isSelected = date == selected;
      final future = date.isAfter(today);
      final mint = tokens.pastel(AppPastel.mint);
      final fg = isSelected
          ? colors.onTertiary
          : future
          ? tokens.mute
          : ratio > 0
          ? mint.text
          : colors.onSurface;
      final radius = BorderRadius.circular(AppTokens.radiusS);
      Widget fill;
      if (isSelected) {
        fill = ColoredBox(color: tokens.accentFill);
      } else if (ratio >= 1) {
        fill = DecoratedBox(decoration: BoxDecoration(gradient: mint.surface));
      } else {
        fill = Align(
          alignment: Alignment.bottomCenter,
          child: FractionallySizedBox(
            heightFactor: ratio,
            widthFactor: 1,
            child: ColoredBox(color: mint.solid),
          ),
        );
      }
      return Pressable(
        onTap: () => onSelect(date),
        scale: 0.92,
        semanticLabel: DateFormat.MMMd(locale).format(date),
        child: SizedBox(
          height: 48,
          child: Center(
            child: Container(
              width: 38,
              height: 42,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                borderRadius: radius,
                color: colors.surfaceContainer,
                border: isToday && !isSelected
                    ? Border.all(color: tokens.accentFill, width: 2)
                    : null,
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  if (ratio > 0 || isSelected) Positioned.fill(child: fill),
                  Text(
                    '$dayNumber',
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontSize: AppType.body,
                      color: fg,
                      fontWeight: isToday || isSelected || ratio > 0
                          ? FontWeight.w700
                          : FontWeight.w400,
                    ),
                  ),
                  if (dayGoalDates.contains(date))
                    Positioned(
                      bottom: 5,
                      child: Container(
                        width: 4,
                        height: 4,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isSelected
                              ? colors.onTertiary
                              : tokens.accentFill,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final cells = <Widget>[
      for (var i = 0; i < lead; i++) const SizedBox.shrink(),
      for (var d = 1; d <= days; d++) cell(d),
    ];
    while (cells.length % 7 != 0) {
      cells.add(const SizedBox.shrink());
    }

    return AppCard.elevated(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      child: Column(
        children: [
          Row(
            children: [
              AppIconButton(
                icon: Symbols.chevron_left_rounded,
                tooltip: l10n.recordPrevMonth,
                size: 32,
                onPressed: () => onMoveMonth(-1),
              ),
              Expanded(
                child: Text(
                  DateFormat.yMMMM(locale).format(month),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontSize: AppType.title,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              AppIconButton(
                icon: Symbols.chevron_right_rounded,
                tooltip: l10n.recordNextMonth,
                size: 32,
                onPressed: () => onMoveMonth(1),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              for (final w in weekdays)
                Expanded(
                  child: Text(
                    w,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontSize: AppType.micro,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
            ],
          ),
          for (var r = 0; r < cells.length; r += 7)
            Row(
              children: [
                for (final c in cells.sublist(r, r + 7)) Expanded(child: c),
              ],
            ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.only(top: 10),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: colors.outlineVariant)),
            ),
            child: Row(
              children: [
                Text('0%', style: theme.textTheme.labelSmall),
                const SizedBox(width: 6),
                Container(
                  width: 36,
                  height: 5,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(3),
                    gradient: LinearGradient(
                      colors: [
                        colors.surfaceContainer,
                        tokens.pastel(AppPastel.mint).solid,
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Text('100%', style: theme.textTheme.labelSmall),
                const Spacer(),
                Text(l10n.recordLegend, style: theme.textTheme.labelSmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 한 줄: 자동 목표(이름 · 지금/목표 · 가는 막대 · 달성률) 또는 custom(체크 · 글 · 매일/이 날만).
class GoalProgressRow extends StatelessWidget {
  const GoalProgressRow({
    super.key,
    required this.item,
    this.onToggle,
    this.onRemove,
  });

  final GoalProgress item;
  final ValueChanged<bool>? onToggle;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final goal = item.goal;
    const padding = EdgeInsets.symmetric(
      horizontal: AppTokens.pagePadding,
      vertical: AppTokens.space12,
    );

    if (goal.isAuto) {
      return Padding(
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.goalName(goal.kind),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontSize: AppType.title,
                    ),
                  ),
                ),
                Text(
                  l10n.goalValue(goal.kind, item.value, goal.target),
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTokens.space8),
            AppProgressBar(value: item.ratio),
            const SizedBox(height: 6),
            Text(
              item.done
                  ? l10n.goalDone
                  : l10n.goalRatio((item.ratio * 100).round()),
              style: theme.textTheme.bodySmall?.copyWith(
                color: item.done ? colors.primary : null,
              ),
            ),
          ],
        ),
      );
    }

    return Pressable(
      onTap: onToggle == null ? null : () => onToggle!(!item.done),
      scale: 0.99,
      semanticLabel: goal.title,
      child: Padding(
        padding: padding.copyWith(right: AppTokens.space8),
        child: Row(
          children: [
            Icon(
              item.done
                  ? Symbols.check_circle_rounded
                  : Symbols.radio_button_unchecked_rounded,
              fill: item.done ? 1 : 0,
              color: item.done ? context.tokens.accentFill : colors.outline,
            ),
            const SizedBox(width: AppTokens.space12),
            Expanded(
              child: Text(
                goal.title ?? '',
                style: theme.textTheme.bodyMedium?.copyWith(
                  decoration: item.done ? TextDecoration.lineThrough : null,
                ),
              ),
            ),
            Text(
              goal.isDaily ? l10n.goalDaily : l10n.goalOnlyThisDay,
              style: theme.textTheme.bodySmall,
            ),
            if (onRemove != null)
              AppIconButton(
                icon: Symbols.close_rounded,
                tooltip: l10n.goalRemove,
                plain: true,
                size: 36,
                onPressed: onRemove,
              ),
          ],
        ),
      ),
    );
  }
}

/// "+ ○○ 추가" 줄 (초록 글자).
class GoalAddRow extends StatelessWidget {
  const GoalAddRow({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Pressable(
      onTap: onTap,
      semanticLabel: label,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTokens.pagePadding,
          vertical: AppTokens.space16,
        ),
        child: Row(
          children: [
            Icon(Symbols.add_rounded, size: 18, color: colors.primary),
            const SizedBox(width: 10),
            Text(
              label,
              style: theme.textTheme.labelLarge?.copyWith(
                color: colors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 목표치 고르기 시트 (새 시안 "학습 횟수" 등): −10 · − · 값 · + · +10, 취소 | 저장.
Future<int?> showGoalTargetSheet(
  BuildContext context, {
  required GoalKind kind,
  required int initial,
}) {
  return showModalBottomSheet<int>(
    context: context,
    useRootNavigator: true,
    useSafeArea: true,
    builder: (sheetContext) {
      // 시안 "학습 시간": 시 · 분 휠 (분은 5분 단위).
      if (kind == GoalKind.minutes) {
        return _TimeWheelSheet(initial: initial);
      }
      var value = initial;
      final step10 = kind != GoalKind.sessions;
      return StatefulBuilder(
        builder: (context, setState) {
          final l10n = AppLocalizations.of(context);
          final theme = Theme.of(context);
          void change(int d) =>
              setState(() => value = (value + d).clamp(1, 999));
          Widget stepper(String label, int d) => Pressable(
            onTap: () => change(d),
            semanticLabel: label,
            child: Container(
              width: label.length > 1 ? 52 : 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(AppTokens.radiusButton),
              ),
              child: Text(
                label,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.onPrimaryContainer,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          );
          return Padding(
            padding: const EdgeInsets.fromLTRB(
              AppTokens.pagePadding,
              0,
              AppTokens.pagePadding,
              AppTokens.pagePadding,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.goalName(kind),
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: AppTokens.space4),
                Text(
                  kind == GoalKind.memorized
                      ? l10n.goalTargetHintWords
                      : l10n.goalTargetHintCount,
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: AppTokens.space24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (step10) ...[
                      stepper('−10', -10),
                      const SizedBox(width: 10),
                    ],
                    stepper('−', -1),
                    SizedBox(
                      width: 110,
                      child: Text(
                        l10n.goalTarget(kind, value),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    stepper('+', 1),
                    if (step10) ...[
                      const SizedBox(width: 10),
                      stepper('+10', 10),
                    ],
                  ],
                ),
                const SizedBox(height: AppTokens.space24),
                Row(
                  children: [
                    Expanded(
                      child: AppButton.secondary(
                        label: l10n.vocabCancel,
                        height: 48,
                        onPressed: () => Navigator.of(sheetContext).pop(),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: AppButton(
                        label: l10n.vocabSave,
                        height: 48,
                        onPressed: () => Navigator.of(sheetContext).pop(value),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      );
    },
  );
}

/// custom 목표 글 입력 시트. 저장하면 글, 취소하면 null.
Future<String?> showGoalTitleSheet(
  BuildContext context, {
  required String title,
}) {
  return showModalBottomSheet<String>(
    context: context,
    useRootNavigator: true,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (_) => _GoalTitleSheet(title: title),
  );
}

class _GoalTitleSheet extends StatefulWidget {
  const _GoalTitleSheet({required this.title});

  final String title;

  @override
  State<_GoalTitleSheet> createState() => _GoalTitleSheetState();
}

class _GoalTitleSheetState extends State<_GoalTitleSheet> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    Navigator.of(context).pop(text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppTokens.pagePadding,
        0,
        AppTokens.pagePadding,
        AppTokens.pagePadding + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.title,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: AppTokens.space16),
          AppTextField(
            controller: _controller,
            hint: l10n.goalTitleHint,
            autofocus: true,
            maxLength: 40,
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: AppTokens.space16),
          AppButton(label: l10n.vocabSave, onPressed: _submit),
        ],
      ),
    );
  }
}

/// 학습 시간 목표 시트: 시간 · 분 휠 (시안 "학습 시간"). 저장하면 총 분.
class _TimeWheelSheet extends StatefulWidget {
  const _TimeWheelSheet({required this.initial});

  final int initial;

  @override
  State<_TimeWheelSheet> createState() => _TimeWheelSheetState();
}

class _TimeWheelSheetState extends State<_TimeWheelSheet> {
  static const _maxHours = 12;
  static const _step = 5;

  late int _hours = (widget.initial ~/ 60).clamp(0, _maxHours);
  late int _minutes = (widget.initial % 60) ~/ _step * _step;
  late final _hourController = FixedExtentScrollController(initialItem: _hours);
  late final _minuteController = FixedExtentScrollController(
    initialItem: _minutes ~/ _step,
  );

  @override
  void dispose() {
    _hourController.dispose();
    _minuteController.dispose();
    super.dispose();
  }

  Widget _wheel({
    required FixedExtentScrollController controller,
    required int count,
    required String Function(int) label,
    required ValueChanged<int> onChanged,
    required String unit,
  }) {
    final theme = Theme.of(context);
    return Expanded(
      child: SizedBox(
        height: 160,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              height: 40,
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(AppTokens.radiusButton),
              ),
            ),
            ListWheelScrollView.useDelegate(
              controller: controller,
              itemExtent: 40,
              diameterRatio: 2.2,
              perspective: 0.003,
              physics: const FixedExtentScrollPhysics(),
              onSelectedItemChanged: onChanged,
              childDelegate: ListWheelChildBuilderDelegate(
                childCount: count,
                builder: (context, i) => Center(
                  child: Text(
                    label(i),
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.only(right: AppTokens.space16),
                child: Text(unit, style: theme.textTheme.bodySmall),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    // 0시간 0분은 목표가 아니라서 최소 5분.
    final total = (_hours * 60 + _minutes).clamp(_step, 999);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppTokens.pagePadding,
        0,
        AppTokens.pagePadding,
        AppTokens.pagePadding,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.goalName(GoalKind.minutes),
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: AppTokens.space4),
          Text(l10n.goalTargetHintTime, style: theme.textTheme.bodySmall),
          const SizedBox(height: AppTokens.space16),
          Row(
            children: [
              _wheel(
                controller: _hourController,
                count: _maxHours + 1,
                label: (i) => '$i',
                onChanged: (i) => setState(() => _hours = i),
                unit: l10n.goalHourUnit,
              ),
              const SizedBox(width: AppTokens.space12),
              _wheel(
                controller: _minuteController,
                count: 60 ~/ _step,
                label: (i) => '${i * _step}',
                onChanged: (i) => setState(() => _minutes = i * _step),
                unit: l10n.goalMinuteUnit,
              ),
            ],
          ),
          const SizedBox(height: AppTokens.space8),
          Center(
            child: Text(
              l10n.goalTimeWheelHint,
              style: theme.textTheme.bodySmall,
            ),
          ),
          const SizedBox(height: AppTokens.space16),
          Row(
            children: [
              Expanded(
                child: AppButton.secondary(
                  label: l10n.vocabCancel,
                  height: 48,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppButton(
                  label: l10n.vocabSave,
                  height: 48,
                  onPressed: () => Navigator.of(context).pop(total),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
