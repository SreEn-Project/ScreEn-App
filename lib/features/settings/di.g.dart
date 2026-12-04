// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'di.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(settingsRepository)
final settingsRepositoryProvider = SettingsRepositoryProvider._();

final class SettingsRepositoryProvider
    extends
        $FunctionalProvider<
          SettingsRepository,
          SettingsRepository,
          SettingsRepository
        >
    with $Provider<SettingsRepository> {
  SettingsRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'settingsRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$settingsRepositoryHash();

  @$internal
  @override
  $ProviderElement<SettingsRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SettingsRepository create(Ref ref) {
    return settingsRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SettingsRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SettingsRepository>(value),
    );
  }
}

String _$settingsRepositoryHash() =>
    r'f03c71b2908406000a06d82382b6ca2cd990c261';

@ProviderFor(getSettings)
final getSettingsProvider = GetSettingsProvider._();

final class GetSettingsProvider
    extends $FunctionalProvider<GetSettings, GetSettings, GetSettings>
    with $Provider<GetSettings> {
  GetSettingsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'getSettingsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$getSettingsHash();

  @$internal
  @override
  $ProviderElement<GetSettings> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GetSettings create(Ref ref) {
    return getSettings(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GetSettings value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GetSettings>(value),
    );
  }
}

String _$getSettingsHash() => r'd4d992c7e1e4fe9f455f5521a11659e65b1049d0';

@ProviderFor(watchSettings)
final watchSettingsProvider = WatchSettingsProvider._();

final class WatchSettingsProvider
    extends $FunctionalProvider<WatchSettings, WatchSettings, WatchSettings>
    with $Provider<WatchSettings> {
  WatchSettingsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'watchSettingsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$watchSettingsHash();

  @$internal
  @override
  $ProviderElement<WatchSettings> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  WatchSettings create(Ref ref) {
    return watchSettings(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WatchSettings value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WatchSettings>(value),
    );
  }
}

String _$watchSettingsHash() => r'3287ecd7fd32b46e2552b2321a960e19a6e055d5';

@ProviderFor(changeTargetLanguage)
final changeTargetLanguageProvider = ChangeTargetLanguageProvider._();

final class ChangeTargetLanguageProvider
    extends
        $FunctionalProvider<
          ChangeTargetLanguage,
          ChangeTargetLanguage,
          ChangeTargetLanguage
        >
    with $Provider<ChangeTargetLanguage> {
  ChangeTargetLanguageProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'changeTargetLanguageProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$changeTargetLanguageHash();

  @$internal
  @override
  $ProviderElement<ChangeTargetLanguage> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ChangeTargetLanguage create(Ref ref) {
    return changeTargetLanguage(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ChangeTargetLanguage value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ChangeTargetLanguage>(value),
    );
  }
}

String _$changeTargetLanguageHash() =>
    r'650c27fe23e25662f66d5ba205ec7f869eb60517';

@ProviderFor(changeEngine)
final changeEngineProvider = ChangeEngineProvider._();

final class ChangeEngineProvider
    extends $FunctionalProvider<ChangeEngine, ChangeEngine, ChangeEngine>
    with $Provider<ChangeEngine> {
  ChangeEngineProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'changeEngineProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$changeEngineHash();

  @$internal
  @override
  $ProviderElement<ChangeEngine> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ChangeEngine create(Ref ref) {
    return changeEngine(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ChangeEngine value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ChangeEngine>(value),
    );
  }
}

String _$changeEngineHash() => r'89c65625f44008c0b622a7201fbe13bca7e54937';

@ProviderFor(changeCaptureMode)
final changeCaptureModeProvider = ChangeCaptureModeProvider._();

final class ChangeCaptureModeProvider
    extends
        $FunctionalProvider<
          ChangeCaptureMode,
          ChangeCaptureMode,
          ChangeCaptureMode
        >
    with $Provider<ChangeCaptureMode> {
  ChangeCaptureModeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'changeCaptureModeProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$changeCaptureModeHash();

  @$internal
  @override
  $ProviderElement<ChangeCaptureMode> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ChangeCaptureMode create(Ref ref) {
    return changeCaptureMode(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ChangeCaptureMode value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ChangeCaptureMode>(value),
    );
  }
}

