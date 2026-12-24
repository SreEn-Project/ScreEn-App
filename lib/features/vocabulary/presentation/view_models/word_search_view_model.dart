import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../di.dart';
import '../../domain/entities/vocabulary.dart';
import '../../domain/usecases/vocabulary_usecases.dart';

part 'word_search_view_model.g.dart';

/// 단어 · 단어장 검색 상태 (시안 "단어장 검색" · "검색 결과").
class WordSearchState {
  const WordSearchState({
    this.query = '',
    this.language,
    this.words = const [],
    this.books = const [],
    this.recent = const [],
  });

  final String query;

  /// 고른 원문 언어. null이면 전체.
  final String? language;

  /// 모든 단어 · 단어장 (결과는 [wordHits] · [bookHits]로 거른다).
  final List<VocabularyWord> words;
  final List<Wordbook> books;
  final List<String> recent;

  /// 검색어가 있거나 언어를 골랐으면 결과를 보여 준다.
  bool get searching => query.trim().isNotEmpty || language != null;

  /// 언어별 단어 수 (언어 칸의 숫자).
  Map<String, int> get languageCounts {
    final counts = <String, int>{};
    for (final w in words) {
      counts[w.sourceLanguage] = (counts[w.sourceLanguage] ?? 0) + 1;
    }
    return counts;
  }

  bool _speaks(VocabularyWord w) =>
      language == null || w.sourceLanguage == language;

  List<VocabularyWord> get wordHits {
    if (!searching) return const [];
    final q = query.trim().toLowerCase();
    return [
      for (final w in words)
        if (_speaks(w) &&
            (w.word.toLowerCase().contains(q) ||
                w.meaning.toLowerCase().contains(q)))
          w,
    ];
  }

  List<Wordbook> get bookHits {
    if (!searching) return const [];
    final q = query.trim().toLowerCase();
    return [
      for (final b in books)
        if (b.name.toLowerCase().contains(q) &&
            (language == null ||
                b.language == language ||
                words.any((w) => _speaks(w) && w.wordbookIds.contains(b.id))))
          b,
    ];
  }

  WordSearchState copyWith({
    String? query,
    String? Function()? language,
    List<VocabularyWord>? words,
    List<Wordbook>? books,
    List<String>? recent,
  }) => WordSearchState(
    query: query ?? this.query,
    language: language == null ? this.language : language(),
    words: words ?? this.words,
    books: books ?? this.books,
    recent: recent ?? this.recent,
  );
}

@riverpod
class WordSearchViewModel extends _$WordSearchViewModel {
  @override
  Future<WordSearchState> build() async => WordSearchState(
    words: await ref.watch(getAllWordsProvider)(const GetAllWordsParams()),
    books: await ref.watch(getWordbooksProvider)(),
    recent: await ref.watch(getRecentSearchesProvider)(),
  );

  void _update(WordSearchState Function(WordSearchState) change) {
    final current = state.value;
    if (current != null) state = AsyncData(change(current));
  }

  void setQuery(String query) => _update((s) => s.copyWith(query: query));

  void setLanguage(String? code) =>
      _update((s) => s.copyWith(language: () => code));

  /// 지금 검색어(또는 [query])를 최근 검색에 남긴다.
  Future<void> remember([String? query]) async {
    final text = query ?? state.value?.query ?? '';
    final recent = await ref.read(addRecentSearchProvider)(text);
    _update((s) => s.copyWith(recent: recent));
  }

  Future<void> forget(String query) async {
    final recent = await ref.read(removeRecentSearchProvider)(query);
    _update((s) => s.copyWith(recent: recent));
  }

  Future<void> forgetAll() async {
    await ref.read(clearRecentSearchesProvider)();
    _update((s) => s.copyWith(recent: const []));
  }

  /// 상세에서 고치거나 지우고 돌아왔을 때 다시 읽는다.
  Future<void> refresh() async {
    final words = await ref.read(getAllWordsProvider)(
      const GetAllWordsParams(),
    );
    final books = await ref.read(getWordbooksProvider)();
    _update((s) => s.copyWith(words: words, books: books));
  }
}
