import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../app/theme/app_type.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../settings/presentation/widgets/setting_sheets.dart';
import '../../../study_log/domain/entities/study_streak.dart';

/// 홈에서 넘겨 볼 수 있는 주 수.
const homeWeeks = 8;

/// 홈 주간 칸 (시안 "홈" `.cells` + `.weekhd`): 월요일부터 한 주 7칸, 옆으로 넘기면 이전 주.
/// 칸은 그날의 목표 달성률만큼 아래부터 채운다 (목표가 없던 날은 학습했으면 가득).
/// 아래 줄: ‹ 이전 주 · 날짜 범위(눌러서 주 고르기) · 다음 주 ›.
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

  Future<void> _pick(DateTime today) async {
    final picked = await showSettingChoiceSheet<int>(
      context,
      title: AppLocalizations.of(context).homeWeekPick,
      choices: [
        for (var w = 0; w < homeWeeks; w++)
          SettingChoice(w, _range(context, today, w)),
      ],
      selected: _week,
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
    // DST와 무관하게 달력 날짜 차이로 센다.
    final back = DateTime.utc(
      today.year,
      today.month,
      today.day,
    ).difference(DateTime.utc(date.year, date.month, date.day)).inDays;
    final studied = back >= 0 && widget.streak.studiedBack(back);
    final ratio = back < 0
        ? 0.0
        : (widget.ratios[date] ?? (studied ? 1.0 : 0.0));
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
