import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../app/theme/app_type.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../study_goal/presentation/widgets/goal_widgets.dart';
import '../../../study_log/domain/entities/study_streak.dart';

/// 홈에서 넘겨 볼 수 있는 주 수.
const homeWeeks = 8;

/// 홈 주간 칸 (시안 "홈" `.cells` + `.weekhd`): 월요일부터 한 주 7칸, 옆으로 넘기면 이전 주.
/// 칸은 그날의 목표 달성률만큼 아래부터 채운다 (목표가 없던 날은 학습했으면 가득).
/// 아래 줄: ‹ 이전 주 · 날짜 범위(눌러서 달력에서 주 고르기) · 다음 주 ›.
class WeekStrip extends StatefulWidget {
  const WeekStrip({super.key, required this.streak, required this.ratios});

  final StudyStreak streak;
  final Map<DateTime, double?> ratios;

  @override
  State<WeekStrip> createState() => _WeekStripState();
}

class _WeekStripState extends State<WeekStrip> {
  final _controller = PageController();

  /// 0이 이번 주, 클수록 옛날.
  int _week = 0;

  static const double _height = 58;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _go(int week) {
    if (week < 0 || week >= homeWeeks) return;
    _controller.animateToPage(
      week,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
    );
  }

  /// [week]주 전의 월요일부터 [day]일 뒤.
  static DateTime _date(DateTime today, int week, int day) => DateTime(
    today.year,
    today.month,
    today.day - (today.weekday - 1) - week * 7 + day,
  );

  String _range(BuildContext context, DateTime today, int week) {
    final format = DateFormat.MMMd(Localizations.localeOf(context).toString());
    return AppLocalizations.of(context).homeWeekRange(
      format.format(_date(today, week, 0)),
      format.format(_date(today, week, 6)),
    );
  }

  /// [date]가 속한 주가 몇 주 전인지. DST와 무관하게 달력 날짜 차이로 센다.
  static int _weeksBack(DateTime today, DateTime date) {
    DateTime utc(DateTime d) => DateTime.utc(d.year, d.month, d.day);
    return utc(_date(today, 0, 0)).difference(utc(_date(date, 0, 0))).inDays ~/
        7;
  }

  /// 지난 날 칸을 채우는 비율: 목표 달성률, 목표가 없던 날은 학습했으면 가득.
  double _ratio(DateTime today, DateTime date) {
    final back = DateTime.utc(
      today.year,
      today.month,
      today.day,
    ).difference(DateTime.utc(date.year, date.month, date.day)).inDays;
    if (back < 0) return 0;
    return widget.ratios[date] ?? (widget.streak.studiedBack(back) ? 1.0 : 0.0);
  }

