import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/bridge/bridge_providers.dart';
import 'data/datasources/settings_native_data_source.dart';
import 'data/repositories/settings_repository_impl.dart';
import 'domain/repositories/settings_repository.dart';
import 'domain/usecases/settings_usecases.dart';

part 'di.g.dart';

// 설정 기능의 의존성 연결 (D-018). 테스트는 settingsRepositoryProvider를 바꿔 끼운다.

@Riverpod(keepAlive: true)
SettingsRepository settingsRepository(Ref ref) => SettingsRepositoryImpl(
  SettingsNativeDataSource(
    ref.watch(settingsHostApiProvider),
    ref.watch(translatorEventBusProvider).stream,
  ),
);

@riverpod
GetSettings getSettings(Ref ref) =>
    GetSettings(ref.watch(settingsRepositoryProvider));

@riverpod
WatchSettings watchSettings(Ref ref) =>
    WatchSettings(ref.watch(settingsRepositoryProvider));

@riverpod
ChangeTargetLanguage changeTargetLanguage(Ref ref) =>
    ChangeTargetLanguage(ref.watch(settingsRepositoryProvider));

@riverpod
ChangeEngine changeEngine(Ref ref) =>
    ChangeEngine(ref.watch(settingsRepositoryProvider));

@riverpod
ChangeCaptureMode changeCaptureMode(Ref ref) =>
    ChangeCaptureMode(ref.watch(settingsRepositoryProvider));

@riverpod
ChangeDisplayMode changeDisplayMode(Ref ref) =>
    ChangeDisplayMode(ref.watch(settingsRepositoryProvider));

@riverpod
ChangeQuickLanguages changeQuickLanguages(Ref ref) =>
    ChangeQuickLanguages(ref.watch(settingsRepositoryProvider));

@riverpod
ChangeAutoTranslate changeAutoTranslate(Ref ref) =>
    ChangeAutoTranslate(ref.watch(settingsRepositoryProvider));

@riverpod
ChangeAutoShowDelay changeAutoShowDelay(Ref ref) =>
    ChangeAutoShowDelay(ref.watch(settingsRepositoryProvider));

@riverpod
ChangeHideAfterInteraction changeHideAfterInteraction(Ref ref) =>
    ChangeHideAfterInteraction(ref.watch(settingsRepositoryProvider));

@riverpod
ChangeWifiOnlyModelDownload changeWifiOnlyModelDownload(Ref ref) =>
    ChangeWifiOnlyModelDownload(ref.watch(settingsRepositoryProvider));

@riverpod
ChangeButtonSize changeButtonSize(Ref ref) =>
    ChangeButtonSize(ref.watch(settingsRepositoryProvider));

@riverpod
ChangeButtonOpacity changeButtonOpacity(Ref ref) =>
    ChangeButtonOpacity(ref.watch(settingsRepositoryProvider));

@riverpod
ResetFixedRegion resetFixedRegion(Ref ref) =>
    ResetFixedRegion(ref.watch(settingsRepositoryProvider));

@riverpod
ChangeAgeConfirmed changeAgeConfirmed(Ref ref) =>
    ChangeAgeConfirmed(ref.watch(settingsRepositoryProvider));

@riverpod
ChangeAiTone changeAiTone(Ref ref) =>
    ChangeAiTone(ref.watch(settingsRepositoryProvider));

@riverpod
ChangeGlossary changeGlossary(Ref ref) =>
    ChangeGlossary(ref.watch(settingsRepositoryProvider));

@riverpod
CompleteOnboarding completeOnboarding(Ref ref) =>
    CompleteOnboarding(ref.watch(settingsRepositoryProvider));

@riverpod
GetApiKey getApiKey(Ref ref) =>
    GetApiKey(ref.watch(settingsRepositoryProvider));

@riverpod
SaveApiKey saveApiKey(Ref ref) =>
    SaveApiKey(ref.watch(settingsRepositoryProvider));

@riverpod
ClearApiKey clearApiKey(Ref ref) =>
    ClearApiKey(ref.watch(settingsRepositoryProvider));

@riverpod
TestApiKey testApiKey(Ref ref) =>
    TestApiKey(ref.watch(settingsRepositoryProvider));

@riverpod
IsApiKeyPinEnabled isApiKeyPinEnabled(Ref ref) =>
    IsApiKeyPinEnabled(ref.watch(settingsRepositoryProvider));

@riverpod
VerifyApiKeyPin verifyApiKeyPin(Ref ref) =>
    VerifyApiKeyPin(ref.watch(settingsRepositoryProvider));

@riverpod
SetApiKeyPin setApiKeyPin(Ref ref) =>
    SetApiKeyPin(ref.watch(settingsRepositoryProvider));

@riverpod
ClearApiKeyPin clearApiKeyPin(Ref ref) =>
    ClearApiKeyPin(ref.watch(settingsRepositoryProvider));

@riverpod
ResetApiKeyProtection resetApiKeyProtection(Ref ref) =>
    ResetApiKeyProtection(ref.watch(settingsRepositoryProvider));

@riverpod
ChangeSourceLanguage changeSourceLanguage(Ref ref) =>
    ChangeSourceLanguage(ref.watch(settingsRepositoryProvider));

@riverpod
ChangeNativeTheme changeNativeTheme(Ref ref) =>
    ChangeNativeTheme(ref.watch(settingsRepositoryProvider));

@riverpod
ChangeSaveHistory changeSaveHistory(Ref ref) =>
    ChangeSaveHistory(ref.watch(settingsRepositoryProvider));

@riverpod
ChangeEngineOrder changeEngineOrder(Ref ref) =>
    ChangeEngineOrder(ref.watch(settingsRepositoryProvider));

@riverpod
ChangeEngineEnabled changeEngineEnabled(Ref ref) =>
    ChangeEngineEnabled(ref.watch(settingsRepositoryProvider));

@riverpod
GetCacheSize getCacheSize(Ref ref) =>
    GetCacheSize(ref.watch(settingsRepositoryProvider));

@riverpod
ClearCache clearCache(Ref ref) =>
    ClearCache(ref.watch(settingsRepositoryProvider));
