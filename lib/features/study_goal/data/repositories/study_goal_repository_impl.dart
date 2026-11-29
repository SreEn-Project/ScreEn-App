import '../../domain/entities/study_goal.dart';
import '../../domain/repositories/study_goal_repository.dart';
import '../datasources/study_goal_native_data_source.dart';
import '../mappers/study_goal_mapper.dart';

class StudyGoalRepositoryImpl implements StudyGoalRepository {
  const StudyGoalRepositoryImpl(this._source);

  final StudyGoalNativeDataSource _source;

  @override
  Future<List<StudyGoal>> goalsOn(DateTime date) async => [
    for (final g in await _source.goals(dateKey(date))) g.toEntity(),
  ];

  @override
  Future<List<StudyGoal>> dailyGoals() async => [
    for (final g in await _source.dailyGoals()) g.toEntity(),
  ];

  @override
  Future<Set<DateTime>> dayGoalDates(DateTime from, DateTime to) async => {
    for (final d in await _source.dayGoalDates(dateKey(from), dateKey(to)))
      parseDateKey(d),
  };

  @override
  Future<Set<int>> checkedOn(DateTime date) async =>
      (await _source.checked(dateKey(date))).toSet();

  @override
  Future<List<StudyDay>> days(DateTime from, DateTime to) async => [
    for (final d in await _source.days(dateKey(from), dateKey(to)))
      d.toEntity(),
  ];

  @override
  Future<void> setAutoGoal(GoalKind kind, int target, bool enabled) {
    assert(kind != GoalKind.custom);
    return _source.setAutoGoal(kind.name, target, enabled);
  }

  @override
  Future<int?> addCustomGoal(String title, {DateTime? date}) async {
    final id = await _source.addCustomGoal(
      title,
      date == null ? null : dateKey(date),
    );
    return id < 0 ? null : id;
  }

  @override
  Future<void> removeGoal(int id) => _source.removeGoal(id);

  @override
  Future<void> setChecked(int goalId, DateTime date, bool checked) =>
      _source.setChecked(goalId, dateKey(date), checked);

  @override
  Future<void> addStudyTime(int seconds) => _source.addStudyTime(seconds);

  @override
  Future<void> addSession() => _source.addSession();
}
