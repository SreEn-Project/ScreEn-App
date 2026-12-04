import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../di.dart';
import '../../domain/entities/study_goal.dart';
import '../../domain/usecases/study_goal_usecases.dart';

part 'study_record_view_model.g.dart';

/// 기록 탭 맨 위 (AD-23, 새 시안 "기록"): 한 달 달력(날짜별 목표 달성률) + 고른 날의 목표.
class StudyRecordState {
  const StudyRecordState({
    required this.month,
    required this.selected,
    required this.monthGoals,
    required this.dayGoals,
    required this.today,
  });

  /// 보고 있는 달의 1일.
  final DateTime month;
  final DateTime selected;
  final MonthGoals monthGoals;
  final DayGoals dayGoals;

  /// 오늘 목표 진행 (헤더의 "오늘 목표 n% 달성").
  final DayGoals today;

  StudyRecordState copyWith({
    DateTime? month,
    DateTime? selected,
    MonthGoals? monthGoals,
    DayGoals? dayGoals,
    DayGoals? today,
  }) => StudyRecordState(
    month: month ?? this.month,
    selected: selected ?? this.selected,
    monthGoals: monthGoals ?? this.monthGoals,
    dayGoals: dayGoals ?? this.dayGoals,
    today: today ?? this.today,
  );
}

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

@riverpod
class StudyRecordViewModel extends _$StudyRecordViewModel {
  @override
  Future<StudyRecordState> build() async {
    final now = _day(DateTime.now());
    final todayGoals = await ref.read(getDayGoalsProvider)(now);
    return StudyRecordState(
      month: DateTime(now.year, now.month),
      selected: now,
      monthGoals: await ref.read(getMonthGoalsProvider)(now),
      dayGoals: todayGoals,
      today: todayGoals,
    );
  }

  /// 달을 [delta]만큼 옮긴다. 고른 날은 그 달 1일(이번 달이면 오늘)로.
  Future<void> moveMonth(int delta) async {
    final current = state.value;
    if (current == null) return;
    final month = DateTime(current.month.year, current.month.month + delta);
    final now = _day(DateTime.now());
    final selected = month.year == now.year && month.month == now.month
        ? now
        : month;
    state = AsyncData(
      current.copyWith(
        month: month,
        selected: selected,
        monthGoals: await ref.read(getMonthGoalsProvider)(month),
        dayGoals: await ref.read(getDayGoalsProvider)(selected),
      ),
    );
  }

  /// [year]에서 기록(달성률 또는 그 날만의 목표)이 있는 달. 연 · 월 고르기에 쓴다.
  Future<Set<int>> recordedMonths(int year) async {
    final read = ref.read(getMonthGoalsProvider);
    final now = DateTime.now();
    final months = <int>{};
    for (var m = 1; m <= 12; m++) {
      final month = DateTime(year, m);
      if (month.isAfter(now)) break;
      final goals = await read(month);
      if (goals.dayGoalDates.isNotEmpty ||
          goals.ratios.values.any((r) => (r ?? 0) > 0)) {
        months.add(m);
      }
    }
    return months;
  }

  Future<void> select(DateTime date) async {
    final current = state.value;
    if (current == null) return;
    final day = _day(date);
    state = AsyncData(
      current.copyWith(
        selected: day,
        dayGoals: await ref.read(getDayGoalsProvider)(day),
      ),
    );
  }

  /// 직접 체크 목표를 체크 · 해제한다.
  Future<void> toggleCheck(StudyGoal goal, {required bool checked}) async {
    final current = state.value;
    if (current == null) return;
    await ref.read(setGoalCheckedProvider)(
      GoalCheckParams(goal.id, current.selected, checked: checked),
    );
    await reload();
  }

  /// 고른 날만의 목표를 더한다. 글이 비면 false.
  Future<bool> addDayGoal(String title) async {
    final current = state.value;
    if (current == null) return false;
    final id = await ref.read(addCustomGoalProvider)(
      CustomGoalParams(title, date: current.selected),
    );
    await reload();
    return id != null;
  }

  Future<void> removeGoal(int id) async {
    await ref.read(removeGoalProvider)(id);
    await reload();
  }

