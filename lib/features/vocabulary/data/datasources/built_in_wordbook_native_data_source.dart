import '../../../../core/bridge/translator_api.g.dart' as pigeon;

/// 네이티브 기본 제공 단어장 API(Pigeon)를 감싼다.
class BuiltInWordbookNativeDataSource {
  const BuiltInWordbookNativeDataSource(this._api);

  final pigeon.BuiltInWordbookHostApi _api;

  Future<List<pigeon.BuiltInWordbook>> catalog() => _api.getBuiltInWordbooks();

  Future<pigeon.BuiltInDownloadResult> download(String id, String name) =>
      _api.downloadBuiltInWordbook(id, name);
}
