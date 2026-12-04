import '../../../../core/domain/use_case.dart';
import '../repositories/search_history_repository.dart';

/// 남겨 두는 최근 검색어 수.
const recentSearchLimit = 10;

final class GetRecentSearches implements NoParamsUseCase<List<String>> {
  const GetRecentSearches(this._repository);

  final SearchHistoryRepository _repository;

  @override
  Future<List<String>> call() => _repository.load();
}

/// 검색어를 맨 앞에 남긴다. 같은 말은 하나만, 빈 말은 남기지 않는다.
final class AddRecentSearch implements UseCase<List<String>, String> {
  const AddRecentSearch(this._repository);

  final SearchHistoryRepository _repository;

  @override
  Future<List<String>> call(String query) async {
    final text = query.trim();
    final saved = await _repository.load();
    if (text.isEmpty) return saved;
    final next = [
      text,
      for (final q in saved)
        if (q.toLowerCase() != text.toLowerCase()) q,
    ].take(recentSearchLimit).toList();
    await _repository.save(next);
    return next;
  }
}

final class RemoveRecentSearch implements UseCase<List<String>, String> {
  const RemoveRecentSearch(this._repository);

  final SearchHistoryRepository _repository;

  @override
  Future<List<String>> call(String query) async {
    final next = [
      for (final q in await _repository.load())
        if (q != query) q,
    ];
    await _repository.save(next);
    return next;
  }
}

final class ClearRecentSearches implements NoParamsUseCase<void> {
  const ClearRecentSearches(this._repository);

  final SearchHistoryRepository _repository;

  @override
  Future<void> call() => _repository.save(const []);
}
