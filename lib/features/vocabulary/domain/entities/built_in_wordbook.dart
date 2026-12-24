/// 받을 수 있는 기본 제공 단어장 (AD-24). 받으면 `Wordbook.builtInId`가 [id]인 단어장이 생긴다.
class BuiltInWordbook {
  const BuiltInWordbook({
    required this.id,
    required this.language,
    required this.wordCount,
    required this.sizeBytes,
  });

  final String id;
  final String language;
  final int wordCount;
  final int sizeBytes;
}

/// 받기 결과: 끝남 · 인터넷 문제 · 파일이 잘못됨.
enum BuiltInDownloadResult { done, network, failed }
