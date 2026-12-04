// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'study_record_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(StudyRecordViewModel)
final studyRecordViewModelProvider = StudyRecordViewModelProvider._();

final class StudyRecordViewModelProvider
    extends $AsyncNotifierProvider<StudyRecordViewModel, StudyRecordState> {
  StudyRecordViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'studyRecordViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$studyRecordViewModelHash();

  @$internal
  @override
  StudyRecordViewModel create() => StudyRecordViewModel();
}

String _$studyRecordViewModelHash() =>
    r'8c77f7c5336a196ab329f2d4637ef96067687b9d';

abstract class _$StudyRecordViewModel extends $AsyncNotifier<StudyRecordState> {
  FutureOr<StudyRecordState> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<StudyRecordState>, StudyRecordState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<StudyRecordState>, StudyRecordState>,
              AsyncValue<StudyRecordState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// 목표 설정 화면 (AD-23): 날짜별 목표 · 매일 목표.

@ProviderFor(GoalSettingsViewModel)
final goalSettingsViewModelProvider = GoalSettingsViewModelProvider._();

/// 목표 설정 화면 (AD-23): 날짜별 목표 · 매일 목표.
final class GoalSettingsViewModelProvider
    extends $AsyncNotifierProvider<GoalSettingsViewModel, GoalSettingsState> {
  /// 목표 설정 화면 (AD-23): 날짜별 목표 · 매일 목표.
  GoalSettingsViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'goalSettingsViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$goalSettingsViewModelHash();

  @$internal
  @override
  GoalSettingsViewModel create() => GoalSettingsViewModel();
}

String _$goalSettingsViewModelHash() =>
    r'5db4a4cfd711f8cbf73cd6129dce861c89a57b94';

/// 목표 설정 화면 (AD-23): 날짜별 목표 · 매일 목표.

abstract class _$GoalSettingsViewModel
    extends $AsyncNotifier<GoalSettingsState> {
  FutureOr<GoalSettingsState> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<GoalSettingsState>, GoalSettingsState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<GoalSettingsState>, GoalSettingsState>,
              AsyncValue<GoalSettingsState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// 홈 학습 목표 타일: 오늘 목표 진행.

@ProviderFor(todayGoals)
final todayGoalsProvider = TodayGoalsProvider._();

/// 홈 학습 목표 타일: 오늘 목표 진행.

final class TodayGoalsProvider
    extends
        $FunctionalProvider<AsyncValue<DayGoals>, DayGoals, FutureOr<DayGoals>>
    with $FutureModifier<DayGoals>, $FutureProvider<DayGoals> {
  /// 홈 학습 목표 타일: 오늘 목표 진행.
  TodayGoalsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'todayGoalsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$todayGoalsHash();

  @$internal
  @override
  $FutureProviderElement<DayGoals> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<DayGoals> create(Ref ref) {
    return todayGoals(ref);
  }
}

String _$todayGoalsHash() => r'65dd26109d8f266dc8babcd7e60293d5ed7e4dd2';

/// 홈 주간 칸: 최근 [weeks]주의 날짜별 목표 달성률 (목표가 없는 날은 null).

@ProviderFor(recentGoalRatios)
final recentGoalRatiosProvider = RecentGoalRatiosFamily._();

/// 홈 주간 칸: 최근 [weeks]주의 날짜별 목표 달성률 (목표가 없는 날은 null).

final class RecentGoalRatiosProvider
    extends
        $FunctionalProvider<
          AsyncValue<Map<DateTime, double?>>,
          Map<DateTime, double?>,
          FutureOr<Map<DateTime, double?>>
        >
    with
        $FutureModifier<Map<DateTime, double?>>,
        $FutureProvider<Map<DateTime, double?>> {
  /// 홈 주간 칸: 최근 [weeks]주의 날짜별 목표 달성률 (목표가 없는 날은 null).
  RecentGoalRatiosProvider._({
    required RecentGoalRatiosFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'recentGoalRatiosProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$recentGoalRatiosHash();

  @override
  String toString() {
    return r'recentGoalRatiosProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Map<DateTime, double?>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Map<DateTime, double?>> create(Ref ref) {
    final argument = this.argument as int;
    return recentGoalRatios(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is RecentGoalRatiosProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$recentGoalRatiosHash() => r'ed99b555e38bcfe445bee82efa7966656b2547ad';

/// 홈 주간 칸: 최근 [weeks]주의 날짜별 목표 달성률 (목표가 없는 날은 null).

final class RecentGoalRatiosFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<Map<DateTime, double?>>, int> {
  RecentGoalRatiosFamily._()
    : super(
        retry: null,
        name: r'recentGoalRatiosProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// 홈 주간 칸: 최근 [weeks]주의 날짜별 목표 달성률 (목표가 없는 날은 null).

  RecentGoalRatiosProvider call(int weeks) =>
      RecentGoalRatiosProvider._(argument: weeks, from: this);

  @override
  String toString() => r'recentGoalRatiosProvider';
}
