import '../../../../core/domain/use_case.dart';
import '../entities/ai_model_status.dart';
import '../repositories/ai_model_repository.dart';

final class GetAiModelStatus implements NoParamsUseCase<AiModelStatus> {
  const GetAiModelStatus(this._repository);

  final AiModelRepository _repository;

  @override
  Future<AiModelStatus> call() => _repository.status();
}

final class GetAiModelDownloadInfo
    implements NoParamsUseCase<AiModelDownloadInfo> {
  const GetAiModelDownloadInfo(this._repository);

  final AiModelRepository _repository;

  @override
  Future<AiModelDownloadInfo> call() => _repository.downloadInfo();
}

/// AI 모델 받기 시작 · 이어받기 (NA-27). 사용자가 시작할 때만 부른다.
final class StartAiModelDownload implements UseCase<void, bool> {
  const StartAiModelDownload(this._repository);

  final AiModelRepository _repository;

  @override
  Future<void> call(bool wifiOnly) => _repository.start(wifiOnly: wifiOnly);
}

final class CancelAiModelDownload implements NoParamsUseCase<void> {
  const CancelAiModelDownload(this._repository);

  final AiModelRepository _repository;

  @override
  Future<void> call() => _repository.cancel();
}

final class DeleteAiModel implements NoParamsUseCase<void> {
  const DeleteAiModel(this._repository);

  final AiModelRepository _repository;

  @override
  Future<void> call() => _repository.delete();
}
