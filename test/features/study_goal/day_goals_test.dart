import 'package:flutter_test/flutter_test.dart';
import 'package:translation_poc_app/features/study_goal/domain/entities/study_goal.dart';
import 'package:translation_poc_app/features/study_goal/domain/usecases/study_goal_usecases.dart';

import '../../fakes.dart';

void main() {
  final day = DateTime(2026, 11, 28);

  test('자동 목표는 그 날 기록으로, custom은 체크로 달성률을 낸다', () {
    final goals = DayGoals.of(
      date: day,
      day: StudyDay(date: day, seconds: 18 * 60, sessions: 3, memorized: 38),
      goals: const [
        StudyGoal(id: 1, kind: GoalKind.memorized, target: 40, enabled: true),
        StudyGoal(id: 2, kind: GoalKind.minutes, target: 20, enabled: true),
        StudyGoal(id: 3, kind: GoalKind.sessions, target: 3, enabled: true),
        StudyGoal(id: 4, kind: GoalKind.sessions, target: 9, enabled: false),
        StudyGoal(
          id: 5,
          kind: GoalKind.custom,
          title: '예문 5개 읽기',
          target: 1,
          enabled: true,
        ),
      ],
      checkedIds: {5},
    );

    expect(goals.items, hasLength(4)); // 꺼진 목표는 뺀다
    expect(goals.doneCount, 2); // 횟수 3/3, 체크
    expect(goals.items.first.ratio, closeTo(0.95, 1e-9));
    expect(goals.ratio, closeTo((0.95 + 0.9 + 1 + 1) / 4, 1e-9));
  });

  test('목표가 없으면 달성률은 null', () {
    final goals = DayGoals.of(
      date: day,
      day: StudyDay(date: day),
      goals: const [],
      checkedIds: const {},
    );
    expect(goals.ratio, isNull);
  });

  test('날짜 키는 yyyy-MM-dd로 오간다', () {
    expect(dateKey(DateTime(2026, 3, 7)), '2026-03-07');
    expect(parseDateKey('2026-03-07'), DateTime(2026, 3, 7));
  });

  test('GetDayGoals는 그 날의 매일 목표와 그 날만의 목표를 함께 센다', () async {
    final repo = FakeStudyGoalRepository();
    await repo.setAutoGoal(GoalKind.sessions, 2, true);
    final id = await repo.addCustomGoal('단어 복습', date: day);
    await repo.addCustomGoal('다른 날', date: DateTime(2026, 11, 29));
    await repo.setChecked(id!, day, true);
    repo.dayData[day] = StudyDay(date: day, sessions: 1);

    final result = await GetDayGoals(repo)(day);

    expect(result.items, hasLength(2));
    expect(result.doneCount, 1);
    expect(result.ratio, closeTo((0.5 + 1) / 2, 1e-9));
  });
}
