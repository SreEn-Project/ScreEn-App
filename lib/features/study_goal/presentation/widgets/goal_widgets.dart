import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/study_goal.dart';
import '../../../../app/theme/app_type.dart';
import 'year_month_picker.dart';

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

  /// 목표 설정 · 시트의 이름 (오늘 기준으로 센다는 것을 드러낸다).
  String goalSettingName(GoalKind kind) =>
      kind == GoalKind.memorized ? goalMemorizedToday : goalName(kind);

  String goalRemain(GoalKind kind, int n) => switch (kind) {
    GoalKind.memorized => goalRemainWords(n),
    GoalKind.minutes => goalRemainMinutes(n),
    GoalKind.sessions => goalRemainSessions(n),
    GoalKind.custom => '',
  };
}

/// 기록 탭의 한 달 달력 (시안 "History" `.cal`): 38×42 둥근 사각이 그 날 목표 달성률만큼
/// 아래부터 차오른다. 고른 날은 테두리 + 진한 면, 그 날만의 목표가 있으면 아래 점.
/// 홈의 "주 고르기" 시트도 같은 달력을 쓴다: [highlighted]로 한 주를 함께 고르고,
/// [enabled]로 고를 수 있는 날을 정한다.
class GoalCalendar extends StatelessWidget {
  const GoalCalendar({
    super.key,
    required this.month,
    required this.selected,
    required this.ratios,
    required this.dayGoalDates,
    required this.onSelect,
    required this.onMoveMonth,
    this.highlighted = const {},
    this.enabled,
    this.firstWeekday = DateTime.sunday,
    this.monthEnabled,
    this.recordedMonths,
  });

  /// 연 · 월 고르기에서 고를 수 있는 달. null이면 이번 달까지.
  final bool Function(DateTime month)? monthEnabled;

  /// 연 · 월 고르기에서 기록이 있는 달 (없는 달은 흐리게).
  final RecordedMonths? recordedMonths;

  final DateTime month;
  final DateTime selected;
  final Map<DateTime, double?> ratios;
  final Set<DateTime> dayGoalDates;
  final ValueChanged<DateTime> onSelect;
  final ValueChanged<int> onMoveMonth;

  /// [selected]와 같은 모양으로 함께 칠할 날들.
  final Set<DateTime> highlighted;

  /// 누를 수 있는 날. null이면 모두. 누를 수 없는 날은 흐린 글자.
  final bool Function(DateTime)? enabled;

  /// 한 주의 첫 요일 ([DateTime.sunday] 또는 [DateTime.monday]).
  final int firstWeekday;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final tokens = context.tokens;
    final mint = tokens.pastel(AppPastel.mint);

