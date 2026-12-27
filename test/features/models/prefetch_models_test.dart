import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:translation_poc_app/features/models/domain/repositories/model_repository.dart';
import 'package:translation_poc_app/features/models/domain/usecases/model_usecases.dart';

class _MockModelRepository extends Mock implements ModelRepository {}

void main() {
  group('PrefetchModelsParams.forPair', () {
    test('영어가 끼지 않은 쌍은 영어도 받는다 (ML Kit 중간 언어)', () {
      final p = PrefetchModelsParams.forPair(
        source: 'ko',
        target: 'ja',
        wifiOnly: true,
      );
      expect(p.codes, ['ko', 'ja', 'en']);
      expect(p.wifiOnly, isTrue);
    });

    test('영어가 끼면 두 언어만 받는다', () {
      final p = PrefetchModelsParams.forPair(
        source: 'en',
        target: 'ko',
        wifiOnly: false,
      );
      expect(p.codes, ['en', 'ko']);
    });

    test('원문이 auto면 번역 언어와 영어를 받는다', () {
      final p = PrefetchModelsParams.forPair(
        source: 'auto',
        target: 'ko',
        wifiOnly: true,
      );
      expect(p.codes, ['ko', 'en']);
    });
  });

  group('PrefetchModels', () {
    late _MockModelRepository repo;
    setUp(() => repo = _MockModelRepository());

    test('받은 언어는 건너뛰고 나머지를 Wi-Fi 설정으로 받는다', () async {
      when(() => repo.downloaded()).thenAnswer((_) async => {'ko'});
      when(() => repo.download(any(), wifiOnly: any(named: 'wifiOnly')))
          .thenAnswer((_) async {});

      await PrefetchModels(repo)(
        const PrefetchModelsParams(['ko', 'ja', 'en'], wifiOnly: true),
      );

      verifyNever(() => repo.download('ko', wifiOnly: any(named: 'wifiOnly')));
      verify(() => repo.download('ja', wifiOnly: true)).called(1);
      verify(() => repo.download('en', wifiOnly: true)).called(1);
    });

    test('받기가 실패해도 던지지 않는다', () async {
      when(() => repo.downloaded()).thenAnswer((_) async => <String>{});
      when(() => repo.download(any(), wifiOnly: any(named: 'wifiOnly')))
          .thenThrow(Exception('network'));

      await expectLater(
        PrefetchModels(repo)(
          const PrefetchModelsParams(['ja'], wifiOnly: true),
        ),
        completes,
      );
    });
  });
}
