// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'di.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(contactRepository)
final contactRepositoryProvider = ContactRepositoryProvider._();

final class ContactRepositoryProvider
    extends
        $FunctionalProvider<
          ContactRepository,
          ContactRepository,
          ContactRepository
        >
    with $Provider<ContactRepository> {
  ContactRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'contactRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$contactRepositoryHash();

  @$internal
  @override
  $ProviderElement<ContactRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ContactRepository create(Ref ref) {
    return contactRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ContactRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ContactRepository>(value),
    );
  }
}

String _$contactRepositoryHash() => r'e3def79e1afdd9acad70808456ad927ea05c5693';

@ProviderFor(pickScreenshots)
final pickScreenshotsProvider = PickScreenshotsProvider._();

final class PickScreenshotsProvider
    extends
        $FunctionalProvider<PickScreenshots, PickScreenshots, PickScreenshots>
    with $Provider<PickScreenshots> {
  PickScreenshotsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pickScreenshotsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pickScreenshotsHash();

  @$internal
  @override
  $ProviderElement<PickScreenshots> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PickScreenshots create(Ref ref) {
    return pickScreenshots(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PickScreenshots value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PickScreenshots>(value),
    );
  }
}

String _$pickScreenshotsHash() => r'bedd19ccde244ecf91a311dd0424d7fc4af20159';

@ProviderFor(sendInquiry)
final sendInquiryProvider = SendInquiryProvider._();

final class SendInquiryProvider
    extends $FunctionalProvider<SendInquiry, SendInquiry, SendInquiry>
    with $Provider<SendInquiry> {
  SendInquiryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sendInquiryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sendInquiryHash();

  @$internal
  @override
  $ProviderElement<SendInquiry> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SendInquiry create(Ref ref) {
    return sendInquiry(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SendInquiry value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SendInquiry>(value),
    );
  }
}

String _$sendInquiryHash() => r'de9dbd85ade8157e2410193ee715f116f148aad8';