String _$changeCaptureModeHash() => r'17f2063b1786fc79f09c86578fba69ad10f1fa05';

@ProviderFor(changeDisplayMode)
final changeDisplayModeProvider = ChangeDisplayModeProvider._();

final class ChangeDisplayModeProvider
    extends
        $FunctionalProvider<
          ChangeDisplayMode,
          ChangeDisplayMode,
          ChangeDisplayMode
        >
    with $Provider<ChangeDisplayMode> {
  ChangeDisplayModeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'changeDisplayModeProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$changeDisplayModeHash();

  @$internal
  @override
  $ProviderElement<ChangeDisplayMode> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ChangeDisplayMode create(Ref ref) {
    return changeDisplayMode(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ChangeDisplayMode value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ChangeDisplayMode>(value),
    );
  }
}

String _$changeDisplayModeHash() => r'7c08b997249b45a869d90a0e85d1ef0dc02bb047';

@ProviderFor(changeQuickLanguages)
final changeQuickLanguagesProvider = ChangeQuickLanguagesProvider._();

final class ChangeQuickLanguagesProvider
    extends
        $FunctionalProvider<
          ChangeQuickLanguages,
          ChangeQuickLanguages,
          ChangeQuickLanguages
        >
    with $Provider<ChangeQuickLanguages> {
  ChangeQuickLanguagesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'changeQuickLanguagesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$changeQuickLanguagesHash();

  @$internal
  @override
  $ProviderElement<ChangeQuickLanguages> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ChangeQuickLanguages create(Ref ref) {
    return changeQuickLanguages(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ChangeQuickLanguages value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ChangeQuickLanguages>(value),
    );
  }
}

String _$changeQuickLanguagesHash() =>
    r'a4e5afa9e6c08f9a671e9148cb3134d6a50deb5f';

@ProviderFor(changeAutoTranslate)
final changeAutoTranslateProvider = ChangeAutoTranslateProvider._();

final class ChangeAutoTranslateProvider
    extends
        $FunctionalProvider<
          ChangeAutoTranslate,
          ChangeAutoTranslate,
          ChangeAutoTranslate
        >
    with $Provider<ChangeAutoTranslate> {
  ChangeAutoTranslateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'changeAutoTranslateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$changeAutoTranslateHash();

  @$internal
  @override
  $ProviderElement<ChangeAutoTranslate> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ChangeAutoTranslate create(Ref ref) {
    return changeAutoTranslate(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ChangeAutoTranslate value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ChangeAutoTranslate>(value),
    );
  }
}

String _$changeAutoTranslateHash() =>
    r'4de9cc03ef32ef9ed3677ad8f5465829134fe13c';

@ProviderFor(changeAutoShowDelay)
final changeAutoShowDelayProvider = ChangeAutoShowDelayProvider._();

final class ChangeAutoShowDelayProvider
    extends
        $FunctionalProvider<
          ChangeAutoShowDelay,
          ChangeAutoShowDelay,
          ChangeAutoShowDelay
        >
    with $Provider<ChangeAutoShowDelay> {
  ChangeAutoShowDelayProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'changeAutoShowDelayProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$changeAutoShowDelayHash();

  @$internal
  @override
  $ProviderElement<ChangeAutoShowDelay> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ChangeAutoShowDelay create(Ref ref) {
    return changeAutoShowDelay(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ChangeAutoShowDelay value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ChangeAutoShowDelay>(value),
    );
  }
}

String _$changeAutoShowDelayHash() =>
    r'194fbd87c4a01785b6c51d7b360504d206b47cf5';

@ProviderFor(changeHideAfterInteraction)
final changeHideAfterInteractionProvider =
    ChangeHideAfterInteractionProvider._();

