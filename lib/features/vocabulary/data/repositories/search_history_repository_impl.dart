import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/repositories/search_history_repository.dart';

/// 최근 검색어는 화면 편의 값이라 shared_preferences에 둔다.
class SearchHistoryRepositoryImpl implements SearchHistoryRepository {
  static const _key = 'recent_searches';

  @override
  Future<List<String>> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getStringList(_key) ?? const [];
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<void> save(List<String> queries) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_key, queries);
    } catch (_) {
      // 저장하지 못해도 검색은 된다.
    }
  }
}
