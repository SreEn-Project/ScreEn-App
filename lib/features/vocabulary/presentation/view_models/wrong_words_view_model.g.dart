// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wrong_words_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// 홈 "모르는 단어" (AD-23): 최근 틀린 단어 10개.

@ProviderFor(recentWrongWords)
final recentWrongWordsProvider = RecentWrongWordsProvider._();

/// 홈 "모르는 단어" (AD-23): 최근 틀린 단어 10개.

final class RecentWrongWordsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<WrongWord>>,
          List<WrongWord>,
          FutureOr<List<WrongWord>>
        >
    with $FutureModifier<List<WrongWord>>, $FutureProvider<List<WrongWord>> {
  /// 홈 "모르는 단어" (AD-23): 최근 틀린 단어 10개.
  RecentWrongWordsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recentWrongWordsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recentWrongWordsHash();

  @$internal
  @override
  $FutureProviderElement<List<WrongWord>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<WrongWord>> create(Ref ref) {
    return recentWrongWords(ref);
  }
}

String _$recentWrongWordsHash() => r'5e29a13e6e28728ae852a457f5ca11022eee9eb0';