final class ChangeHideAfterInteractionProvider
    extends
        $FunctionalProvider<
          ChangeHideAfterInteraction,
          ChangeHideAfterInteraction,
          ChangeHideAfterInteraction
        >
    with $Provider<ChangeHideAfterInteraction> {
  ChangeHideAfterInteractionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'changeHideAfterInteractionProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$changeHideAfterInteractionHash();

  @$internal
  @override
  $ProviderElement<ChangeHideAfterInteraction> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ChangeHideAfterInteraction create(Ref ref) {
    return changeHideAfterInteraction(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ChangeHideAfterInteraction value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ChangeHideAfterInteraction>(value),
    );
  }
}

String _$changeHideAfterInteractionHash() =>
    r'3dc75206567d2be8ac5ea28c83f15df369c83f47';

@ProviderFor(changeWifiOnlyModelDownload)
final changeWifiOnlyModelDownloadProvider =
    ChangeWifiOnlyModelDownloadProvider._();

final class ChangeWifiOnlyModelDownloadProvider
    extends
        $FunctionalProvider<
          ChangeWifiOnlyModelDownload,
          ChangeWifiOnlyModelDownload,
          ChangeWifiOnlyModelDownload
        >
    with $Provider<ChangeWifiOnlyModelDownload> {
  ChangeWifiOnlyModelDownloadProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'changeWifiOnlyModelDownloadProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$changeWifiOnlyModelDownloadHash();

  @$internal
  @override
  $ProviderElement<ChangeWifiOnlyModelDownload> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ChangeWifiOnlyModelDownload create(Ref ref) {
    return changeWifiOnlyModelDownload(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ChangeWifiOnlyModelDownload value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ChangeWifiOnlyModelDownload>(value),
    );
  }
}

String _$changeWifiOnlyModelDownloadHash() =>
    r'45061ee76189705e10557806ddfe4968d843ca89';

@ProviderFor(changeButtonSize)
final changeButtonSizeProvider = ChangeButtonSizeProvider._();

final class ChangeButtonSizeProvider
    extends
        $FunctionalProvider<
          ChangeButtonSize,
          ChangeButtonSize,
          ChangeButtonSize
        >
    with $Provider<ChangeButtonSize> {
  ChangeButtonSizeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'changeButtonSizeProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$changeButtonSizeHash();

  @$internal
  @override
  $ProviderElement<ChangeButtonSize> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ChangeButtonSize create(Ref ref) {
    return changeButtonSize(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ChangeButtonSize value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ChangeButtonSize>(value),
    );
  }
}

String _$changeButtonSizeHash() => r'f69779f5aaa4ff0c642e75671dde45c0830b130f';

@ProviderFor(changeButtonOpacity)
final changeButtonOpacityProvider = ChangeButtonOpacityProvider._();

final class ChangeButtonOpacityProvider
    extends
        $FunctionalProvider<
          ChangeButtonOpacity,
          ChangeButtonOpacity,
          ChangeButtonOpacity
        >
    with $Provider<ChangeButtonOpacity> {
  ChangeButtonOpacityProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'changeButtonOpacityProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$changeButtonOpacityHash();

  @$internal
  @override
  $ProviderElement<ChangeButtonOpacity> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ChangeButtonOpacity create(Ref ref) {
    return changeButtonOpacity(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ChangeButtonOpacity value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ChangeButtonOpacity>(value),
    );
  }
}

String _$changeButtonOpacityHash() =>
    r'c705b5824b4cd57596331908a92f6fa7e6182b5d';

@ProviderFor(resetFixedRegion)
final resetFixedRegionProvider = ResetFixedRegionProvider._();

final class ResetFixedRegionProvider
    extends
        $FunctionalProvider<
          ResetFixedRegion,
          ResetFixedRegion,
          ResetFixedRegion
        >
    with $Provider<ResetFixedRegion> {
  ResetFixedRegionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'resetFixedRegionProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$resetFixedRegionHash();

  @$internal
  @override
  $ProviderElement<ResetFixedRegion> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ResetFixedRegion create(Ref ref) {
    return resetFixedRegion(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ResetFixedRegion value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ResetFixedRegion>(value),
    );
  }
}

