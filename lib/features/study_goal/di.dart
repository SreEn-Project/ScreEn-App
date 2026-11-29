import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/bridge/bridge_providers.dart';
import 'data/datasources/study_goal_native_data_source.dart';
import 'data/repositories/study_goal_repository_impl.dart';
import 'domain/repositories/study_goal_repository.dart';
import 'domain/usecases/study_goal_usecases.dart';

part 'di.g.dart';

// 학습 목표 · 학습 시간 의존성 연결 (AD-23). 테스트는 studyGoalRepositoryProvider를 바꿔 끼운다.

@Riverpod(keepAlive: true)
StudyGoalRepository studyGoalRepository(Ref ref) => StudyGoalRepositoryImpl(
  StudyGoalNativeDataSource(ref.watch(studyHostApiProvider)),
);

@riverpod
GetDayGoals getDayGoals(Ref ref) =>
    GetDayGoals(ref.watch(studyGoalRepositoryProvider));

@riverpod
GetMonthGoals getMonthGoals(Ref ref) =>
    GetMonthGoals(ref.watch(studyGoalRepositoryProvider));

@riverpod
GetDailyGoals getDailyGoals(Ref ref) =>
    GetDailyGoals(ref.watch(studyGoalRepositoryProvider));

@riverpod
SetAutoGoal setAutoGoal(Ref ref) =>
    SetAutoGoal(ref.watch(studyGoalRepositoryProvider));

@riverpod
AddCustomGoal addCustomGoal(Ref ref) =>
    AddCustomGoal(ref.watch(studyGoalRepositoryProvider));

@riverpod
RemoveGoal removeGoal(Ref ref) =>
    RemoveGoal(ref.watch(studyGoalRepositoryProvider));

@riverpod
SetGoalChecked setGoalChecked(Ref ref) =>
    SetGoalChecked(ref.watch(studyGoalRepositoryProvider));

@riverpod
AddStudyTime addStudyTime(Ref ref) =>
    AddStudyTime(ref.watch(studyGoalRepositoryProvider));

@riverpod
AddStudySession addStudySession(Ref ref) =>
    AddStudySession(ref.watch(studyGoalRepositoryProvider));
