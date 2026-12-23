import '../../../../core/domain/use_case.dart';
import '../repositories/model_repository.dart';

final class GetDownloadedModels implements NoParamsUseCase<Set<String>> {
  const GetDownloadedModels(this._repository);

  final ModelRepository _repository;

  @override
  Future<Set<String>> call() => _repository.downloaded();
}

/// 언어 모델 받기 (FL-05).
final class DownloadModel implements UseCase<void, DownloadModelParams> {
  const DownloadModel(this._repository);

  final ModelRepository _repository;

  @override
  Future<void> call(DownloadModelParams params) =>
      _repository.download(params.languageCode, wifiOnly: params.wifiOnly);
}

class DownloadModelParams {
  const DownloadModelParams(this.languageCode, {required this.wifiOnly});

  final String languageCode;
  final bool wifiOnly;
}

/// 언어 모델 삭제 (FL-05).
final class DeleteModel implements UseCase<void, String> {
  const DeleteModel(this._repository);

  final ModelRepository _repository;

  @override
  Future<void> call(String languageCode) => _repository.delete(languageCode);
}

/// 온보딩에서 고른 언어의 번역 모델을 Wi-Fi에서 미리 받아 둔다 (#243).
/// 대상 · 원문 언어와 영어(중간 언어) 모델 중 없는 것만 받는다. 첫 번역이 모델 받기를 기다리지 않게 하는 용도라
/// 설정과 상관없이 Wi-Fi일 때만 받고, 실패는 조용히 넘긴다 (첫 번역 때 다시 받는다).
final class PrefetchModels implements UseCase<void, PrefetchModelsParams> {
  const PrefetchModels(this._repository);

  final ModelRepository _repository;

  /// 원문이 자동이면 알 수 없으니 대상 언어와 영어만 받는다.
  static const autoSource = 'auto';
  static const _pivot = 'en';

  @override
  Future<void> call(PrefetchModelsParams params) async {
    final wanted = <String>{
      params.targetLanguage,
      if (params.sourceLanguage != autoSource) params.sourceLanguage,
      _pivot,
    };
    try {
      final have = await _repository.downloaded();
      for (final code in wanted.difference(have)) {
        await _repository.download(code, wifiOnly: true);
      }
    } catch (_) {
      // 미리 받기는 덤이다: 실패해도 첫 번역 때 다시 받는다.
    }
  }
}

class PrefetchModelsParams {
  const PrefetchModelsParams({
    required this.sourceLanguage,
    required this.targetLanguage,
  });

  final String sourceLanguage;
  final String targetLanguage;
}