String _$resetFixedRegionHash() => r'760edf4187d76541bb648465dd3763e5d5f28992';

@ProviderFor(changeAgeConfirmed)
final changeAgeConfirmedProvider = ChangeAgeConfirmedProvider._();

final class ChangeAgeConfirmedProvider
    extends
        $FunctionalProvider<
          ChangeAgeConfirmed,
          ChangeAgeConfirmed,
          ChangeAgeConfirmed
        >
    with $Provider<ChangeAgeConfirmed> {
  ChangeAgeConfirmedProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'changeAgeConfirmedProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$changeAgeConfirmedHash();

  @$internal
  @override
  $ProviderElement<ChangeAgeConfirmed> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ChangeAgeConfirmed create(Ref ref) {
    return changeAgeConfirmed(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ChangeAgeConfirmed value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ChangeAgeConfirmed>(value),
    );
  }
}

String _$changeAgeConfirmedHash() =>
    r'828720be31184a24deaaa3a3655513feafcd7244';

@ProviderFor(changeAiTone)
final changeAiToneProvider = ChangeAiToneProvider._();

final class ChangeAiToneProvider
    extends $FunctionalProvider<ChangeAiTone, ChangeAiTone, ChangeAiTone>
    with $Provider<ChangeAiTone> {
  ChangeAiToneProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'changeAiToneProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$changeAiToneHash();

  @$internal
  @override
  $ProviderElement<ChangeAiTone> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ChangeAiTone create(Ref ref) {
    return changeAiTone(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ChangeAiTone value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ChangeAiTone>(value),
    );
  }
}

String _$changeAiToneHash() => r'234e610631216cba0623731038734bb1976699bc';

@ProviderFor(changeGlossary)
final changeGlossaryProvider = ChangeGlossaryProvider._();

final class ChangeGlossaryProvider
    extends $FunctionalProvider<ChangeGlossary, ChangeGlossary, ChangeGlossary>
    with $Provider<ChangeGlossary> {
  ChangeGlossaryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'changeGlossaryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$changeGlossaryHash();

  @$internal
  @override
  $ProviderElement<ChangeGlossary> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ChangeGlossary create(Ref ref) {
    return changeGlossary(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ChangeGlossary value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ChangeGlossary>(value),
    );
  }
}

String _$changeGlossaryHash() => r'44cef35e1ed96eb3dc9315d6cae6f15179ab6626';

@ProviderFor(completeOnboarding)
final completeOnboardingProvider = CompleteOnboardingProvider._();

final class CompleteOnboardingProvider
    extends
        $FunctionalProvider<
          CompleteOnboarding,
          CompleteOnboarding,
          CompleteOnboarding
        >
    with $Provider<CompleteOnboarding> {
  CompleteOnboardingProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'completeOnboardingProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$completeOnboardingHash();

  @$internal
  @override
  $ProviderElement<CompleteOnboarding> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  CompleteOnboarding create(Ref ref) {
    return completeOnboarding(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CompleteOnboarding value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CompleteOnboarding>(value),
    );
  }
}

String _$completeOnboardingHash() =>
    r'7a8d915553a3367122f68b7538ecac8b8f77e58d';

@ProviderFor(getApiKey)
final getApiKeyProvider = GetApiKeyProvider._();

final class GetApiKeyProvider
    extends $FunctionalProvider<GetApiKey, GetApiKey, GetApiKey>
    with $Provider<GetApiKey> {
  GetApiKeyProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'getApiKeyProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$getApiKeyHash();

  @$internal
  @override
  $ProviderElement<GetApiKey> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GetApiKey create(Ref ref) {
    return getApiKey(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GetApiKey value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GetApiKey>(value),
    );
  }
}

