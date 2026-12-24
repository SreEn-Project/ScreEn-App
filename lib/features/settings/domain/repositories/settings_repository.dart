import '../entities/app_theme_choice.dart';
import '../entities/translator_settings.dart';

abstract interface class SettingsRepository {
  Future<TranslatorSettings> load();

  /// 네이티브에서 설정이 바뀔 때마다 (다른 화면 · 서비스에서 바꾼 것 포함) 새 값을 낸다.
  Stream<TranslatorSettings> watch();

  Future<void> setTargetLanguage(String languageCode);
  Future<void> setCaptureMode(CaptureMode mode);
  Future<void> setDisplayMode(DisplayMode mode);
  Future<void> setQuickLanguages(List<String> languageCodes);
  Future<void> setAutoTranslate(bool enabled);
  Future<void> setAutoShowDelayMs(int ms);
  Future<void> setHideAfterInteractionMs(int ms);
  Future<void> setWifiOnlyModelDownload(bool enabled);
  Future<void> setButtonSizeDp(int dp);
  Future<void> setButtonOpacityPercent(int percent);
  Future<void> resetFixedRegion();
  Future<void> setOnboardingCompleted(bool completed);

  Future<void> setAiTone(AiTone tone);
  Future<void> setSourceLanguage(String languageCode);
  Future<void> setSaveHistory(bool enabled);

  /// 온디바이스 번역 AI 켜기 · 끄기 (NA-27).
  Future<void> setAiTranslation(bool enabled);

  /// 네이티브 화면이 쓸 테마를 넘긴다.
  Future<void> setTheme(AppThemeChoice theme);

  /// 앱 캐시 용량(바이트) · 비우기.
  Future<int> cacheBytes();
  Future<void> clearCache();
  Future<void> setGlossary(List<GlossaryEntry> entries);
}
