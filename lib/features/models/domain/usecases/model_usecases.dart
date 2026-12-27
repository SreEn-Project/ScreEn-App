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

/// 번역 언어 모델 미리 받기 (NA-12). 언어를 정한 뒤 첫 번역 전에 받아 둔다.
/// 이미 받은 언어는 건너뛰고, 실패해도 던지지 않는다 (첫 번역 때 다시 받는다).
final class PrefetchModels implements UseCase<void, PrefetchModelsParams> {
  const PrefetchModels(this._repository);

  final ModelRepository _repository;

  @override
  Future<void> call(PrefetchModelsParams params) async {
    try {
      final have = await _repository.downloaded();
      for (final code in params.codes) {
        if (have.contains(code)) continue;
        await _repository.download(code, wifiOnly: params.wifiOnly);
      }
    } catch (_) {
      // 조건이 안 맞거나 네트워크가 없으면 첫 번역 때 다시 시도한다.
    }
  }
}

class PrefetchModelsParams {
  const PrefetchModelsParams(this.codes, {required this.wifiOnly});

  /// 원문(auto 제외) · 번역 언어. 영어가 끼지 않은 쌍은 ML Kit이 영어를 중간 언어로 쓰므로 영어도 받는다.
  factory PrefetchModelsParams.forPair({
    required String source,
    required String target,
    required bool wifiOnly,
  }) {
    final codes = <String>{if (source != 'auto') source, target};
    if (source != 'en' && target != 'en') codes.add('en');
    return PrefetchModelsParams(codes.toList(), wifiOnly: wifiOnly);
  }

  final List<String> codes;
  final bool wifiOnly;
}

/// 언어 모델 삭제 (FL-05).
final class DeleteModel implements UseCase<void, String> {
  const DeleteModel(this._repository);

  final ModelRepository _repository;

  @override
  Future<void> call(String languageCode) => _repository.delete(languageCode);
}
