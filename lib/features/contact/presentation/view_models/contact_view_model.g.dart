// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'contact_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// 이 빌드에서 문의를 앱 안에서 바로 보낼 수 있다 (아니면 메일 앱으로 보낸다).

@ProviderFor(contactOnline)
final contactOnlineProvider = ContactOnlineProvider._();

/// 이 빌드에서 문의를 앱 안에서 바로 보낼 수 있다 (아니면 메일 앱으로 보낸다).

final class ContactOnlineProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, FutureOr<bool>>
    with $FutureModifier<bool>, $FutureProvider<bool> {
  /// 이 빌드에서 문의를 앱 안에서 바로 보낼 수 있다 (아니면 메일 앱으로 보낸다).
  ContactOnlineProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'contactOnlineProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$contactOnlineHash();

  @$internal
  @override
  $FutureProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<bool> create(Ref ref) {
    return contactOnline(ref);
  }
}

String _$contactOnlineHash() => r'8501488ca9a5ffb0bf10f9e6660711d791a4e8b8';

@ProviderFor(ContactViewModel)
final contactViewModelProvider = ContactViewModelProvider._();

final class ContactViewModelProvider
    extends $NotifierProvider<ContactViewModel, ContactForm> {
  ContactViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'contactViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$contactViewModelHash();

  @$internal
  @override
  ContactViewModel create() => ContactViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ContactForm value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ContactForm>(value),
    );
  }
}

String _$contactViewModelHash() => r'1f22bce6d8a1e83ecdd3162a5e55427635dd4e3a';

abstract class _$ContactViewModel extends $Notifier<ContactForm> {
  ContactForm build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ContactForm, ContactForm>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ContactForm, ContactForm>,
              ContactForm,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
