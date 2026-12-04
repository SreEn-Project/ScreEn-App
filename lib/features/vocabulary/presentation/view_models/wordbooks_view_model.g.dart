// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wordbooks_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// 단어장 목록 (AD-04): 만들기 · 이름 변경 · 삭제.
/// 오버레이에서 단어를 저장해도 이 화면은 열릴 때 다시 읽는다 ([refresh]).

@ProviderFor(WordbooksViewModel)
final wordbooksViewModelProvider = WordbooksViewModelProvider._();

/// 단어장 목록 (AD-04): 만들기 · 이름 변경 · 삭제.
/// 오버레이에서 단어를 저장해도 이 화면은 열릴 때 다시 읽는다 ([refresh]).
final class WordbooksViewModelProvider
    extends $AsyncNotifierProvider<WordbooksViewModel, List<Wordbook>> {
  /// 단어장 목록 (AD-04): 만들기 · 이름 변경 · 삭제.
  /// 오버레이에서 단어를 저장해도 이 화면은 열릴 때 다시 읽는다 ([refresh]).
  WordbooksViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'wordbooksViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$wordbooksViewModelHash();

  @$internal
  @override
  WordbooksViewModel create() => WordbooksViewModel();
}

String _$wordbooksViewModelHash() =>
    r'7021668d7664e19b54ace83620908da6863d3095';

/// 단어장 목록 (AD-04): 만들기 · 이름 변경 · 삭제.
/// 오버레이에서 단어를 저장해도 이 화면은 열릴 때 다시 읽는다 ([refresh]).

abstract class _$WordbooksViewModel extends $AsyncNotifier<List<Wordbook>> {
  FutureOr<List<Wordbook>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<List<Wordbook>>, List<Wordbook>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<Wordbook>>, List<Wordbook>>,
              AsyncValue<List<Wordbook>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// 단어장 줄에서 넘겨 보여 줄 "단어 · 뜻" (단어장마다 최근 것 3개).

@ProviderFor(wordbookSamples)
final wordbookSamplesProvider = WordbookSamplesProvider._();

/// 단어장 줄에서 넘겨 보여 줄 "단어 · 뜻" (단어장마다 최근 것 3개).

final class WordbookSamplesProvider
    extends
        $FunctionalProvider<
          AsyncValue<Map<int, List<String>>>,
          Map<int, List<String>>,
          FutureOr<Map<int, List<String>>>
        >
    with
        $FutureModifier<Map<int, List<String>>>,
        $FutureProvider<Map<int, List<String>>> {
  /// 단어장 줄에서 넘겨 보여 줄 "단어 · 뜻" (단어장마다 최근 것 3개).
  WordbookSamplesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'wordbookSamplesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$wordbookSamplesHash();

  @$internal
  @override
  $FutureProviderElement<Map<int, List<String>>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Map<int, List<String>>> create(Ref ref) {
    return wordbookSamples(ref);
  }
}

String _$wordbookSamplesHash() => r'31e4f6dcc70f1e1040b2c7a31ed7234d2c9c97b7';