    Widget cell(DateTime date) {
      final ratio = (ratios[date] ?? 0).clamp(0.0, 1.0);
      final isSelected = date == selected || highlighted.contains(date);
      final on = enabled?.call(date) ?? true;
      final fill = isSelected
          ? Color.alphaBlend(
              colors.tertiary.withValues(alpha: 0.22),
              mint.solid,
            )
          : mint.solid;
      return Container(
        width: 38,
        height: 42,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppTokens.radiusS),
          color: ratio > 0 || isSelected ? colors.surfaceContainer : null,
        ),
        foregroundDecoration: isSelected
            ? BoxDecoration(
                borderRadius: BorderRadius.circular(AppTokens.radiusS),
                border: Border.all(
                  color: colors.tertiary.withValues(alpha: 0.6),
                  width: 2,
                ),
              )
            : null,
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (ratio > 0)
              Positioned.fill(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: FractionallySizedBox(
                    heightFactor: ratio,
                    widthFactor: 1,
                    child: ColoredBox(color: fill),
                  ),
                ),
              ),
            Text(
              '${date.day}',
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: AppType.body,
                color: ratio > 0 || isSelected
                    ? mint.text
                    : on
                    ? colors.onSurface
                    : tokens.mute,
                fontWeight: isSelected
                    ? FontWeight.w800
                    : ratio > 0
                    ? FontWeight.w700
                    : FontWeight.w400,
              ),
            ),
            if (dayGoalDates.contains(date))
              Positioned(bottom: 4, child: _Dot(color: colors.tertiary)),
          ],
        ),
      );
    }

    final legend = theme.textTheme.labelSmall?.copyWith(
      fontSize: AppType.micro,
      color: colors.onSurfaceVariant,
    );
    Widget legendDot(Color color) => Container(
      width: 10,
      height: 10,
      margin: const EdgeInsets.only(right: 4),
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );

    return _CalendarCard(
      month: month,
      cellHeight: 48,
      onSelect: onSelect,
      onMoveMonth: onMoveMonth,
      cell: cell,
      enabled: enabled,
      firstWeekday: firstWeekday,
      monthEnabled: monthEnabled ?? _untilThisMonth,
      recordedMonths: recordedMonths,
      footer: Container(
        margin: const EdgeInsets.only(top: 10),
        padding: const EdgeInsets.only(top: 10),
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: colors.outlineVariant)),
        ),
        child: Row(
          children: [
            legendDot(colors.surfaceContainerHigh),
            Text('0%', style: legend),
            const SizedBox(width: 6),
            Container(
              width: 36,
              height: 5,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(3),
                gradient: LinearGradient(
                  colors: [colors.surfaceContainerHigh, mint.solid],
                ),
              ),
            ),
            const SizedBox(width: 6),
            legendDot(mint.solid),
            Text('100%', style: legend),
            const SizedBox(width: AppTokens.space8),
            Expanded(
              child: Text(
                l10n.recordLegend,
                textAlign: TextAlign.end,
                style: legend,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 목표 설정의 달력 (시안 "StudyGoal"): 지난 날은 흐리게, 오늘은 고리, 고른 날은 초록 원,
/// 그 날만의 목표가 있는 날은 아래 점. 지난 날에는 목표를 더할 수 없어 누를 수 없다.
class GoalPickCalendar extends StatelessWidget {
  const GoalPickCalendar({
    super.key,
    required this.month,
    required this.selected,
    required this.dayGoalDates,
    required this.onSelect,
    required this.onMoveMonth,
  });

  final DateTime month;
  final DateTime selected;
  final Set<DateTime> dayGoalDates;
  final ValueChanged<DateTime> onSelect;
  final ValueChanged<int> onMoveMonth;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final tokens = context.tokens;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    Widget cell(DateTime date) {
      final isSelected = date == selected;
      final past = date.isBefore(today);
      return Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isSelected ? tokens.accentFill : null,
          border: date == today && !isSelected
              ? Border.all(color: colors.tertiary, width: 1.5)
              : null,
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Text(
              '${date.day}',
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: AppType.body,
                color: isSelected
                    ? colors.onTertiary
                    : past
                    ? tokens.mute
                    : colors.onSurface,
                fontWeight: isSelected
                    ? FontWeight.w800
                    : date == today
                    ? FontWeight.w700
                    : FontWeight.w400,
              ),
            ),
            if (dayGoalDates.contains(date))
              Positioned(
                bottom: 3,
                child: _Dot(
                  color: isSelected ? colors.onTertiary : colors.tertiary,
                ),
              ),
          ],
        ),
      );
    }

    return _CalendarCard(
      month: month,
      cellHeight: 36,
      onSelect: onSelect,
      onMoveMonth: onMoveMonth,
      cell: cell,
      enabled: (date) => !date.isBefore(today),
      // 목표는 오늘부터 더하므로 지난 달만 막는다.
      monthEnabled: (m) => !m.isBefore(DateTime(today.year, today.month)),
    );
  }
}

bool _untilThisMonth(DateTime month) => !month.isAfter(DateTime.now());

class _Dot extends StatelessWidget {
  const _Dot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 4,
    height: 4,
    decoration: BoxDecoration(shape: BoxShape.circle, color: color),
  );
}

/// 달력 카드 틀: 달 이동 줄 + 요일 + 날짜 칸.
class _CalendarCard extends StatelessWidget {
  const _CalendarCard({
    required this.month,
    required this.cellHeight,
    required this.cell,
    required this.onSelect,
    required this.onMoveMonth,
    this.enabled,
    this.footer,
    this.firstWeekday = DateTime.sunday,
    required this.monthEnabled,
    this.recordedMonths,
  });

  final bool Function(DateTime month) monthEnabled;
  final RecordedMonths? recordedMonths;

