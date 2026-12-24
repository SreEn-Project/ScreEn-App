import '../../domain/entities/ai_model_status.dart';
import '../../domain/repositories/ai_model_repository.dart';
import '../datasources/ai_model_native_data_source.dart';
import '../mappers/ai_model_mapper.dart';

class AiModelRepositoryImpl implements AiModelRepository {
  const AiModelRepositoryImpl(this._dataSource);

  final AiModelNativeDataSource _dataSource;

  @override
  Future<AiModelStatus> status() async =>
      (await _dataSource.getStatus()).toEntity();

  @override
  Future<AiModelDownloadInfo> downloadInfo() async {
    final info = await _dataSource.getDownloadInfo();
    return AiModelDownloadInfo(
      version: info.version,
      sizeBytes: info.sizeBytes,
      wifiConnected: info.wifiConnected,
      freeBytes: info.freeBytes,
      installedVersion: info.installedVersion,
    );
  }

  @override
  Future<void> start({required bool wifiOnly}) =>
      _dataSource.startDownload(wifiOnly);

  @override
  Future<void> cancel() => _dataSource.cancelDownload();

  @override
  Future<void> delete() => _dataSource.deleteModel();
}
