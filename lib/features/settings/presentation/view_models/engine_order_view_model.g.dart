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

String _$readyAiEnginesHash() => r'fd07057bed6d5ca44761b62637211dbfeae69fff';

/// 실제로 1순위로 번역하는 엔진: 우선순위에서 처음 만나는 ML Kit 또는 켜져 있고 준비된 AI.

@ProviderFor(activeEngine)
final activeEngineProvider = ActiveEngineProvider._();

/// 실제로 1순위로 번역하는 엔진: 우선순위에서 처음 만나는 ML Kit 또는 켜져 있고 준비된 AI.

final class ActiveEngineProvider
    extends $FunctionalProvider<EngineType, EngineType, EngineType>
    with $Provider<EngineType> {
  /// 실제로 1순위로 번역하는 엔진: 우선순위에서 처음 만나는 ML Kit 또는 켜져 있고 준비된 AI.
  ActiveEngineProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'activeEngineProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$activeEngineHash();

  @$internal
  @override
  $ProviderElement<EngineType> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  EngineType create(Ref ref) {
    return activeEngine(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(EngineType value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<EngineType>(value),
    );
  }
}

String _$activeEngineHash() => r'8460c5b1df81f0e37bfb4bcc2c9efc7b90f5339d';

/// 번역 엔진 우선순위 (시안 "사용할 엔진"). ML Kit도 순서를 바꿀 수 있고, AI는 켜고 끌 수 있다.

@ProviderFor(EngineOrderViewModel)
final engineOrderViewModelProvider = EngineOrderViewModelProvider._();

/// 번역 엔진 우선순위 (시안 "사용할 엔진"). ML Kit도 순서를 바꿀 수 있고, AI는 켜고 끌 수 있다.
final class EngineOrderViewModelProvider
    extends $StreamNotifierProvider<EngineOrderViewModel, EnginePlan> {
  /// 번역 엔진 우선순위 (시안 "사용할 엔진"). ML Kit도 순서를 바꿀 수 있고, AI는 켜고 끌 수 있다.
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
    r'05640d8cf289223d6e35a04aad6108ee7a5bf621';

/// 번역 엔진 우선순위 (시안 "사용할 엔진"). ML Kit도 순서를 바꿀 수 있고, AI는 켜고 끌 수 있다.

abstract class _$EngineOrderViewModel extends $StreamNotifier<EnginePlan> {
  Stream<EnginePlan> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<EnginePlan>, EnginePlan>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<EnginePlan>, EnginePlan>,
              AsyncValue<EnginePlan>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
