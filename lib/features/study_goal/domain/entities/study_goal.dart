/// 학습 목표 종류 (AD-23). memorized · minutes · sessions는 자동 집계, custom은 직접 체크.
enum GoalKind { memorized, minutes, sessions, custom }

/// 학습 목표 하나. [date]가 null이면 매일 목표, 값이 있으면 그 날만의 목표.
class StudyGoal {
  const StudyGoal({
    required this.id,
    required this.kind,
    this.title,
    required this.target,
    required this.enabled,
    this.date,
  });

  final int id;
  final GoalKind kind;

  /// custom 목표의 글.
  final String? title;

  /// 자동 집계 목표의 목표치 (외운 단어 수 · 분 · 횟수). custom은 1.
  final int target;
  final bool enabled;
  final DateTime? date;

  bool get isAuto => kind != GoalKind.custom;
  bool get isDaily => date == null;
}

/// 하루 학습 요약: 학습 시간(초) · 학습 횟수 · 외운 단어 수.
class StudyDay {
  const StudyDay({
    required this.date,
    this.seconds = 0,
    this.sessions = 0,
    this.memorized = 0,
  });

  final DateTime date;
  final int seconds;
  final int sessions;
  final int memorized;

  int get minutes => seconds ~/ 60;
}

/// 목표 하나의 그 날 진행: 지금 값 · 목표치 · 달성 여부.
class GoalProgress {
  const GoalProgress({
    required this.goal,
    required this.value,
    required this.done,
  });

  final StudyGoal goal;

  /// 자동 집계 목표의 지금 값 (custom은 체크하면 1).
  final int value;
  final bool done;

  /// 0~1 달성률.
  double get ratio => goal.target <= 0
      ? (done ? 1 : 0)
      : (value / goal.target).clamp(0, 1).toDouble();
}

/// 하루 목표 전체: 목표별 진행 + 평균 달성률. 켜진 목표가 없으면 [ratio]는 null.
class DayGoals {
  const DayGoals({required this.date, required this.day, required this.items});

  final DateTime date;
  final StudyDay day;
  final List<GoalProgress> items;

  int get doneCount => items.where((i) => i.done).length;

  double? get ratio => items.isEmpty
      ? null
      : items.fold<double>(0, (sum, i) => sum + i.ratio) / items.length;

  /// 목표와 그 날 기록 · 체크로 진행을 계산한다. 꺼진 자동 목표는 뺀다.
  factory DayGoals.of({
    required DateTime date,
    required StudyDay day,
    required List<StudyGoal> goals,
    required Set<int> checkedIds,
  }) {
    final items = <GoalProgress>[];
    for (final g in goals) {
      if (!g.enabled) continue;
      final value = switch (g.kind) {
        GoalKind.memorized => day.memorized,
        GoalKind.minutes => day.minutes,
        GoalKind.sessions => day.sessions,
        GoalKind.custom => checkedIds.contains(g.id) ? 1 : 0,
      };
      items.add(GoalProgress(goal: g, value: value, done: value >= g.target));
    }
    return DayGoals(date: date, day: day, items: items);
  }
}

/// yyyy-MM-dd (기기 날짜 기준). 네이티브 저장소의 날짜 키.
String dateKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

DateTime parseDateKey(String key) {
  final p = key.split('-').map(int.parse).toList();
  return DateTime(p[0], p[1], p[2]);
}
