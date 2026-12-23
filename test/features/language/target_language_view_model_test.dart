import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:translation_poc_app/features/language/presentation/view_models/target_language_view_model.dart';
import 'package:translation_poc_app/features/models/di.dart';
import 'package:translation_poc_app/features/models/domain/repositories/model_repository.dart';
import 'package:translation_poc_app/features/models/presentation/view_models/language_models_view_model.dart';
import 'package:translation_poc_app/features/settings/di.dart';
import 'package:translation_poc_app/features/settings/domain/entities/translator_settings.dart';
import 'package:translation_poc_app/features/settings/domain/repositories/settings_repository.dart';

class _MockSettingsRepository extends Mock implements SettingsRepository {}

class _MockModelRepository extends Mock implements ModelRepository {}

void main() {
  late _MockSettingsRepository repository;
  late _MockModelRepository models;
  late ProviderContainer container;

  setUp(() {
    repository = _MockSettingsRepository();
    when(
      () => repository.load(),
    ).thenAnswer((_) async => const TranslatorSettings(targetLanguage: 'ja'));
    when(() => repository.watch()).thenAnswer((_) => const Stream.empty());
    when(() => repository.setTargetLanguage(any())).thenAnswer((_) async {});
    when(() => repository.setWifiOnlyModelDownload(any()))
        .thenAnswer((_) async {});
    models = _MockModelRepository();
    when(() => models.downloaded()).thenAnswer((_) async => {'ko'});
    when(() => models.download(any(), wifiOnly: any(named: 'wifiOnly')))
        .thenAnswer((_) async {});
    container = ProviderContainer(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(repository),
        modelRepositoryProvider.overrideWithValue(models),
      ],
    );
  });

  tearDown(() => container.dispose());

  test('처음에는 저장된 대상 언어를 보여 준다', () async {
    container.listen(targetLanguageViewModelProvider, (_, _) {});
    expect(await container.read(targetLanguageViewModelProvider.future), 'ja');
  });

  test('언어를 고르면 설정에 저장한다', () async {
    await container.read(targetLanguageViewModelProvider.notifier).select('fr');

    verify(() => repository.setTargetLanguage('fr')).called(1);
  });

  test('Wi-Fi 전용 받기 스위치는 설정에 저장한다', () async {
    await container
        .read(wifiOnlyDownloadViewModelProvider.notifier)
        .setEnabled(false);

    verify(() => repository.setWifiOnlyModelDownload(false)).called(1);
  });

  test('미리 받기가 끝나면 언어 모델 목록을 다시 읽는다', () async {
    container.listen(languageModelsViewModelProvider, (_, _) {});
    final before = await container.read(languageModelsViewModelProvider.future);
    expect(before.installed, {'ko'});

    when(() => models.downloaded()).thenAnswer((_) async => {'ko', 'ja', 'en'});
    await container.read(targetLanguageViewModelProvider.notifier).select('ja');
    await Future<void>.delayed(Duration.zero);
    final after = await container.read(languageModelsViewModelProvider.future);

    expect(after.installed, {'ko', 'ja', 'en'});
  });
}
