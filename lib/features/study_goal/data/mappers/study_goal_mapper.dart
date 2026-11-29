import '../../../../core/bridge/translator_api.g.dart' as pigeon;
import '../../domain/entities/study_goal.dart';

extension StudyGoalMapper on pigeon.StudyGoal {
  StudyGoal toEntity() => StudyGoal(
    id: id,
    kind: GoalKind.values.firstWhere(
      (k) => k.name == kind,
      orElse: () => GoalKind.custom,
    ),
    title: title,
    target: target,
    enabled: enabled,
    date: date == null ? null : parseDateKey(date!),
  );
}

extension StudyDayMapper on pigeon.StudyDay {
  StudyDay toEntity() => StudyDay(
    date: parseDateKey(date),
    seconds: seconds,
    sessions: sessions,
    memorized: memorized,
  );
}
