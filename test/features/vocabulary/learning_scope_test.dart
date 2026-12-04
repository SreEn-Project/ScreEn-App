import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:translation_poc_app/features/vocabulary/domain/entities/vocabulary.dart';
import 'package:translation_poc_app/features/vocabulary/domain/entities/word_test.dart';
import 'package:translation_poc_app/features/vocabulary/presentation/view_models/flashcards_view_model.dart';
import 'package:translation_poc_app/features/vocabulary/presentation/view_models/word_test_view_model.dart';

import '../../fakes.dart';

Wordbook _book() => Wordbook(
  id: 1,
  name: '영어',
  wordCount: 0,
  memorizedCount: 0,
  createdAt: DateTime(2026, 10, 1),
);

VocabularyWord _word(int id, {bool memorized = false}) => VocabularyWord(
  id: id,
  wordbookId: 1,
  word: 'w$id',
  meaning: 'm$id',
  sourceLanguage: 'en',
  targetLanguage: 'ko',
  memorized: memorized,
  savedAt: DateTime(2026, 10, 1),
);

WrongWord _wrong(int id) => WrongWord(
  id: id,
  word: 'w$id',
  wrongCount: 1,
  lastWrongAt: DateTime(2026, 10, 2),
);

void main() {
  Future<List<VocabularyWord>> deck(
    FakeVocabularyRepository repository,
    WordbookSelection selection,
  ) async {
    final container = ProviderContainer(
      overrides: fakeNativeOverrides(vocabulary: repository),
    );
    addTearDown(container.dispose);
    final state = await container.read(
      flashcardsViewModelProvider(selection).future,
    );
    return state.deck;
  }

  test('일부만 학습하면 고른 단어 중 N개만 쓴다', () async {
    final repository = FakeVocabularyRepository(
      books: [_book()],
      words: [for (var i = 1; i <= 8; i++) _word(i)],
    );

    final all = await deck(repository, WordbookSelection([1]));
    final part = await deck(repository, WordbookSelection([1], limit: 3));

    expect(all, hasLength(8));
    expect(part, hasLength(3));
    expect(part.map((w) => w.id).toSet(), hasLength(3));
  });

  test('오답 단어장은 틀린 적 있고 아직 못 외운 단어만 모은다', () async {
    final repository = FakeVocabularyRepository(
      books: [_book()],
      words: [_word(1), _word(2), _word(3, memorized: true), _word(4)],
    );
    // 1 · 3은 틀린 적이 있다. 3은 이미 외웠으니 빠진다. 2 · 4는 틀린 적이 없다.
    repository.wrongWords.addAll([_wrong(1), _wrong(3)]);

    final words = await deck(
      repository,
      WordbookSelection([WordbookSelection.wrongBookId]),
    );

    expect(words.map((w) => w.id), [1]);
  });

  test('선택은 개수까지 같아야 같은 선택이다', () {
    expect(
      WordbookSelection([1], limit: 5),
      isNot(WordbookSelection([1], limit: 6)),
    );
    expect(WordbookSelection([1], limit: 5), WordbookSelection([1], limit: 5));
  });

  test('틀린 단어 다시 풀기는 틀린 문제만 다시 낸다', () async {
    final repository = FakeVocabularyRepository(
      books: [_book()],
      words: [for (var i = 1; i <= 3; i++) _word(i)],
    );
    final container = ProviderContainer(
      overrides: fakeNativeOverrides(vocabulary: repository),
    );
    addTearDown(container.dispose);
    final provider = wordTestViewModelProvider(WordbookSelection([1]));
    await container.read(provider.future);
    final model = container.read(provider.notifier);
    model.setMode(WordTestMode.typing);
    await model.start();
    // 첫 문제만 맞히고 나머지는 틀린다.
    for (var i = 0; i < 3; i++) {
      final q = container.read(provider).value!.current!;
      model.submit(i == 0 ? q.expected : '___');
      model.next();
    }
    final wrongIds = {
      for (final a in container.read(provider).value!.wrongAnswers)
        a.question.wordId,
    };
    expect(wrongIds, hasLength(2));

    model.retryWrong();
    final again = container.read(provider).value!;
    expect(again.phase, WordTestPhase.running);
    expect({for (final q in again.questions) q.wordId}, wrongIds);
    expect(again.answers, isEmpty);
  });
}
