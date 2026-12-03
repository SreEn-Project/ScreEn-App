import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../di.dart';
import '../../domain/entities/vocabulary.dart';
import '../../domain/usecases/vocabulary_usecases.dart';

part 'word_of_the_day_view_model.g.dart';

/// 홈의 오늘의 단어 카드(AD-14) 상태. 저장한 단어가 없으면 [words]가 비고 카드를 숨긴다.
class WordOfTheDayState {
  const WordOfTheDayState({
    this.words = const [],
    this.skip = 0,
    this.page = 0,
  });

  /// 옆으로 넘겨 보는 오늘의 단어들.
  final List<VocabularyWord> words;
  final int skip;
  final int page;

  VocabularyWord? get current => words.isEmpty ? null : words[page];

  WordOfTheDayState copyWith({int? page}) =>
      WordOfTheDayState(words: words, skip: skip, page: page ?? this.page);
}

/// 오늘의 단어 (AD-14).
@riverpod
class WordOfTheDayViewModel extends _$WordOfTheDayViewModel {
  @override
  Future<WordOfTheDayState> build() => _load(0);

  Future<WordOfTheDayState> _load(int skip) async {
    final words = await ref.read(getWordsOfTheDayProvider)(
      GetWordsOfTheDayParams(DateTime.now(), skip: skip),
    );
    return WordOfTheDayState(words: words, skip: skip);
  }

  void setPage(int page) {
    final current = state.value;
    if (current == null || page < 0 || page >= current.words.length) return;
    state = AsyncData(current.copyWith(page: page));
  }

  /// 다른 단어들로 바꾼다.
  Future<void> another() async {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(await _load(current.skip + 1));
  }

  /// 지금 보이는 단어를 읽어 준다.
  Future<void> speak() async {
    final word = state.value?.current;
    if (word == null) return;
    await ref.read(speakTextProvider)(
      SpeakTextParams(word.word, word.sourceLanguage),
    );
  }
}
