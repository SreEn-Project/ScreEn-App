import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:translation_poc_app/app/router.dart';
import 'package:translation_poc_app/app/theme/app_theme.dart';
import 'package:translation_poc_app/features/settings/domain/entities/translator_settings.dart';
import 'package:translation_poc_app/l10n/app_localizations.dart';

import '../../fakes.dart';

Future<void> _open(
  WidgetTester tester,
  FakeSettingsRepository settings,
  String route,
) async {
  SharedPreferences.setMockInitialValues({});
  tester.view.physicalSize = const Size(1080, 4000);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: fakeNativeOverrides(settings: settings),
      child: MaterialApp.router(
        theme: AppTheme.light,
        locale: const Locale('ko'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: createRouter(initialLocation: route),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('설정에서 번역할 언어를 고르고 바꾸고, 기록 저장을 끈다', (tester) async {
    final settings = FakeSettingsRepository();
    await _open(tester, settings, AppRoutes.settings);

    await tester.tap(find.text('자동 감지'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(settings.settings.sourceLanguage, 'en');

    await tester.tap(find.bySemanticsLabel('언어 바꾸기'));
    await tester.pumpAndSettle();
    expect(settings.settings.sourceLanguage, 'ko');
    expect(settings.settings.targetLanguage, 'en');

    await tester.tap(find.text('기록 저장'));
    await tester.pumpAndSettle();
    expect(settings.settings.saveHistory, isFalse);
  });

  testWidgets('캐시 정리에서 비우면 용량이 0이 된다', (tester) async {
    final settings = FakeSettingsRepository();
    await _open(tester, settings, AppRoutes.cache);
    expect(find.text('128MB'), findsOneWidget);

    await tester.tap(find.text('캐시 비우기'));
    await tester.pumpAndSettle();
    expect(settings.cacheSize, 0);
    expect(find.text('0MB'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('사용할 엔진에서 우선순위가 보이고 ML Kit은 항상 마지막이다', (tester) async {
    final settings = FakeSettingsRepository(
      const TranslatorSettings(
        aiOrder: [EngineType.groq, EngineType.gemini, EngineType.gemma],
      ),
    );
    await _open(tester, settings, AppRoutes.engines);

    final groq = tester.getTopLeft(find.text('Groq')).dy;
    final gemini = tester.getTopLeft(find.text('Gemini')).dy;
    final mlKit = tester.getTopLeft(find.text('ML Kit')).dy;
    expect(groq < gemini && gemini < mlKit, isTrue);
    expect(find.text('항상 사용'), findsOneWidget);
  });
}
