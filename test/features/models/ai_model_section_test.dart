import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:translation_poc_app/app/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:translation_poc_app/features/models/di.dart';
import 'package:translation_poc_app/features/models/domain/entities/ai_model_status.dart';
import 'package:translation_poc_app/features/models/presentation/widgets/ai_model_section.dart';
import 'package:translation_poc_app/features/settings/di.dart';
import 'package:translation_poc_app/l10n/app_localizations.dart';

import '../../fakes.dart';

void main() {
  Future<FakeAiModelRepository> pump(
    WidgetTester tester,
    AiModelStatus status,
  ) async {
    final models = FakeAiModelRepository(status);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          aiModelRepositoryProvider.overrideWithValue(models),
          settingsRepositoryProvider.overrideWithValue(
            FakeSettingsRepository(),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          locale: const Locale('ko'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(
            body: SingleChildScrollView(child: AiModelSection()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return models;
  }

  testWidgets('모델이 없으면 받기 타일을 보이고, 누르면 확인 창에서 용량 · Wi-Fi · 남은 공간을 알려 준다', (
    tester,
  ) async {
    final models = await pump(tester, const AiModelStatus());

    expect(find.text('AI 모델 받기'), findsOneWidget);
    await tester.tap(find.text('AI 모델 받기'));
    await tester.pumpAndSettle();

    expect(find.text('AI 모델을 받을까요?'), findsOneWidget);
    expect(find.textContaining('Wi-Fi: 연결됨'), findsOneWidget);
    expect(find.textContaining('남은 저장 공간'), findsOneWidget);
    // 확인하기 전에는 받지 않는다.
    expect(models.current.phase, AiModelPhase.notInstalled);

    await tester.tap(find.text('받기'));
    await tester.pumpAndSettle();
    expect(models.current.phase, AiModelPhase.downloading);
    expect(models.lastWifiOnly, isTrue);
  });

  testWidgets('확인 창에서 취소하면 받지 않는다', (tester) async {
    final models = await pump(tester, const AiModelStatus());

    await tester.tap(find.text('AI 모델 받기'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('취소'));
    await tester.pumpAndSettle();

    expect(models.current.phase, AiModelPhase.notInstalled);
  });

  testWidgets('받은 뒤에는 버전과 삭제 타일을 보인다', (tester) async {
    await pump(
      tester,
      const AiModelStatus(
        phase: AiModelPhase.installed,
        downloadedBytes: 1133088512,
        totalBytes: 1133088512,
        installedVersion: '2026-12',
      ),
    );

    expect(find.text('AI 모델 삭제'), findsOneWidget);
    expect(find.textContaining('버전 2026-12'), findsOneWidget);
  });

  testWidgets('메모리가 모자란 기기는 켤 수 없다는 안내만 보인다', (tester) async {
    await pump(tester, const AiModelStatus(supported: false));

    expect(find.textContaining('메모리가 부족'), findsOneWidget);
    expect(find.text('AI 모델 받기'), findsNothing);
  });
}