String _$getApiKeyHash() => r'44271899c1303a075405ec754a451eb409f46c31';

@ProviderFor(saveApiKey)
final saveApiKeyProvider = SaveApiKeyProvider._();

final class SaveApiKeyProvider
    extends $FunctionalProvider<SaveApiKey, SaveApiKey, SaveApiKey>
    with $Provider<SaveApiKey> {
  SaveApiKeyProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'saveApiKeyProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$saveApiKeyHash();

  @$internal
  @override
  $ProviderElement<SaveApiKey> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SaveApiKey create(Ref ref) {
    return saveApiKey(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SaveApiKey value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SaveApiKey>(value),
    );
  }
}

String _$saveApiKeyHash() => r'340e44a8a2f98d01e9eb440cc302980eb1f7a64a';

@ProviderFor(clearApiKey)
final clearApiKeyProvider = ClearApiKeyProvider._();

final class ClearApiKeyProvider
    extends $FunctionalProvider<ClearApiKey, ClearApiKey, ClearApiKey>
    with $Provider<ClearApiKey> {
  ClearApiKeyProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'clearApiKeyProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$clearApiKeyHash();

  @$internal
  @override
  $ProviderElement<ClearApiKey> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ClearApiKey create(Ref ref) {
    return clearApiKey(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ClearApiKey value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ClearApiKey>(value),
    );
  }
}

String _$clearApiKeyHash() => r'43276c5c97ef3c2839c5ce5c440db5c4a1723cef';

@ProviderFor(testApiKey)
final testApiKeyProvider = TestApiKeyProvider._();

final class TestApiKeyProvider
    extends $FunctionalProvider<TestApiKey, TestApiKey, TestApiKey>
    with $Provider<TestApiKey> {
  TestApiKeyProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'testApiKeyProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$testApiKeyHash();

  @$internal
  @override
  $ProviderElement<TestApiKey> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  TestApiKey create(Ref ref) {
    return testApiKey(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TestApiKey value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TestApiKey>(value),
    );
  }
}

String _$testApiKeyHash() => r'a1a176b88b94790b83824267ed2566ce95ef6b7f';

@ProviderFor(isApiKeyPinEnabled)
final isApiKeyPinEnabledProvider = IsApiKeyPinEnabledProvider._();