  /// 주 고르기 시트: 기록 탭과 같은 달력에서 날짜를 누르면 그 주를 보여 준다.
  Future<void> _pick(DateTime today) async {
    final first = _date(today, homeWeeks - 1, 0);
    final last = _date(today, 0, 6);
    final ratios = <DateTime, double?>{
      for (var w = 0; w < homeWeeks; w++)
        for (var d = 0; d < 7; d++)
          _date(today, w, d): _ratio(today, _date(today, w, d)),
    };
    final week = <DateTime>{for (var d = 0; d < 7; d++) _date(today, _week, d)};
    final end = _date(today, _week, 6);
    final shown = end.isAfter(today) ? today : end;
    var month = DateTime(shown.year, shown.month);

    final picked = await showModalBottomSheet<int>(
      context: context,
      useRootNavigator: true,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setState) {
          final l10n = AppLocalizations.of(context);
          return SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: AppTokens.pagePadding),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppSheetTitle(l10n.homeWeekPick, hint: l10n.homeWeekPickHint),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTokens.pagePadding,
                  ),
                  child: GoalCalendar(
                    month: month,
                    selected: _date(today, _week, 0),
                    highlighted: week,
                    ratios: ratios,
                    dayGoalDates: const {},
                    firstWeekday: DateTime.monday,
                    enabled: (d) => !d.isBefore(first) && !d.isAfter(last),
                    monthEnabled: (m) =>
                        !m.isBefore(DateTime(first.year, first.month)) &&
                        !m.isAfter(last),
                    recordedMonths: (year) async => {
                      for (final e in ratios.entries)
                        if (e.key.year == year && (e.value ?? 0) > 0)
                          e.key.month,
                    },
                    onSelect: (d) =>
                        Navigator.of(sheetContext).pop(_weeksBack(today, d)),
                    onMoveMonth: (delta) {
                      final next = DateTime(month.year, month.month + delta);
                      // 넘겨 볼 수 있는 주가 있는 달까지만.
                      if (next.isBefore(DateTime(first.year, first.month)) ||
                          next.isAfter(last)) {
                        return;
                      }
                      setState(() => month = next);
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
    if (picked != null && mounted) _go(picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    // 글자를 키운 기기에서도 칸 안 글자가 잘리지 않게 한다.
    final scale = MediaQuery.textScalerOf(context).scale(1);

    Widget arrow(IconData icon, String tooltip, int week) => AppIconButton(
      icon: icon,
      tooltip: tooltip,
      size: 32,
      iconSize: 20,
      soft: true,
      onPressed: () => _go(week),
    );

    return Column(
      children: [
        SizedBox(
          height: _height * (scale > 1 ? scale : 1),
          child: PageView.builder(
            controller: _controller,
            reverse: true,
            itemCount: homeWeeks,
            onPageChanged: (w) => setState(() => _week = w),
            itemBuilder: (context, week) => Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTokens.pagePadding,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var d = 0; d < 7; d++) ...[
                    if (d > 0) const SizedBox(width: 3),
                    Expanded(
                      child: _cell(context, today, _date(today, week, d)),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTokens.pagePadding,
          ),
          child: Row(
            children: [
              arrow(Symbols.chevron_left_rounded, l10n.homeWeekPrev, _week + 1),
              Expanded(
                child: Pressable(
                  onTap: () => _pick(today),
                  semanticLabel: l10n.homeWeekPick,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          _range(context, today, _week),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontSize: AppType.bodyL,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppTokens.space4),
                      const Icon(Symbols.keyboard_arrow_down_rounded, size: 18),
                    ],
                  ),
                ),
              ),
              arrow(
                Symbols.chevron_right_rounded,
                l10n.homeWeekNext,
                _week - 1,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _cell(BuildContext context, DateTime today, DateTime date) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.tokens.week;
    final locale = Localizations.localeOf(context).languageCode;
    final isToday = date == today;
    final ratio = _ratio(today, date);
    final full = ratio >= 1 && !isToday;
    final line = isToday
        ? colors.todayLine
        : full
        ? colors.doneLine
        : colors.line;
    final text = isToday
        ? colors.todayText
        : full
        ? colors.doneText
        : colors.text;
    final weekday = theme.textTheme.labelSmall?.copyWith(
      fontSize: AppType.caption,
      height: 1.2,
      color: text,
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: full
            ? colors.done
            : LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [
                  isToday ? colors.todayFill : colors.fill,
                  isToday ? colors.todayFill : colors.fill,
                  colors.base,
                  colors.base,
                ],
                stops: [0, ratio.clamp(0, 1), ratio.clamp(0, 1), 1],
              ),
        borderRadius: BorderRadius.circular(AppTokens.radiusButton),
        border: Border.all(color: line, width: 1.5),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(DateFormat.E(locale).format(date), style: weekday),
          if (isToday) ...[
            Icon(
              Symbols.local_fire_department_rounded,
              size: 18,
              fill: 1,
              color: colors.todayLine,
            ),
            Text(
              l10n.homeToday,
              style: weekday?.copyWith(
                fontSize: AppType.tiny,
                height: 1,
                fontWeight: FontWeight.w700,
              ),
            ),
          ] else
            Text(
              '${date.day}',
              style: theme.textTheme.titleMedium?.copyWith(
                fontSize: AppType.appBar,
                height: 1.2,
                fontWeight: FontWeight.w700,
                color: text,
              ),
            ),
        ],
      ),
    );
  }
}
