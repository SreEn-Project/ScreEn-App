import '../entities/study_goal.dart';

/// 학습 목표 · 학습 시간 저장소 (AD-23). 네이티브 Room이 원본이다.
abstract interface class StudyGoalRepository {
  /// [date]에 적용되는 목표 (그 날의 매일 목표 + 그 날만의 목표).
  Future<List<StudyGoal>> goalsOn(DateTime date);

  /// 지금 쓰는 매일 목표.
  Future<List<StudyGoal>> dailyGoals();

  /// [from]~[to] 사이에 그 날만의 목표가 있는 날짜.
  Future<Set<DateTime>> dayGoalDates(DateTime from, DateTime to);

  /// [date]에 체크한 custom 목표 id.
  Future<Set<int>> checkedOn(DateTime date);

  /// [from]~[to] 날짜별 요약 (기록이 없는 날도 0으로).
  Future<List<StudyDay>> days(DateTime from, DateTime to);

  /// 자동 집계 매일 목표의 목표치 · 켜짐을 오늘부터 바꾼다.
  Future<void> setAutoGoal(GoalKind kind, int target, bool enabled);

  /// custom 목표를 더한다. [date]가 null이면 매일. 글이 비면 null.
  Future<int?> addCustomGoal(String title, {DateTime? date});

  Future<void> removeGoal(int id);

  Future<void> setChecked(int goalId, DateTime date, bool checked);

  /// 앱을 쓴 시간(초)을 오늘에 더한다.
  Future<void> addStudyTime(int seconds);

  /// 카드 · 테스트 · 게임을 하나 끝냈다.
  Future<void> addSession();
}