  /// 달력 · 고른 날 · 오늘을 다시 읽는다 (목표 설정에서 돌아왔을 때 등).
  Future<void> reload() async {
    final current = state.value;
    if (current == null) return;
    final now = _day(DateTime.now());
    state = AsyncData(
      current.copyWith(
        monthGoals: await ref.read(getMonthGoalsProvider)(current.month),
        dayGoals: await ref.read(getDayGoalsProvider)(current.selected),
        today: await ref.read(getDayGoalsProvider)(now),
      ),
    );
  }
}

/// 목표 설정 화면 상태: 매일 목표 + 달력에서 고른 날의 목표.
class GoalSettingsState {
  const GoalSettingsState({
    required this.daily,
    required this.month,
    required this.selected,
    required this.dayGoalDates,
    required this.dayOnly,
  });

  final List<StudyGoal> daily;

  /// 보고 있는 달의 1일.
  final DateTime month;
  final DateTime selected;

  /// 그 달에서 그 날만의 목표가 있는 날.
  final Set<DateTime> dayGoalDates;

  /// 고른 날만의 목표.
  final List<StudyGoal> dayOnly;
}

/// 목표 설정 화면 (AD-23): 날짜별 목표 · 매일 목표.
@riverpod
class GoalSettingsViewModel extends _$GoalSettingsViewModel {
  @override
  Future<GoalSettingsState> build() {
    final now = _day(DateTime.now());
    return _load(DateTime(now.year, now.month), now);
  }

  Future<GoalSettingsState> _load(DateTime month, DateTime selected) async {
    final day = await ref.read(getDayGoalsProvider)(selected);
    return GoalSettingsState(
      daily: await ref.read(getDailyGoalsProvider)(),
      month: month,
      selected: selected,
      dayGoalDates: (await ref.read(getMonthGoalsProvider)(month)).dayGoalDates,
      dayOnly: [
        for (final item in day.items)
          if (!item.goal.isDaily) item.goal,
      ],
    );
  }

  Future<void> _reload({DateTime? month, DateTime? selected}) async {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(
      await _load(month ?? current.month, selected ?? current.selected),
    );
  }

  Future<void> select(DateTime date) => _reload(selected: _day(date));

  /// 달을 옮긴다. 고른 날은 이번 달이면 오늘, 아니면 그 달 1일.
  Future<void> moveMonth(int delta) async {
    final current = state.value;
    if (current == null) return;
    final month = DateTime(current.month.year, current.month.month + delta);
    final now = _day(DateTime.now());
    await _reload(
      month: month,
      selected: month.year == now.year && month.month == now.month
          ? now
          : month,
    );
  }

  Future<void> setAuto(GoalKind kind, int target, {required bool enabled}) =>
      _run(
        () => ref.read(setAutoGoalProvider)(
          AutoGoalParams(kind, target, enabled: enabled),
        ),
      );

  Future<void> addDaily(String title) =>
      _run(() => ref.read(addCustomGoalProvider)(CustomGoalParams(title)));

  Future<void> addForDay(String title) => _run(
    () => ref.read(addCustomGoalProvider)(
      CustomGoalParams(title, date: state.value?.selected),
    ),
  );

  Future<void> remove(int id) => _run(() => ref.read(removeGoalProvider)(id));

  Future<void> _run(Future<Object?> Function() action) async {
    await action();
    await _reload();
  }
}

/// 자동 집계 목표의 기본 목표치 (아직 정한 적 없을 때 보여 줄 값).
int defaultGoalTarget(GoalKind kind) => switch (kind) {
  GoalKind.memorized => 20,
  GoalKind.minutes => 20,
  GoalKind.sessions => 3,
  GoalKind.custom => 1,
};

/// 홈 학습 목표 타일: 오늘 목표 진행.
@riverpod
Future<DayGoals> todayGoals(Ref ref) =>
    ref.read(getDayGoalsProvider)(DateTime.now());

/// 홈 주간 칸: 최근 [weeks]주의 날짜별 목표 달성률 (목표가 없는 날은 null).
@riverpod
Future<Map<DateTime, double?>> recentGoalRatios(Ref ref, int weeks) async {
  final now = DateTime.now();
  final from = DateTime(now.year, now.month, now.day - weeks * 7);
  final ratios = <DateTime, double?>{};
  for (
    var month = DateTime(from.year, from.month);
    !month.isAfter(now);
    month = DateTime(month.year, month.month + 1)
  ) {
    ratios.addAll((await ref.read(getMonthGoalsProvider)(month)).ratios);
  }
  return ratios;
}
