import '../entities/built_in_wordbook.dart';

/// 기본 제공 단어장 (AD-24). 목록은 앱에 들어 있고 파일만 내려받는다.
abstract interface class BuiltInWordbookRepository {
  Future<List<BuiltInWordbook>> catalog();

  /// 받아서 [name] 단어장으로 넣는다. 이미 받았으면 [BuiltInDownloadResult.done].
  Future<BuiltInDownloadResult> download(String id, String name);
}
