import '../../../../core/bridge/translator_api.g.dart' as pigeon;

/// Pigeon StudyHostApi를 감싼 데이터소스 (AD-23).
class StudyGoalNativeDataSource {
  const StudyGoalNativeDataSource(this._api);

  final pigeon.StudyHostApi _api;

  Future<List<pigeon.StudyGoal>> goals(String date) => _api.getGoals(date);
  Future<List<pigeon.StudyGoal>> dailyGoals() => _api.getDailyGoals();
  Future<List<String>> dayGoalDates(String from, String to) =>
      _api.getDayGoalDates(from, to);
  Future<List<int>> checked(String date) => _api.getCheckedGoalIds(date);
  Future<List<pigeon.StudyDay>> days(String from, String to) =>
      _api.getStudyDays(from, to);
  Future<void> setAutoGoal(String kind, int target, bool enabled) =>
      _api.setAutoGoal(kind, target, enabled);
  Future<int> addCustomGoal(String title, String? date) =>
      _api.addCustomGoal(title, date);
  Future<void> removeGoal(int id) => _api.removeGoal(id);
  Future<void> setChecked(int goalId, String date, bool checked) =>
      _api.setGoalChecked(goalId, date, checked);
  Future<void> addStudyTime(int seconds) => _api.addStudyTime(seconds);
  Future<void> addSession() => _api.addStudySession();
}