  final DateTime month;
  final double cellHeight;
  final Widget Function(DateTime) cell;
  final ValueChanged<DateTime> onSelect;
  final ValueChanged<int> onMoveMonth;
  final bool Function(DateTime)? enabled;
  final Widget? footer;
  final int firstWeekday;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final locale = Localizations.localeOf(context).toString();
    final days = DateTime(month.year, month.month + 1, 0).day;
    final lead = (DateTime(month.year, month.month).weekday - firstWeekday) % 7;
    final dates = <DateTime?>[
      for (var i = 0; i < lead; i++) null,
      for (var d = 1; d <= days; d++) DateTime(month.year, month.month, d),
    ];
    while (dates.length % 7 != 0) {
      dates.add(null);
    }

    Widget move(IconData icon, String tooltip, int delta) => Pressable(
      onTap: () => onMoveMonth(delta),
      semanticLabel: tooltip,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: colors.surfaceContainer,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 18, color: colors.onSurfaceVariant),
      ),
    );

    Widget day(DateTime? date) {
      if (date == null) return SizedBox(height: cellHeight);
      final on = enabled?.call(date) ?? true;
      return Pressable(
        onTap: on ? () => onSelect(date) : null,
        scale: 0.92,
        semanticLabel: DateFormat.MMMd(locale).format(date),
        child: SizedBox(
          height: cellHeight,
          child: Center(child: cell(date)),
        ),
      );
    }

    final title = DateFormat.yMMMM(locale).format(month);
    Future<void> pickMonth() async {
      final picked = await showYearMonthPicker(
        context,
        initial: month,
        enabled: monthEnabled,
        recorded: recordedMonths,
      );
      if (picked == null) return;
      final delta =
          (picked.year - month.year) * 12 + picked.month - month.month;
      if (delta != 0) onMoveMonth(delta);
    }

    return AppCard.elevated(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      child: Column(
        children: [
          Row(
            children: [
              move(LucideIcons.chevronLeft, l10n.recordPrevMonth, -1),
              Expanded(
                child: Center(
                  child: Pressable(
                    onTap: pickMonth,
                    semanticLabel: '$title, ${l10n.recordPickMonth}',
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppTokens.space8,
                        vertical: AppTokens.space4,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            title,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontSize: AppType.title,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: AppTokens.linkIconGap),
                          Icon(
                            LucideIcons.chevronDown,
                            size: AppTokens.linkIconSize,
                            color: colors.onSurfaceVariant,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              move(LucideIcons.chevronRight, l10n.recordNextMonth, 1),
            ],
          ),
          const SizedBox(height: AppTokens.space8),
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: Text(
                    // 2023-01-01은 일요일.
                    DateFormat.E(locale)
                        .format(DateTime(2023, 1, 1 + (firstWeekday + i) % 7)),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontSize: AppType.micro,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 2),
          for (var r = 0; r < dates.length; r += 7)
            Row(
              children: [
                for (final d in dates.sublist(r, r + 7))
                  Expanded(child: day(d)),
              ],
            ),
          ?footer,
        ],
      ),
    );
  }
}

/// 목표 한 줄 (시안 `.gr`): 자동 목표(이름 · 지금/목표 · 막대 · 달성률) 또는
/// 직접 체크(동그라미 · 글 · 매일/이 날만 표시).
class GoalProgressRow extends StatelessWidget {
  const GoalProgressRow({super.key, required this.item, this.onToggle});

  final GoalProgress item;
  final ValueChanged<bool>? onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final goal = item.goal;
    const padding = EdgeInsets.fromLTRB(
      AppTokens.pagePadding,
      AppTokens.space12,
      AppTokens.pagePadding,
      14,
    );
    final name = theme.textTheme.titleMedium?.copyWith(
      fontSize: AppType.title,
      fontWeight: FontWeight.w700,
    );

    if (goal.isAuto) {
      final full = l10n.goalValue(goal.kind, item.value, goal.target);
      final head = '${item.value}';
      final left = goal.target - item.value;
      return Padding(
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(child: Text(l10n.goalName(goal.kind), style: name)),
                Text.rich(
                  TextSpan(
                    text: head,
                    children: [
                      TextSpan(
                        text: full.substring(head.length),
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: AppType.caption,
                        ),
                      ),
                    ],
                  ),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontSize: AppType.appBar,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            AppProgressBar(value: item.ratio, height: 8),
            const SizedBox(height: 6),
            Text(
              item.done
                  ? l10n.goalDone
                  : '${l10n.goalRatio((item.ratio * 100).round())} · '
                        '${l10n.goalRemain(goal.kind, left)}',
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: AppType.caption,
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
        padding: padding.copyWith(top: 14),
        child: Row(
          children: [
            AppRadioDot(selected: item.done),
            const SizedBox(width: AppTokens.space12),
            Expanded(
              child: Text(
                goal.title ?? '',
                style: name?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: item.done ? colors.onSurfaceVariant : null,
                  decoration: item.done ? TextDecoration.lineThrough : null,
                ),
              ),
            ),
            const SizedBox(width: AppTokens.space8),
            AppTag(
              label: goal.isDaily ? l10n.goalDaily : l10n.goalOnlyThisDay,
              muted: !goal.isDaily,
            ),
          ],
        ),
      ),
    );
  }
}