final class IsApiKeyPinEnabledProvider
    extends
        $FunctionalProvider<
          IsApiKeyPinEnabled,
          IsApiKeyPinEnabled,
          IsApiKeyPinEnabled
        >
    with $Provider<IsApiKeyPinEnabled> {
  IsApiKeyPinEnabledProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'isApiKeyPinEnabledProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$isApiKeyPinEnabledHash();

  @$internal
  @override
  $ProviderElement<IsApiKeyPinEnabled> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  IsApiKeyPinEnabled create(Ref ref) {
    return isApiKeyPinEnabled(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(IsApiKeyPinEnabled value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<IsApiKeyPinEnabled>(value),
    );
  }
}

String _$isApiKeyPinEnabledHash() =>
    r'f37a0fc569ee2db52ec1a9e9bc824c832b9fab4d';

@ProviderFor(verifyApiKeyPin)
final verifyApiKeyPinProvider = VerifyApiKeyPinProvider._();

final class VerifyApiKeyPinProvider
    extends
        $FunctionalProvider<VerifyApiKeyPin, VerifyApiKeyPin, VerifyApiKeyPin>
    with $Provider<VerifyApiKeyPin> {
  VerifyApiKeyPinProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'verifyApiKeyPinProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$verifyApiKeyPinHash();

  @$internal
  @override
  $ProviderElement<VerifyApiKeyPin> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  VerifyApiKeyPin create(Ref ref) {
    return verifyApiKeyPin(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(VerifyApiKeyPin value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<VerifyApiKeyPin>(value),
    );
  }
}

String _$verifyApiKeyPinHash() => r'e678469da2974c1f793699b9bbc3ca7f992e465c';

@ProviderFor(setApiKeyPin)
final setApiKeyPinProvider = SetApiKeyPinProvider._();

final class SetApiKeyPinProvider
    extends $FunctionalProvider<SetApiKeyPin, SetApiKeyPin, SetApiKeyPin>
    with $Provider<SetApiKeyPin> {
  SetApiKeyPinProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'setApiKeyPinProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$setApiKeyPinHash();

  @$internal
  @override
  $ProviderElement<SetApiKeyPin> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SetApiKeyPin create(Ref ref) {
    return setApiKeyPin(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SetApiKeyPin value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SetApiKeyPin>(value),
    );
  }
}

String _$setApiKeyPinHash() => r'5c8498a3802c74ec43abd1d1220ab23b3bf15401';

@ProviderFor(clearApiKeyPin)
final clearApiKeyPinProvider = ClearApiKeyPinProvider._();

final class ClearApiKeyPinProvider
    extends $FunctionalProvider<ClearApiKeyPin, ClearApiKeyPin, ClearApiKeyPin>
    with $Provider<ClearApiKeyPin> {
  ClearApiKeyPinProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'clearApiKeyPinProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$clearApiKeyPinHash();

  @$internal
  @override
  $ProviderElement<ClearApiKeyPin> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ClearApiKeyPin create(Ref ref) {
    return clearApiKeyPin(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ClearApiKeyPin value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ClearApiKeyPin>(value),
    );
  }
}

String _$clearApiKeyPinHash() => r'cbd73534b77ee9f0feffc808d2270115f9899cd7';

@ProviderFor(resetApiKeyProtection)
final resetApiKeyProtectionProvider = ResetApiKeyProtectionProvider._();

final class ResetApiKeyProtectionProvider
    extends
        $FunctionalProvider<
          ResetApiKeyProtection,
          ResetApiKeyProtection,
          ResetApiKeyProtection
        >
    with $Provider<ResetApiKeyProtection> {
  ResetApiKeyProtectionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'resetApiKeyProtectionProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$resetApiKeyProtectionHash();

  @$internal
  @override
  $ProviderElement<ResetApiKeyProtection> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ResetApiKeyProtection create(Ref ref) {
    return resetApiKeyProtection(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ResetApiKeyProtection value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ResetApiKeyProtection>(value),
    );
  }
}

String _$resetApiKeyProtectionHash() =>
    r'be8aa27a6e27b674a763eeff4577da4fbd6bc782';

@ProviderFor(changeSourceLanguage)
final changeSourceLanguageProvider = ChangeSourceLanguageProvider._();

final class ChangeSourceLanguageProvider
    extends
        $FunctionalProvider<
          ChangeSourceLanguage,
          ChangeSourceLanguage,
          ChangeSourceLanguage
        >
    with $Provider<ChangeSourceLanguage> {
  ChangeSourceLanguageProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'changeSourceLanguageProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$changeSourceLanguageHash();

  @$internal
  @override
  $ProviderElement<ChangeSourceLanguage> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ChangeSourceLanguage create(Ref ref) {
    return changeSourceLanguage(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ChangeSourceLanguage value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ChangeSourceLanguage>(value),
    );
  }
}

String _$changeSourceLanguageHash() =>
    r'a5095efaa408300cdfbdb3cf095010ea2bfd5387';

@ProviderFor(changeNativeTheme)
final changeNativeThemeProvider = ChangeNativeThemeProvider._();

final class ChangeNativeThemeProvider
    extends
        $FunctionalProvider<
          ChangeNativeTheme,
          ChangeNativeTheme,
          ChangeNativeTheme
        >
    with $Provider<ChangeNativeTheme> {
  ChangeNativeThemeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'changeNativeThemeProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$changeNativeThemeHash();

  @$internal
  @override
  $ProviderElement<ChangeNativeTheme> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ChangeNativeTheme create(Ref ref) {
    return changeNativeTheme(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ChangeNativeTheme value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ChangeNativeTheme>(value),
    );
  }
}

String _$changeNativeThemeHash() => r'74756e4dee74f2ee9975ff9284a87726a1daed56';

@ProviderFor(changeSaveHistory)
final changeSaveHistoryProvider = ChangeSaveHistoryProvider._();

final class ChangeSaveHistoryProvider
    extends
        $FunctionalProvider<
          ChangeSaveHistory,
          ChangeSaveHistory,
          ChangeSaveHistory
        >
    with $Provider<ChangeSaveHistory> {
  ChangeSaveHistoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'changeSaveHistoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$changeSaveHistoryHash();

  @$internal
  @override
  $ProviderElement<ChangeSaveHistory> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ChangeSaveHistory create(Ref ref) {
    return changeSaveHistory(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ChangeSaveHistory value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ChangeSaveHistory>(value),
    );
  }
}

String _$changeSaveHistoryHash() => r'78057564c71d25daf868830b443cab74a2a2fb98';

@ProviderFor(changeEngineOrder)
final changeEngineOrderProvider = ChangeEngineOrderProvider._();

final class ChangeEngineOrderProvider
    extends
        $FunctionalProvider<
          ChangeEngineOrder,
          ChangeEngineOrder,
          ChangeEngineOrder
        >
    with $Provider<ChangeEngineOrder> {
  ChangeEngineOrderProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'changeEngineOrderProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$changeEngineOrderHash();

  @$internal
  @override
  $ProviderElement<ChangeEngineOrder> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ChangeEngineOrder create(Ref ref) {
    return changeEngineOrder(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ChangeEngineOrder value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ChangeEngineOrder>(value),
    );
  }
}

String _$changeEngineOrderHash() => r'0697dcfba43344a751a2fa90d895d21f37e3da0e';

@ProviderFor(changeEngineEnabled)
final changeEngineEnabledProvider = ChangeEngineEnabledProvider._();

final class ChangeEngineEnabledProvider
    extends
        $FunctionalProvider<
          ChangeEngineEnabled,
          ChangeEngineEnabled,
          ChangeEngineEnabled
        >
    with $Provider<ChangeEngineEnabled> {
  ChangeEngineEnabledProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'changeEngineEnabledProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$changeEngineEnabledHash();

  @$internal
  @override
  $ProviderElement<ChangeEngineEnabled> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ChangeEngineEnabled create(Ref ref) {
    return changeEngineEnabled(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ChangeEngineEnabled value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ChangeEngineEnabled>(value),
    );
  }
}

String _$changeEngineEnabledHash() =>
    r'da69f74cd528cd598ff64cc73dc37261a523c2e5';

@ProviderFor(getCacheSize)
final getCacheSizeProvider = GetCacheSizeProvider._();

final class GetCacheSizeProvider
    extends $FunctionalProvider<GetCacheSize, GetCacheSize, GetCacheSize>
    with $Provider<GetCacheSize> {
  GetCacheSizeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'getCacheSizeProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$getCacheSizeHash();

  @$internal
  @override
  $ProviderElement<GetCacheSize> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GetCacheSize create(Ref ref) {
    return getCacheSize(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GetCacheSize value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GetCacheSize>(value),
    );
  }
}

String _$getCacheSizeHash() => r'cd32252816868e1a6b057b0b139c079507e83fa3';

@ProviderFor(clearCache)
final clearCacheProvider = ClearCacheProvider._();

final class ClearCacheProvider
    extends $FunctionalProvider<ClearCache, ClearCache, ClearCache>
    with $Provider<ClearCache> {
  ClearCacheProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'clearCacheProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$clearCacheHash();

  @$internal
  @override
  $ProviderElement<ClearCache> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ClearCache create(Ref ref) {
    return clearCache(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ClearCache value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ClearCache>(value),
    );
  }
}

String _$clearCacheHash() => r'8fb657ec1b309de8963b75f6cf220017009b44ff';
