import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:translation_poc_app/features/models/di.dart';
import 'package:translation_poc_app/features/models/domain/entities/ai_model_status.dart';
import 'package:translation_poc_app/features/models/domain/repositories/ai_model_repository.dart';
import 'package:translation_poc_app/features/models/presentation/view_models/ai_model_view_model.dart';
import 'package:translation_poc_app/features/settings/di.dart';
import 'package:translation_poc_app/features/settings/domain/entities/translator_settings.dart';
import 'package:translation_poc_app/features/settings/domain/repositories/settings_repository.dart';
import 'package:translation_poc_app/features/settings/presentation/view_models/data_view_model.dart';

class _MockAiModelRepository extends Mock implements AiModelRepository {}

class _MockSettingsRepository extends Mock implements SettingsRepository {}

void main() {
  late _MockAiModelRepository models;
  late _MockSettingsRepository settings;
  late ProviderContainer container;

  setUp(() {
    models = _MockAiModelRepository();
    settings = _MockSettingsRepository();
    when(() => models.status()).thenAnswer((_) async => const AiModelStatus());
    when(() => models.start(wifiOnly: any(named: 'wifiOnly')))
        .thenAnswer((_) async {});
    when(() => models.cancel()).thenAnswer((_) async {});
    when(() => models.delete()).thenAnswer((_) async {});
    when(() => settings.load()).thenAnswer(
      (_) async => const TranslatorSettings(wifiOnlyModelDownload: true),
    );
    when(() => settings.watch()).thenAnswer((_) => const Stream.empty());
    when(() => settings.setAiTranslation(any())).thenAnswer((_) async {});
    container = ProviderContainer(
      overrides: [
        aiModelRepositoryProvider.overrideWithValue(models),
        settingsRepositoryProvider.overrideWithValue(settings),
      ],
    );
    container.listen(aiModelViewModelProvider, (_, _) {});
  });

  tearDown(() => container.dispose());

  test('처음에는 모델이 없는 상태를 보여 준다', () async {
    final status = await container.read(aiModelViewModelProvider.future);
    expect(status.phase, AiModelPhase.notInstalled);
  });

  test('받기는 Wi-Fi 설정을 따라 시작하고 받는 중 상태를 다시 읽는다', () async {
    await container.read(aiModelViewModelProvider.future);
    when(() => models.status()).thenAnswer(
      (_) async => const AiModelStatus(
        phase: AiModelPhase.downloading,
        downloadedBytes: 100,
        totalBytes: 1000,
      ),
    );

    await container.read(aiModelViewModelProvider.notifier).download();

    verify(() => models.start(wifiOnly: true)).called(1);
    final status = container.read(aiModelViewModelProvider).requireValue;
    expect(status.isDownloading, isTrue);
    expect(status.progress, 0.1);
  });

  test('멈추기와 삭제는 네이티브를 부르고 상태를 갱신한다', () async {
    await container.read(aiModelViewModelProvider.future);
    final model = container.read(aiModelViewModelProvider.notifier);

    await model.cancel();
    await model.delete();

    verify(() => models.cancel()).called(1);
    verify(() => models.delete()).called(1);
  });

  test('AI 켜기 스위치는 설정에 저장한다', () async {
    container.listen(aiTranslationViewModelProvider, (_, _) {});
    await container.read(aiTranslationViewModelProvider.future);

    await container
        .read(aiTranslationViewModelProvider.notifier)
        .setEnabled(true);

    verify(() => settings.setAiTranslation(true)).called(1);
    expect(container.read(aiTranslationViewModelProvider).value, isTrue);
  });
}
