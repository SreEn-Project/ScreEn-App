import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:translation_poc_app/core/ui/ui.dart';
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

  testWidgets('사용할 엔진: ML Kit도 순서에 들어가고, 준비 안 된 AI는 흐리게 보인다', (tester) async {
    final settings = FakeSettingsRepository(
      const TranslatorSettings(
        engineOrder: [
          EngineType.groq,
          EngineType.mlKit,
          EngineType.gemini,
          EngineType.gemma,
        ],
      ),
    );
    await _open(tester, settings, AppRoutes.engines);

    final groq = tester.getTopLeft(find.text('Groq')).dy;
    final mlKit = tester.getTopLeft(find.text('ML Kit')).dy;
    final gemini = tester.getTopLeft(find.text('Gemini')).dy;
    expect(groq < mlKit && mlKit < gemini, isTrue);
    expect(find.text('항상 사용'), findsOneWidget);
    // 키도 모델도 없으니 AI 세 줄이 흐리고 스위치가 없다.
    expect(
      find.byWidgetPredicate((w) => w is Opacity && w.opacity == 0.45),
      findsNWidgets(3),
    );
    expect(find.byType(AppSwitch), findsNothing);
  });

  testWidgets('사용할 엔진: 준비된 AI는 스위치로 끄고, 누르면 1순위가 되며 켜진다', (tester) async {
    final settings = FakeSettingsRepository(
      const TranslatorSettings(ageConfirmed: true),
    )..apiKey = 'key';
    await _open(tester, settings, AppRoutes.engines);

    expect(find.byType(AppSwitch), findsOneWidget);
    await tester.tap(find.byType(AppSwitch));
    await tester.pumpAndSettle();
    expect(settings.settings.disabledEngines, {EngineType.gemini});
    expect(find.text('꺼짐'), findsOneWidget);

    await tester.tap(find.text('Gemini'));
    await tester.pumpAndSettle();
    expect(settings.settings.engineOrder.first, EngineType.gemini);
    expect(settings.settings.disabledEngines, isEmpty);
  });
}
