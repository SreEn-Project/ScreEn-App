// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'word_search_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(WordSearchViewModel)
final wordSearchViewModelProvider = WordSearchViewModelProvider._();

final class WordSearchViewModelProvider
    extends $AsyncNotifierProvider<WordSearchViewModel, WordSearchState> {
  WordSearchViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'wordSearchViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$wordSearchViewModelHash();

  @$internal
  @override
  WordSearchViewModel create() => WordSearchViewModel();
}

String _$wordSearchViewModelHash() =>
    r'61b90f156540ca265c78b0c748a961d8ccb324a8';

abstract class _$WordSearchViewModel extends $AsyncNotifier<WordSearchState> {
  FutureOr<WordSearchState> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<WordSearchState>, WordSearchState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<WordSearchState>, WordSearchState>,
              AsyncValue<WordSearchState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
