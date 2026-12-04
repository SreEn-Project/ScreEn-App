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

@ProviderFor(checkOnlineInquiry)
final checkOnlineInquiryProvider = CheckOnlineInquiryProvider._();

final class CheckOnlineInquiryProvider
    extends
        $FunctionalProvider<
          CheckOnlineInquiry,
          CheckOnlineInquiry,
          CheckOnlineInquiry
        >
    with $Provider<CheckOnlineInquiry> {
  CheckOnlineInquiryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'checkOnlineInquiryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$checkOnlineInquiryHash();

  @$internal
  @override
  $ProviderElement<CheckOnlineInquiry> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  CheckOnlineInquiry create(Ref ref) {
    return checkOnlineInquiry(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CheckOnlineInquiry value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CheckOnlineInquiry>(value),
    );
  }
}

String _$checkOnlineInquiryHash() =>
    r'f9636923025f9fb540e96142c388272747198d58';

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

@ProviderFor(composeInquiryMail)
final composeInquiryMailProvider = ComposeInquiryMailProvider._();

final class ComposeInquiryMailProvider
    extends
        $FunctionalProvider<
          ComposeInquiryMail,
          ComposeInquiryMail,
          ComposeInquiryMail
        >
    with $Provider<ComposeInquiryMail> {
  ComposeInquiryMailProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'composeInquiryMailProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$composeInquiryMailHash();

  @$internal
  @override
  $ProviderElement<ComposeInquiryMail> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ComposeInquiryMail create(Ref ref) {
    return composeInquiryMail(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ComposeInquiryMail value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ComposeInquiryMail>(value),
    );
  }
}

String _$composeInquiryMailHash() =>
    r'd2c4a268ab247c250113760e90f2cc3894870a71';
