// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'contact_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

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

String _$contactViewModelHash() => r'e265ce2c0c1138e668570586a184033a20fc3965';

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
