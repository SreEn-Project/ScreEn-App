import '../../../../core/bridge/translator_api.g.dart' as pigeon;
import '../../domain/entities/app_theme_choice.dart';
import '../../domain/entities/translator_settings.dart';
import '../../domain/repositories/settings_repository.dart';
import '../datasources/settings_native_data_source.dart';
import '../mappers/settings_mapper.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  const SettingsRepositoryImpl(this._dataSource);

  final SettingsNativeDataSource _dataSource;

  @override
  Future<TranslatorSettings> load() async =>
      (await _dataSource.getSettings()).toEntity();

  @override
  Stream<TranslatorSettings> watch() =>
      _dataSource.watchSettings().map((settings) => settings.toEntity());

  @override
  Future<void> setTargetLanguage(String languageCode) =>
      _dataSource.setTargetLanguage(languageCode);

  @override
  Future<void> setSourceLanguage(String languageCode) =>
      _dataSource.setSourceLanguage(languageCode);

  @override
  Future<void> setSaveHistory(bool enabled) =>
      _dataSource.setSaveHistory(enabled);

  @override
  Future<void> setTheme(AppThemeChoice theme) =>
      _dataSource.setTheme(switch (theme) {
        AppThemeChoice.system => pigeon.ThemeSetting.system,
        AppThemeChoice.light => pigeon.ThemeSetting.light,
        AppThemeChoice.dark => pigeon.ThemeSetting.dark,
      });

  @override
  Future<void> setEngineOrder(List<EngineType> order) =>
      _dataSource.setEngineOrder([for (final e in order) e.toPigeon()]);

  @override
  Future<void> setEngineEnabled(EngineType engine, bool enabled) =>
      _dataSource.setEngineEnabled(engine.toPigeon(), enabled);

  @override
  Future<int> cacheBytes() => _dataSource.getCacheBytes();

  @override
  Future<void> clearCache() => _dataSource.clearCache();

  @override
  Future<void> setEngine(EngineType engine) =>
      _dataSource.setEngine(engine.toPigeon());

  @override
  Future<void> setCaptureMode(CaptureMode mode) =>
      _dataSource.setCaptureMode(mode.toPigeon());

  @override
  Future<void> setDisplayMode(DisplayMode mode) =>
      _dataSource.setDisplayMode(mode.toPigeon());

  @override
  Future<void> setQuickLanguages(List<String> languageCodes) =>
      _dataSource.setQuickLanguages(languageCodes);

  @override
  Future<void> setAutoTranslate(bool enabled) =>
      _dataSource.setAutoTranslate(enabled);

  @override
  Future<void> setAutoShowDelayMs(int ms) => _dataSource.setAutoShowDelayMs(ms);

  @override
  Future<void> setHideAfterInteractionMs(int ms) =>
      _dataSource.setHideAfterInteractionMs(ms);

  @override
  Future<void> setWifiOnlyModelDownload(bool enabled) =>
      _dataSource.setWifiOnlyModelDownload(enabled);

  @override
  Future<void> setButtonSizeDp(int dp) => _dataSource.setButtonSizeDp(dp);

  @override
  Future<void> setButtonOpacityPercent(int percent) =>
      _dataSource.setButtonOpacityPercent(percent);

  @override
  Future<void> resetFixedRegion() => _dataSource.resetFixedRegion();

  @override
  Future<void> setOnboardingCompleted(bool completed) =>
      _dataSource.setOnboardingCompleted(completed);

  @override
  Future<void> setAgeConfirmed(bool confirmed) =>
      _dataSource.setAgeConfirmed(confirmed);

  @override
  Future<void> setAiTone(AiTone tone) => _dataSource.setAiTone(tone.toPigeon());

  @override
  Future<void> setGlossary(List<GlossaryEntry> entries) =>
      _dataSource.setGlossary([for (final e in entries) e.toPigeon()]);

  @override
  Future<String?> getApiKey(EngineType engine) =>
      _dataSource.getApiKey(engine.toPigeon());

  @override
  Future<void> setApiKey(EngineType engine, String apiKey) =>
      _dataSource.setApiKey(engine.toPigeon(), apiKey);

  @override
  Future<void> clearApiKey(EngineType engine) =>
      _dataSource.clearApiKey(engine.toPigeon());

  @override
  Future<String?> testApiKey(EngineType engine, String apiKey) =>
      _dataSource.testApiKey(engine.toPigeon(), apiKey);

  @override
  Future<bool> isApiKeyPinEnabled() => _dataSource.isApiKeyPinEnabled();

  @override
  Future<bool> verifyApiKeyPin(String pin) => _dataSource.verifyApiKeyPin(pin);

  @override
  Future<bool> setApiKeyPin(String newPin, String? currentPin) =>
      _dataSource.setApiKeyPin(newPin, currentPin);

  @override
  Future<bool> clearApiKeyPin(String currentPin) =>
      _dataSource.clearApiKeyPin(currentPin);

  @override
  Future<void> resetApiKeyProtection() => _dataSource.resetApiKeyProtection();
}
