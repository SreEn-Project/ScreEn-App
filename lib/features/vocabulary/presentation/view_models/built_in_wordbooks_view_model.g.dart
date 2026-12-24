// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'built_in_wordbooks_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// 받을 수 있는 기본 제공 단어장 목록 (AD-24). 받았는지 · 외운 수는 단어장 목록(`Wordbook.builtInId`)에서 본다.

@ProviderFor(builtInWordbooks)
final builtInWordbooksProvider = BuiltInWordbooksProvider._();

/// 받을 수 있는 기본 제공 단어장 목록 (AD-24). 받았는지 · 외운 수는 단어장 목록(`Wordbook.builtInId`)에서 본다.

final class BuiltInWordbooksProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<BuiltInWordbook>>,
          List<BuiltInWordbook>,
          FutureOr<List<BuiltInWordbook>>
        >
    with
        $FutureModifier<List<BuiltInWordbook>>,
        $FutureProvider<List<BuiltInWordbook>> {
  /// 받을 수 있는 기본 제공 단어장 목록 (AD-24). 받았는지 · 외운 수는 단어장 목록(`Wordbook.builtInId`)에서 본다.
  BuiltInWordbooksProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'builtInWordbooksProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$builtInWordbooksHash();

  @$internal
  @override
  $FutureProviderElement<List<BuiltInWordbook>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<BuiltInWordbook>> create(Ref ref) {
    return builtInWordbooks(ref);
  }
}

String _$builtInWordbooksHash() => r'fe799a8281a6508029f25fe5672506a845af43ad';

/// 지금 받는 중인 기본 제공 단어장 id. 화면을 옮겨도 이어서 보이게 계속 둔다.

@ProviderFor(BuiltInDownloads)
final builtInDownloadsProvider = BuiltInDownloadsProvider._();

/// 지금 받는 중인 기본 제공 단어장 id. 화면을 옮겨도 이어서 보이게 계속 둔다.
final class BuiltInDownloadsProvider
    extends $NotifierProvider<BuiltInDownloads, Set<String>> {
  /// 지금 받는 중인 기본 제공 단어장 id. 화면을 옮겨도 이어서 보이게 계속 둔다.
  BuiltInDownloadsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'builtInDownloadsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$builtInDownloadsHash();

  @$internal
  @override
  BuiltInDownloads create() => BuiltInDownloads();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Set<String> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Set<String>>(value),
    );
  }
}

String _$builtInDownloadsHash() => r'd0838d1100fbf76acb42495f22b53dd3f3eae73d';

/// 지금 받는 중인 기본 제공 단어장 id. 화면을 옮겨도 이어서 보이게 계속 둔다.

abstract class _$BuiltInDownloads extends $Notifier<Set<String>> {
  Set<String> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Set<String>, Set<String>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Set<String>, Set<String>>,
              Set<String>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
