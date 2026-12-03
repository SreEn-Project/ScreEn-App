/// 단어 · 단어장 검색의 최근 검색어 (시안 "단어장 검색"). 최신이 앞이다.
abstract interface class SearchHistoryRepository {
  Future<List<String>> load();

  Future<void> save(List<String> queries);
}
