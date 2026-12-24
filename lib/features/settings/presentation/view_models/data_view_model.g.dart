// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'data_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// 번역 기록 저장 스위치 (NA-23). 원본은 네이티브 설정이다.

@ProviderFor(SaveHistoryViewModel)
final saveHistoryViewModelProvider = SaveHistoryViewModelProvider._();

/// 번역 기록 저장 스위치 (NA-23). 원본은 네이티브 설정이다.
final class SaveHistoryViewModelProvider
    extends $StreamNotifierProvider<SaveHistoryViewModel, bool> {
  /// 번역 기록 저장 스위치 (NA-23). 원본은 네이티브 설정이다.
  SaveHistoryViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'saveHistoryViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$saveHistoryViewModelHash();

  @$internal
  @override
  SaveHistoryViewModel create() => SaveHistoryViewModel();
}

String _$saveHistoryViewModelHash() =>
    r'59aae8a4abaae63a6cbaf47c43167c9c84042a37';

/// 번역 기록 저장 스위치 (NA-23). 원본은 네이티브 설정이다.

abstract class _$SaveHistoryViewModel extends $StreamNotifier<bool> {
  Stream<bool> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<bool>, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<bool>, bool>,
              AsyncValue<bool>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// 앱 캐시 용량 (바이트) · 비우기.

@ProviderFor(CacheViewModel)
final cacheViewModelProvider = CacheViewModelProvider._();

/// 앱 캐시 용량 (바이트) · 비우기.
final class CacheViewModelProvider
    extends $AsyncNotifierProvider<CacheViewModel, int> {
  /// 앱 캐시 용량 (바이트) · 비우기.
  CacheViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'cacheViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$cacheViewModelHash();

  @$internal
  @override
  CacheViewModel create() => CacheViewModel();
}

String _$cacheViewModelHash() => r'ce1a183a27bc92a2ace2137ccb0b3a04b66becce';

/// 앱 캐시 용량 (바이트) · 비우기.

abstract class _$CacheViewModel extends $AsyncNotifier<int> {
  FutureOr<int> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<int>, int>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<int>, int>,
              AsyncValue<int>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// 온디바이스 번역 AI 켜기 스위치 (NA-27). 원본은 네이티브 설정이다.

@ProviderFor(AiTranslationViewModel)
final aiTranslationViewModelProvider = AiTranslationViewModelProvider._();

/// 온디바이스 번역 AI 켜기 스위치 (NA-27). 원본은 네이티브 설정이다.
final class AiTranslationViewModelProvider
    extends $StreamNotifierProvider<AiTranslationViewModel, bool> {
  /// 온디바이스 번역 AI 켜기 스위치 (NA-27). 원본은 네이티브 설정이다.
  AiTranslationViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'aiTranslationViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$aiTranslationViewModelHash();

  @$internal
  @override
  AiTranslationViewModel create() => AiTranslationViewModel();
}

String _$aiTranslationViewModelHash() =>
    r'8f488e8e743842291d23b10d2cdceeffe35a7f11';

/// 온디바이스 번역 AI 켜기 스위치 (NA-27). 원본은 네이티브 설정이다.

abstract class _$AiTranslationViewModel extends $StreamNotifier<bool> {
  Stream<bool> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<bool>, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<bool>, bool>,
              AsyncValue<bool>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
