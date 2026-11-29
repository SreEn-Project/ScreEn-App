import '../../../../core/domain/use_case.dart';
import '../entities/study_goal.dart';
import '../repositories/study_goal_repository.dart';

/// 하루 목표 진행 (기록 · 홈 학습 목표 카드).
final class GetDayGoals implements UseCase<DayGoals, DateTime> {
  const GetDayGoals(this._repository);

  final StudyGoalRepository _repository;

  @override
  Future<DayGoals> call(DateTime date) async {
    final d = DateTime(date.year, date.month, date.day);
    final goals = await _repository.goalsOn(d);
    final days = await _repository.days(d, d);
    final checked = await _repository.checkedOn(d);
    return DayGoals.of(
      date: d,
      day: days.isEmpty ? StudyDay(date: d) : days.first,
      goals: goals,
      checkedIds: checked,
    );
  }
}

/// 한 달 달력: 날짜별 목표 달성률(목표가 없으면 null) + 그 날만의 목표가 있는 날.
class MonthGoals {
  const MonthGoals({required this.ratios, required this.dayGoalDates});

  final Map<DateTime, double?> ratios;
  final Set<DateTime> dayGoalDates;
}

final class GetMonthGoals implements UseCase<MonthGoals, DateTime> {
  const GetMonthGoals(this._repository);

  final StudyGoalRepository _repository;

  /// [month]가 속한 달. 오늘 뒤의 날은 달성률을 계산하지 않는다.
  @override
  Future<MonthGoals> call(DateTime month) async {
    final first = DateTime(month.year, month.month);
    final last = DateTime(month.year, month.month + 1, 0);
    final today = DateTime.now();
    final end = last.isAfter(today)
        ? DateTime(today.year, today.month, today.day)
        : last;
    final ratios = <DateTime, double?>{};
    if (!end.isBefore(first)) {
      final days = await _repository.days(first, end);
      for (final day in days) {
        final goals = await _repository.goalsOn(day.date);
        final checked = goals.any((g) => g.kind == GoalKind.custom)
            ? await _repository.checkedOn(day.date)
            : const <int>{};
        ratios[day.date] = DayGoals.of(
          date: day.date,
          day: day,
          goals: goals,
          checkedIds: checked,
        ).ratio;
      }
    }
    return MonthGoals(
      ratios: ratios,
      dayGoalDates: await _repository.dayGoalDates(first, last),
    );
  }
}

final class GetDailyGoals implements NoParamsUseCase<List<StudyGoal>> {
  const GetDailyGoals(this._repository);

  final StudyGoalRepository _repository;

  @override
  Future<List<StudyGoal>> call() => _repository.dailyGoals();
}

class AutoGoalParams {
  const AutoGoalParams(this.kind, this.target, {required this.enabled});

  final GoalKind kind;
  final int target;
  final bool enabled;
}

final class SetAutoGoal implements UseCase<void, AutoGoalParams> {
  const SetAutoGoal(this._repository);

  final StudyGoalRepository _repository;

  @override
  Future<void> call(AutoGoalParams p) =>
      _repository.setAutoGoal(p.kind, p.target, p.enabled);
}

class CustomGoalParams {
  const CustomGoalParams(this.title, {this.date});

  final String title;

  /// null이면 매일 목표.
  final DateTime? date;
}

final class AddCustomGoal implements UseCase<int?, CustomGoalParams> {
  const AddCustomGoal(this._repository);

  final StudyGoalRepository _repository;

  @override
  Future<int?> call(CustomGoalParams p) =>
      _repository.addCustomGoal(p.title, date: p.date);
}

final class RemoveGoal implements UseCase<void, int> {
  const RemoveGoal(this._repository);

  final StudyGoalRepository _repository;

  @override
  Future<void> call(int id) => _repository.removeGoal(id);
}

class GoalCheckParams {
  const GoalCheckParams(this.goalId, this.date, {required this.checked});

  final int goalId;
  final DateTime date;
  final bool checked;
}

final class SetGoalChecked implements UseCase<void, GoalCheckParams> {
  const SetGoalChecked(this._repository);

  final StudyGoalRepository _repository;

  @override
  Future<void> call(GoalCheckParams p) =>
      _repository.setChecked(p.goalId, p.date, p.checked);
}

/// 앱을 쓴 시간(초)을 오늘 학습 시간에 더한다.
final class AddStudyTime implements UseCase<void, int> {
  const AddStudyTime(this._repository);

  final StudyGoalRepository _repository;

  @override
  Future<void> call(int seconds) => _repository.addStudyTime(seconds);
}

/// 카드 · 테스트 · 게임을 하나 끝냈다 (학습 횟수).
final class AddStudySession implements NoParamsUseCase<void> {
  const AddStudySession(this._repository);

  final StudyGoalRepository _repository;

  @override
  Future<void> call() => _repository.addSession();
}
