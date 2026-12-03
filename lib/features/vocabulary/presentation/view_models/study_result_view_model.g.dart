// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'study_result_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// 결과 화면의 "외움" 표시 (AD-15): 맞힌 단어를 하나씩 또는 한꺼번에 외움으로 바꾼다.

@ProviderFor(StudyResultViewModel)
final studyResultViewModelProvider = StudyResultViewModelProvider._();

/// 결과 화면의 "외움" 표시 (AD-15): 맞힌 단어를 하나씩 또는 한꺼번에 외움으로 바꾼다.
final class StudyResultViewModelProvider
    extends $AsyncNotifierProvider<StudyResultViewModel, StudyResultState> {
  /// 결과 화면의 "외움" 표시 (AD-15): 맞힌 단어를 하나씩 또는 한꺼번에 외움으로 바꾼다.
  StudyResultViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'studyResultViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$studyResultViewModelHash();

  @$internal
  @override
  StudyResultViewModel create() => StudyResultViewModel();
}

String _$studyResultViewModelHash() =>
    r'0490322559a1642437e1395447899d452d38cfee';

/// 결과 화면의 "외움" 표시 (AD-15): 맞힌 단어를 하나씩 또는 한꺼번에 외움으로 바꾼다.

abstract class _$StudyResultViewModel extends $AsyncNotifier<StudyResultState> {
  FutureOr<StudyResultState> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<StudyResultState>, StudyResultState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<StudyResultState>, StudyResultState>,
              AsyncValue<StudyResultState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
