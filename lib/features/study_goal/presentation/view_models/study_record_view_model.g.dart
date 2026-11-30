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

/// 목표 설정 화면 (AD-23): 지금 쓰는 매일 목표.

@ProviderFor(GoalSettingsViewModel)
final goalSettingsViewModelProvider = GoalSettingsViewModelProvider._();

/// 목표 설정 화면 (AD-23): 지금 쓰는 매일 목표.
final class GoalSettingsViewModelProvider
    extends $AsyncNotifierProvider<GoalSettingsViewModel, List<StudyGoal>> {
  /// 목표 설정 화면 (AD-23): 지금 쓰는 매일 목표.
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
    r'51c5872c0506ee1fe1f03c37a5b3c9f192483be4';

/// 목표 설정 화면 (AD-23): 지금 쓰는 매일 목표.

abstract class _$GoalSettingsViewModel extends $AsyncNotifier<List<StudyGoal>> {
  FutureOr<List<StudyGoal>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<List<StudyGoal>>, List<StudyGoal>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<StudyGoal>>, List<StudyGoal>>,
              AsyncValue<List<StudyGoal>>,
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
