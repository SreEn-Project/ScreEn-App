import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:translation_poc_app/features/models/domain/repositories/model_repository.dart';
import 'package:translation_poc_app/features/models/domain/usecases/model_usecases.dart';

class _MockModelRepository extends Mock implements ModelRepository {}

void main() {
  late _MockModelRepository models;
  late PrefetchModels prefetch;

  setUp(() {
    models = _MockModelRepository();
    prefetch = PrefetchModels(models);
    when(() => models.download(any(), wifiOnly: any(named: 'wifiOnly')))
        .thenAnswer((_) async {});
  });

  test('받아 둔 모델은 빼고 대상 · 원문 · 영어 모델을 Wi-Fi에서만 받는다', () async {
    when(() => models.downloaded()).thenAnswer((_) async => {'ko'});
    await prefetch(
      const PrefetchModelsParams(sourceLanguage: 'ja', targetLanguage: 'ko'),
    );
    verify(() => models.download('ja', wifiOnly: true)).called(1);
    verify(() => models.download('en', wifiOnly: true)).called(1);
    verifyNever(() => models.download('ko', wifiOnly: any(named: 'wifiOnly')));
  });

  test('원문이 자동이면 대상 언어와 영어만 받는다', () async {
    when(() => models.downloaded()).thenAnswer((_) async => <String>{});
    await prefetch(
      const PrefetchModelsParams(sourceLanguage: 'auto', targetLanguage: 'ko'),
    );
    verify(() => models.download('ko', wifiOnly: true)).called(1);
    verify(() => models.download('en', wifiOnly: true)).called(1);
    verifyNever(
      () => models.download('auto', wifiOnly: any(named: 'wifiOnly')),
    );
  });

  test('받기가 실패해도 예외를 던지지 않는다', () async {
    when(() => models.downloaded()).thenAnswer((_) async => <String>{});
    when(() => models.download(any(), wifiOnly: any(named: 'wifiOnly')))
        .thenThrow(Exception('network'));
    await prefetch(
      const PrefetchModelsParams(sourceLanguage: 'auto', targetLanguage: 'ko'),
    );
  });
}
