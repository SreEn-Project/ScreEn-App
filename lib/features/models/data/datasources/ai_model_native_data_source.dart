import '../../../../core/bridge/translator_api.g.dart' as pigeon;

/// 네이티브 AI 모델 API(Pigeon)를 감싼다 (NA-27).
class AiModelNativeDataSource {
  const AiModelNativeDataSource(this._api);

  final pigeon.AiModelHostApi _api;

  Future<pigeon.AiModelStatus> getStatus() => _api.getStatus();

  Future<pigeon.AiModelDownloadInfo> getDownloadInfo() =>
      _api.getDownloadInfo();

  Future<void> startDownload(bool wifiOnly) => _api.startDownload(wifiOnly);

  Future<void> cancelDownload() => _api.cancelDownload();

  Future<void> deleteModel() => _api.deleteModel();
}
