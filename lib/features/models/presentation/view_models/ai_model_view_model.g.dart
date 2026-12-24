// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ai_model_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// 온디바이스 번역 AI 모델 상태 (NA-27). 받는 중에는 1초마다 네이티브에서 다시 읽는다.

@ProviderFor(AiModelViewModel)
final aiModelViewModelProvider = AiModelViewModelProvider._();

/// 온디바이스 번역 AI 모델 상태 (NA-27). 받는 중에는 1초마다 네이티브에서 다시 읽는다.
final class AiModelViewModelProvider
    extends $AsyncNotifierProvider<AiModelViewModel, AiModelStatus> {
  /// 온디바이스 번역 AI 모델 상태 (NA-27). 받는 중에는 1초마다 네이티브에서 다시 읽는다.
  AiModelViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'aiModelViewModelProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$aiModelViewModelHash();

  @$internal
  @override
  AiModelViewModel create() => AiModelViewModel();
}

String _$aiModelViewModelHash() => r'ba09667c9c86a7d0c4990b8f3f695cb88dfb6740';

/// 온디바이스 번역 AI 모델 상태 (NA-27). 받는 중에는 1초마다 네이티브에서 다시 읽는다.

abstract class _$AiModelViewModel extends $AsyncNotifier<AiModelStatus> {
  FutureOr<AiModelStatus> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<AiModelStatus>, AiModelStatus>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<AiModelStatus>, AiModelStatus>,
              AsyncValue<AiModelStatus>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