/// 목표 설정의 직접 체크 목표 줄: 글 + 지우기(×).
class GoalTitleRow extends StatelessWidget {
  const GoalTitleRow({super.key, required this.title, required this.onRemove});

  final String title;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 54),
      child: Padding(
        padding: const EdgeInsets.only(
          left: AppTokens.pagePadding,
          right: AppTokens.space8,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontSize: AppType.title,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            AppIconButton(
              icon: LucideIcons.x,
              tooltip: AppLocalizations.of(context).goalRemove,
              plain: true,
              size: 44,
              iconSize: 18,
              color: context.tokens.mute,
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
      child: Container(
        constraints: const BoxConstraints(minHeight: 54),
        padding: const EdgeInsets.symmetric(
          horizontal: AppTokens.pagePadding,
          vertical: 14,
        ),
        child: Row(
          children: [
            Icon(LucideIcons.plus, size: 20, color: colors.primary),
            const SizedBox(width: 10),
            Text(
              label,
              style: theme.textTheme.titleMedium?.copyWith(
                fontSize: AppType.title,
                fontWeight: FontWeight.w600,
                color: colors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 목표 시트의 아래 버튼 두 개 (취소 | 저장 · 추가), 48.
class _SheetButtons extends StatelessWidget {
  const _SheetButtons({required this.confirmLabel, required this.onConfirm});

  final String confirmLabel;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppTokens.pagePadding,
      22,
      AppTokens.pagePadding,
      AppTokens.pagePadding,
    ),
    child: Row(
      children: [
        Expanded(
          child: AppButton.secondary(
            label: AppLocalizations.of(context).vocabCancel,
            height: 48,
            quietBorder: true,
            mutedLabel: true,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: AppButton(
            label: confirmLabel,
            height: 48,
            onPressed: onConfirm,
          ),
        ),
      ],
    ),
  );
}

/// 목표치 고르기 시트 (시안 "GoalAuto" · "GoalCount"): (−10) − 값 + (+10), 취소 | 저장.
Future<int?> showGoalTargetSheet(
  BuildContext context, {
  required GoalKind kind,
  required int initial,
}) {
  return showModalBottomSheet<int>(
    context: context,
    useRootNavigator: true,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (_) => kind == GoalKind.minutes
        // 시안 "GoalTime": 시 · 분 휠 (분은 5분 단위).
        ? _TimeWheelSheet(initial: initial)
        : _CountSheet(kind: kind, initial: initial),
  );
}

class _CountSheet extends StatefulWidget {
  const _CountSheet({required this.kind, required this.initial});

  final GoalKind kind;
  final int initial;

  @override
  State<_CountSheet> createState() => _CountSheetState();
}

class _CountSheetState extends State<_CountSheet> {
  late int _value = widget.initial;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final words = widget.kind == GoalKind.memorized;
    final full = l10n.goalTarget(widget.kind, _value);

    Widget stepper(String label, int d) {
      final big = label.length == 1;
      return Pressable(
        onTap: () => setState(() => _value = (_value + d).clamp(1, 999)),
        semanticLabel: label,
        child: Container(
          width: big ? 44 : 52,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: big ? colors.surfaceContainerHigh : colors.primaryContainer,
            borderRadius: BorderRadius.circular(AppTokens.radiusButton),
          ),
          child: Text(
            label,
            style: theme.textTheme.titleMedium?.copyWith(
              fontSize: big ? AppType.h1 : AppType.bodyL,
              height: 1.1,
              color: colors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      );
    }

    final gap = SizedBox(width: words ? 10 : 22);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSheetTitle(
          l10n.goalSettingName(widget.kind),
          hint: words ? l10n.goalTargetHintWords : l10n.goalTargetHintCount,
        ),
        const SizedBox(height: AppTokens.space12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (words) ...[stepper('−10', -10), gap],
            stepper('−', -1),
            gap,
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 84),
              child: Text.rich(
                TextSpan(
                  text: '$_value',
                  children: [
                    TextSpan(
                      text: full.substring('$_value'.length),
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: AppType.titleL,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineLarge?.copyWith(
                  fontSize: AppType.score,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            gap,
            stepper('+', 1),
            if (words) ...[gap, stepper('+10', 10)],
          ],
        ),
        _SheetButtons(
          confirmLabel: l10n.vocabSave,
          onConfirm: () => Navigator.of(context).pop(_value),
        ),
      ],
    );
  }
}

/// 직접 체크 목표 글 입력 시트 (시안 "GoalWord"). 추가하면 글, 취소하면 null.
Future<String?> showGoalTitleSheet(
  BuildContext context, {
  required String hint,
}) {
  return showModalBottomSheet<String>(
    context: context,
    useRootNavigator: true,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (_) => _GoalTitleSheet(hint: hint),
  );
}

class _GoalTitleSheet extends StatefulWidget {
  const _GoalTitleSheet({required this.hint});

  final String hint;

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
    return SingleChildScrollView(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSheetTitle(l10n.goalAddTitle, hint: widget.hint),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTokens.pagePadding,
            ),
            child: AppTextField(
              controller: _controller,
              hint: l10n.goalTitleHint,
              autofocus: true,
              highlighted: true,
              maxLength: 40,
              onSubmitted: (_) => _submit(),
            ),
          ),
          _SheetButtons(confirmLabel: l10n.goalAdd, onConfirm: _submit),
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
    required int selected,
    required String Function(int) label,
    required ValueChanged<int> onChanged,
    required String unit,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Expanded(
      child: ListWheelScrollView.useDelegate(
        controller: controller,
        itemExtent: 44,
        diameterRatio: 100,
        physics: const FixedExtentScrollPhysics(),
        onSelectedItemChanged: onChanged,
        childDelegate: ListWheelChildBuilderDelegate(
          childCount: count,
          builder: (context, i) {
            final distance = (i - selected).abs();
            final color = distance == 0
                ? colors.onSurface
                : distance == 1
                ? colors.onSurfaceVariant
                : context.tokens.mute;
            return Center(
              child: Text.rich(
                TextSpan(
                  text: label(i),
                  children: [
                    TextSpan(
                      text: ' $unit',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontSize: AppType.bodyL,
                        fontWeight: FontWeight.w700,
                        color: color,
                      ),
                    ),
                  ],
                ),
                style: theme.textTheme.titleLarge?.copyWith(
                  fontSize: distance == 0
                      ? AppType.display
                      : distance == 1
                      ? AppType.heading
                      : AppType.tile,
                  height: 1.2,
                  fontWeight: distance == 0 ? FontWeight.w800 : FontWeight.w500,
                  color: color,
                ),
              ),
            );
          },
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
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSheetTitle(
          l10n.goalName(GoalKind.minutes),
          hint: l10n.goalTargetHintTime,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: SizedBox(
            height: 220,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  height: 44,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(AppTokens.radiusS),
                  ),
                ),
                Row(
                  children: [
                    _wheel(
                      controller: _hourController,
                      count: _maxHours + 1,
                      selected: _hours,
                      label: (i) => '$i',
                      onChanged: (i) => setState(() => _hours = i),
                      unit: l10n.goalHourUnit,
                    ),
                    const SizedBox(width: AppTokens.space8),
                    _wheel(
                      controller: _minuteController,
                      count: 60 ~/ _step,
                      selected: _minutes ~/ _step,
                      label: (i) => '${i * _step}',
                      onChanged: (i) => setState(() => _minutes = i * _step),
                      unit: l10n.goalMinuteUnit,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppTokens.space8),
        Center(
          child: Text(
            l10n.goalTimeWheelHint,
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: AppType.caption,
            ),
          ),
        ),
        _SheetButtons(
          confirmLabel: l10n.vocabSave,
          onConfirm: () => Navigator.of(context).pop(total),
        ),
      ],
    );
  }
}
