// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'engine_order_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// 지금 쓸 수 있는 AI 엔진: Gemma는 모델을 받아 둬야, Gemini · Groq는 연령 확인(FL-09)과 키가 있어야 한다.

@ProviderFor(readyAiEngines)
final readyAiEnginesProvider = ReadyAiEnginesProvider._();

/// 지금 쓸 수 있는 AI 엔진: Gemma는 모델을 받아 둬야, Gemini · Groq는 연령 확인(FL-09)과 키가 있어야 한다.

final class ReadyAiEnginesProvider
    extends
        $FunctionalProvider<Set<EngineType>, Set<EngineType>, Set<EngineType>>
    with $Provider<Set<EngineType>> {
  /// 지금 쓸 수 있는 AI 엔진: Gemma는 모델을 받아 둬야, Gemini · Groq는 연령 확인(FL-09)과 키가 있어야 한다.
  ReadyAiEnginesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'readyAiEnginesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$readyAiEnginesHash();

  @$internal
  @override
  $ProviderElement<Set<EngineType>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Set<EngineType> create(Ref ref) {
    return readyAiEngines(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Set<EngineType> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Set<EngineType>>(value),
    );
  }
}

String _$readyAiEnginesHash() => r'74c690f4a691d9038a3047d9c370c53a0e4f4672';

/// AI 엔진 우선순위 (시안 "사용할 엔진"). 순서를 바꾸면 쓸 수 있는 맨 위 엔진을 1순위로 고른다.
/// 쓸 수 있는 AI 엔진이 없으면 ML Kit만 쓴다.

@ProviderFor(EngineOrderViewModel)
final engineOrderViewModelProvider = EngineOrderViewModelProvider._();

/// AI 엔진 우선순위 (시안 "사용할 엔진"). 순서를 바꾸면 쓸 수 있는 맨 위 엔진을 1순위로 고른다.
/// 쓸 수 있는 AI 엔진이 없으면 ML Kit만 쓴다.
final class EngineOrderViewModelProvider
    extends $StreamNotifierProvider<EngineOrderViewModel, List<EngineType>> {
  /// AI 엔진 우선순위 (시안 "사용할 엔진"). 순서를 바꾸면 쓸 수 있는 맨 위 엔진을 1순위로 고른다.
  /// 쓸 수 있는 AI 엔진이 없으면 ML Kit만 쓴다.
  EngineOrderViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'engineOrderViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$engineOrderViewModelHash();

  @$internal
  @override
  EngineOrderViewModel create() => EngineOrderViewModel();
}

String _$engineOrderViewModelHash() =>
    r'7fd368aadcfb0d06e9be14f8ceb583713b4d7a43';

/// AI 엔진 우선순위 (시안 "사용할 엔진"). 순서를 바꾸면 쓸 수 있는 맨 위 엔진을 1순위로 고른다.
/// 쓸 수 있는 AI 엔진이 없으면 ML Kit만 쓴다.

abstract class _$EngineOrderViewModel
    extends $StreamNotifier<List<EngineType>> {
  Stream<List<EngineType>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<List<EngineType>>, List<EngineType>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<EngineType>>, List<EngineType>>,
              AsyncValue<List<EngineType>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
