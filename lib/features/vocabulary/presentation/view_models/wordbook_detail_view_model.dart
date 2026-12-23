import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../di.dart';
import '../../domain/entities/vocabulary.dart';
import '../../domain/usecases/vocabulary_usecases.dart';
import 'word_view_mode.dart';
import 'wordbooks_view_model.dart';

part 'wordbook_detail_view_model.g.dart';

/// 단어장 상세 상태 (AD-05): 검색어 · 정렬과 그에 맞는 단어.
class WordbookDetailState {
  const WordbookDetailState({
    this.query = '',
    this.sort = WordSort.newest,
    this.filter = WordFilter.all,
    this.words = const [],
  });

  final String query;
  final WordSort sort;
  final WordFilter filter;
  final List<VocabularyWord> words;

  /// 검색어를 걸어서 비어 보이는 상태인지 (단어장이 비어 있는 것과 구분해 안내하려고).
  bool get filtered => query.trim().isNotEmpty || filter != WordFilter.all;

  WordbookDetailState copyWith({
    String? query,
    WordSort? sort,
    WordFilter? filter,
    List<VocabularyWord>? words,
  }) => WordbookDetailState(
    query: query ?? this.query,
    sort: sort ?? this.sort,
    filter: filter ?? this.filter,
    words: words ?? this.words,
  );
}

@riverpod
class WordbookDetailViewModel extends _$WordbookDetailViewModel {
  // 검색어를 빠르게 바꿀 때 늦게 온 이전 결과가 덮어쓰지 않도록 가장 마지막 요청만 반영한다.
  int _request = 0;

  @override
  Future<WordbookDetailState> build(int wordbookId) async {
    // 위쪽 전체 정답률이 방금 푼 결과를 반영하도록 단어장 목록도 다시 읽는다.
    Future.microtask(
      () => ref.read(wordbooksViewModelProvider.notifier).refresh(),
    );
    // 정렬은 설정 화면 · 시트에서도 바꾼다 (모든 단어 목록에 같이 적용).
    ref.listen(wordSortProvider, (_, next) {
      if (state.hasValue && next != _current.sort) {
        _reload(_current.copyWith(sort: next));
      }
    });
    var sort = ref.read(wordSortProvider);
    Future<List<VocabularyWord>> load() =>
        ref.read(getWordsProvider)(GetWordsParams(wordbookId, sort: sort));
    var words = await load();
    // 저장해 둔 정렬을 읽는 사이에 값이 바뀌었으면 다시 읽는다.
    if (sort != ref.read(wordSortProvider)) {
      sort = ref.read(wordSortProvider);
      words = await load();
    }
    return WordbookDetailState(sort: sort, words: words);
  }

  WordbookDetailState get _current =>
      state.value ?? const WordbookDetailState();

  Future<void> setQuery(String query) =>
      _reload(_current.copyWith(query: query));

  Future<void> setSort(WordSort sort) async {
    final done = _reload(_current.copyWith(sort: sort));
    await ref.read(wordSortProvider.notifier).set(sort);
    await done;
  }

  Future<void> setFilter(WordFilter filter) =>
      _reload(_current.copyWith(filter: filter));

  /// 단어 상세에서 지우거나 옮기고 돌아왔을 때 등, 조건은 그대로 두고 다시 읽는다.
  Future<void> refresh() => _reload(_current);

  Future<void> _reload(WordbookDetailState next) async {
    final request = ++_request;
    // 목록은 그대로 두고 조건만 먼저 반영한다 (입력이 끊기지 않게).
    state = AsyncData(next);
    final words = await ref.read(getWordsProvider)(
      GetWordsParams(
        wordbookId,
        query: next.query,
        sort: next.sort,
        filter: next.filter,
      ),
    );
    if (request != _request) return;
    state = AsyncData(next.copyWith(words: words));
  }

  /// 외운 표시를 바꾼다. 화면은 바로 바꾸고 저장한다.
  Future<void> setMemorized(int id, {required bool memorized}) async {
    final now = _current;
    state = AsyncData(
      now.copyWith(
        words: [
          for (final word in now.words)
            if (word.id == id) _withMemorized(word, memorized) else word,
        ],
      ),
    );
    await ref.read(setWordMemorizedProvider)(
      SetMemorizedParams(id, wordbookId: wordbookId, memorized: memorized),
    );
    await _refreshBooks();
  }

  Future<void> delete(int id) async {
    final now = _current;
    state = AsyncData(
      now.copyWith(
        words: [
          for (final word in now.words)
            if (word.id != id) word,
        ],
      ),
    );
    await ref.read(removeWordFromWordbookProvider)(
      WordbookLinkParams(id, wordbookId),
    );
    await _refreshBooks();
  }

  /// 위쪽 "외운 단어 n / m"과 진행 링은 단어장 목록에서 읽으므로 같이 새로 고친다.
  Future<void> _refreshBooks() async {
    if (!ref.mounted) return;
    await ref.read(wordbooksViewModelProvider.notifier).refresh();
  }

  Future<void> move(int id, int toWordbookId) async {
    await ref.read(moveWordProvider)(
      MoveWordParams(id, wordbookId, toWordbookId),
    );
    await refresh();
    await _refreshBooks();
  }

  /// 다른 단어장에도 넣는다. 이미 있거나 그 단어장에 같은 글자의 단어가 있으면 false.
  Future<bool> addTo(int id, int toWordbookId) =>
      ref.read(addWordToWordbookProvider)(WordbookLinkParams(id, toWordbookId));

  VocabularyWord _withMemorized(VocabularyWord word, bool memorized) =>
      VocabularyWord(
        id: word.id,
        wordbookId: word.wordbookId,
        word: word.word,
        meaning: word.meaning,
        pronunciation: word.pronunciation,
        partOfSpeech: word.partOfSpeech,
        contextMeaning: word.contextMeaning,
        sentence: word.sentence,
        sourceApp: word.sourceApp,
        sourceLanguage: word.sourceLanguage,
        targetLanguage: word.targetLanguage,
        memorized: memorized,
        savedAt: word.savedAt,
        correctCount: word.correctCount,
        attemptCount: word.attemptCount,
      );
}
