import 'dart:math';

import '../../../../core/domain/use_case.dart';
import '../entities/falling_game.dart';
import '../entities/line_match.dart';
import '../entities/vocabulary.dart';
import '../entities/word_assembly.dart';
import '../entities/word_test.dart';
import '../repositories/speech_repository.dart';
import '../repositories/vocabulary_repository.dart';

/// 단어장 목록 조회 (AD-04).
final class GetWordbooks implements NoParamsUseCase<List<Wordbook>> {
  const GetWordbooks(this._repository);

  final VocabularyRepository _repository;

  @override
  Future<List<Wordbook>> call() => _repository.wordbooks();
}

/// 단어장 만들기 (AD-04). 이름이 비었으면 null.
final class CreateWordbook implements UseCase<Wordbook?, String> {
  const CreateWordbook(this._repository);

  final VocabularyRepository _repository;

  @override
  Future<Wordbook?> call(String name) =>
      _repository.createWordbook(name.trim());
}

class RenameWordbookParams {
  const RenameWordbookParams(this.id, this.name);

  final int id;
  final String name;
}

/// 단어장 이름 바꾸기 (AD-04). 이름이 비었거나 겹치면 false.
final class RenameWordbook implements UseCase<bool, RenameWordbookParams> {
  const RenameWordbook(this._repository);

  final VocabularyRepository _repository;

  @override
  Future<bool> call(RenameWordbookParams params) =>
      _repository.renameWordbook(params.id, params.name.trim());
}

/// 단어장 삭제 (AD-04). 안의 단어도 함께 지워진다.
final class DeleteWordbook implements UseCase<void, int> {
  const DeleteWordbook(this._repository);

  final VocabularyRepository _repository;

  @override
  Future<void> call(int id) => _repository.deleteWordbook(id);
}

class GetWordsParams {
  const GetWordsParams(
    this.wordbookId, {
    this.query = '',
    this.sort = WordSort.newest,
    this.filter = WordFilter.all,
  });

  final int wordbookId;
  final String query;
  final WordSort sort;
  final WordFilter filter;
}

/// 단어장 안 단어 조회 · 검색 · 정렬 (AD-05).
final class GetWords implements UseCase<List<VocabularyWord>, GetWordsParams> {
  const GetWords(this._repository);

  final VocabularyRepository _repository;

  @override
  Future<List<VocabularyWord>> call(GetWordsParams params) async {
    final accuracySort =
        params.sort == WordSort.accuracyHigh ||
        params.sort == WordSort.accuracyLow;
    final words = await _repository.words(
      params.wordbookId,
      query: params.query.trim(),
      // 정답률 정렬은 저장소가 모르므로 최신순으로 받아 여기서 정렬한다.
      sort: accuracySort ? WordSort.newest : params.sort,
    );
    final kept = [
      for (final w in words)
        if (params.filter.matches(w)) w,
    ];
    if (accuracySort) {
      final high = params.sort == WordSort.accuracyHigh;
      // 안 푼 단어는 방향과 상관없이 맨 뒤. 같은 정답률이면 많이 푼 쪽이 앞(높은순) / 뒤.
      kept.sort((a, b) {
        final x = a.accuracy;
        final y = b.accuracy;
        if (x == null && y == null) return 0;
        if (x == null) return 1;
        if (y == null) return -1;
        final byRate = high ? y.compareTo(x) : x.compareTo(y);
        return byRate != 0 ? byRate : b.attemptCount.compareTo(a.attemptCount);
      });
    }
    return kept;
  }
}

class GetAllWordsParams {
  const GetAllWordsParams({
    this.query = '',
    this.sort = WordSort.newest,
    this.filter = WordFilter.all,
    this.includeBuiltIn = false,
  });

  final String query;
  final WordSort sort;
  final WordFilter filter;

  /// 기본 제공 단어장의 단어도 넣을지 (AD-24). 수천 개라 목록 · 검색에서는 뺀다.
  final bool includeBuiltIn;
}

/// 전체 단어: 직접 만든 모든 단어장의 단어를 한 단어씩 모아 보여 준다 (AD-05).
/// 정답률 · 외움은 단어가 들어 있는 모든 단어장의 진도를 합친 값이다
/// (맞힌 횟수 · 푼 횟수는 합, 외움은 든 모든 단어장에서 외웠을 때만).
final class GetAllWords
    implements UseCase<List<VocabularyWord>, GetAllWordsParams> {
  const GetAllWords(this._repository);

  final VocabularyRepository _repository;

  @override
  Future<List<VocabularyWord>> call(GetAllWordsParams params) async {
    final byId = <int, VocabularyWord>{};
    final books = <int, List<int>>{};
    final allMemorized = <int, bool>{};
    for (final book in await _repository.wordbooks()) {
      if (book.isBuiltIn && !params.includeBuiltIn) continue;
      final words = await _repository.words(
        book.id,
        query: params.query.trim(),
        sort: WordSort.newest,
      );
      for (final w in words) {
        books.putIfAbsent(w.id, () => []).add(book.id);
        allMemorized[w.id] = (allMemorized[w.id] ?? true) && w.memorized;
        final first = byId[w.id];
        byId[w.id] = first == null
            ? w
            : VocabularyWord(
                id: first.id,
                wordbookId: first.wordbookId,
                word: first.word,
                meaning: first.meaning,
                pronunciation: first.pronunciation,
                partOfSpeech: first.partOfSpeech,
                contextMeaning: first.contextMeaning,
                sentence: first.sentence,
                sourceApp: first.sourceApp,
                sourceLanguage: first.sourceLanguage,
                targetLanguage: first.targetLanguage,
                memorized: first.memorized,
                savedAt: first.savedAt,
                correctCount: first.correctCount + w.correctCount,
                attemptCount: first.attemptCount + w.attemptCount,
                meanings: first.meanings,
              );
      }
    }
    final merged = [
      for (final w in byId.values)
        VocabularyWord(
          id: w.id,
          wordbookId: w.wordbookId,
          word: w.word,
          meaning: w.meaning,
          pronunciation: w.pronunciation,
          partOfSpeech: w.partOfSpeech,
          contextMeaning: w.contextMeaning,
          sentence: w.sentence,
          sourceApp: w.sourceApp,
          sourceLanguage: w.sourceLanguage,
          targetLanguage: w.targetLanguage,
          memorized: allMemorized[w.id] ?? false,
          savedAt: w.savedAt,
          correctCount: w.correctCount,
          attemptCount: w.attemptCount,
          meanings: w.meanings,
          wordbookIds: books[w.id] ?? const [],
        ),
    ].where(params.filter.matches).toList();
    switch (params.sort) {
      case WordSort.newest:
        merged.sort((a, b) => b.savedAt.compareTo(a.savedAt));
      case WordSort.oldest:
        merged.sort((a, b) => a.savedAt.compareTo(b.savedAt));
      case WordSort.alphabetical:
        merged.sort(
          (a, b) => a.word.toLowerCase().compareTo(b.word.toLowerCase()),
        );
      case WordSort.accuracyHigh || WordSort.accuracyLow:
        final high = params.sort == WordSort.accuracyHigh;
        merged.sort((a, b) {
          final x = a.accuracy;
          final y = b.accuracy;
          if (x == null && y == null) return 0;
          if (x == null) return 1;
          if (y == null) return -1;
          final byRate = high ? y.compareTo(x) : x.compareTo(y);
          return byRate != 0
              ? byRate
              : b.attemptCount.compareTo(a.attemptCount);
        });
    }
    return merged;
  }
}

/// 테스트 · 게임에서 푼 결과를 단어별 정답률에 쌓는다 (AD-18).
final class RecordWordAnswers implements UseCase<void, List<WordAnswer>> {
  const RecordWordAnswers(this._repository);

  final VocabularyRepository _repository;

  @override
  Future<void> call(List<WordAnswer> answers) =>
      answers.isEmpty ? Future.value() : _repository.recordAnswers(answers);
}

/// 단어 하나 조회 (AD-06). 없으면 null.
final class GetWord implements UseCase<VocabularyWord?, int> {
  const GetWord(this._repository);

  final VocabularyRepository _repository;

  @override
  Future<VocabularyWord?> call(int id) => _repository.word(id);
}

class MoveWordParams {
  const MoveWordParams(this.id, this.fromWordbookId, this.toWordbookId);

  final int id;
  final int fromWordbookId;
  final int toWordbookId;
}

/// 단어를 다른 단어장으로 옮기기 (AD-05, AD-06).
final class MoveWord implements UseCase<void, MoveWordParams> {
  const MoveWord(this._repository);

  final VocabularyRepository _repository;

  @override
  Future<void> call(MoveWordParams params) => _repository.moveWord(
    params.id,
    params.fromWordbookId,
    params.toWordbookId,
  );
}

class WordbookLinkParams {
  const WordbookLinkParams(this.id, this.wordbookId);

  final int id;
  final int wordbookId;
}

/// 단어를 다른 단어장에도 넣기. 넣었으면 true, 이미 있거나 같은 글자가 있으면 false.
final class AddWordToWordbook implements UseCase<bool, WordbookLinkParams> {
  const AddWordToWordbook(this._repository);

  final VocabularyRepository _repository;

  @override
  Future<bool> call(WordbookLinkParams params) =>
      _repository.addToWordbook(params.id, params.wordbookId);
}

/// 단어를 한 단어장에서만 빼기. 마지막 단어장이었으면 단어도 지워진다.
final class RemoveWordFromWordbook
    implements UseCase<void, WordbookLinkParams> {
  const RemoveWordFromWordbook(this._repository);

  final VocabularyRepository _repository;

  @override
  Future<void> call(WordbookLinkParams params) =>
      _repository.removeFromWordbook(params.id, params.wordbookId);
}

/// 단어가 들어 있는 단어장 id.
final class GetWordWordbookIds implements UseCase<List<int>, int> {
  const GetWordWordbookIds(this._repository);

  final VocabularyRepository _repository;

  @override
  Future<List<int>> call(int id) => _repository.wordbookIdsOf(id);
}

/// 단어 삭제 (모든 단어장에서, AD-05, AD-06).
final class DeleteWord implements UseCase<void, int> {
  const DeleteWord(this._repository);

  final VocabularyRepository _repository;

  @override
  Future<void> call(int id) => _repository.deleteWord(id);
}

class SetMemorizedParams {
  const SetMemorizedParams(
    this.id, {
    required this.wordbookId,
    required this.memorized,
  });

  final int id;

  /// 외움 표시는 단어장마다 따로다.
  final int wordbookId;
  final bool memorized;
}

/// 외운 단어 표시 (AD-05). 그 단어장에서만 바뀐다.
final class SetWordMemorized implements UseCase<void, SetMemorizedParams> {
  const SetWordMemorized(this._repository);

  final VocabularyRepository _repository;

  @override
  Future<void> call(SetMemorizedParams params) =>
      _repository.setMemorized(params.wordbookId, params.id, params.memorized);
}

class SaveWordParams {
  const SaveWordParams(this.wordbookId, this.draft);

  final int wordbookId;
  final WordDraft draft;
}

/// 단어장에 단어 저장 (AD-03). 단어 · 뜻이 비어 있으면 null.
final class SaveWord implements UseCase<int?, SaveWordParams> {
  const SaveWord(this._repository);

  final VocabularyRepository _repository;

  @override
  Future<int?> call(SaveWordParams params) {
    final draft = params.draft;
    if (draft.word.trim().isEmpty || draft.meaning.trim().isEmpty) {
      return Future.value();
    }
    return _repository.saveWord(params.wordbookId, draft);
  }
}

class UpdateWordParams {
  const UpdateWordParams(this.id, this.draft);

  final int id;
  final WordDraft draft;
}

/// 저장된 단어 수정 (AD-05, AD-06). 정답률 기록은 유지한다.
/// 단어 · 뜻이 비었거나 같은 단어장의 다른 단어와 겹치면 false.
final class UpdateWord implements UseCase<bool, UpdateWordParams> {
  const UpdateWord(this._repository);

  final VocabularyRepository _repository;

  @override
  Future<bool> call(UpdateWordParams params) {
    final draft = params.draft;
    if (draft.word.trim().isEmpty || draft.meaning.trim().isEmpty) {
      return Future.value(false);
    }
    return _repository.updateWord(params.id, draft);
  }
}

/// 고른 단어장들의 단어를 하나로 합친다 (AD-07). 단어 id는 단어장과 상관없이 유일하고,
/// 한 단어가 여러 단어장에 들어 있으면 한 번만 담는다.
Future<List<VocabularyWord>> _wordsOf(
  VocabularyRepository repository,
  WordbookSelection selection,
) async {
  final all = <int, VocabularyWord>{};
  if (selection.isWrongBook) {
    // 오답 단어장: 틀린 적 있고 아직 못 외운 단어. 진도는 단어장마다라 그 단어가 든 단어장의 것을 쓴다.
    final wrongIds = {
      for (final w in await repository.recentWrongWords(1 << 20)) w.id,
    };
    for (final book in await repository.wordbooks()) {
      for (final word in await repository.words(book.id)) {
        if (wrongIds.contains(word.id) && !word.memorized) {
          all.putIfAbsent(word.id, () => word);
        }
      }
    }
  } else {
    for (final id in selection.ids) {
      for (final word in await repository.words(id)) {
        all.putIfAbsent(word.id, () => word);
      }
    }
  }
  final words = all.values.toList();
  final limit = selection.limit;
  if (limit != null && limit > 0 && words.length > limit) {
    // 일부만: 무작위로 limit개 (시안 "학습 범위").
    words.shuffle();
    return words.take(limit).toList();
  }
  return words;
}

class CreateWordTestParams {
  const CreateWordTestParams(this.selection, this.mode, {this.random});

  final WordbookSelection selection;
  final WordTestMode mode;

  /// 테스트에서 순서를 고정하려고 바꿔 끼운다.
  final Random? random;
}

/// 암기 테스트 문제 만들기 (AD-09).
/// 문제 수는 단어장 크기에 맞춘다(최대 [maxQuestions]개, 무작위). 4지선다의 오답 보기 3개는 같은 단어장의
/// 다른 단어에서 뽑고, 모자라면 다른 단어장에서 채운다. 보기는 서로 · 정답과 뜻이 달라야 한다.
final class CreateWordTest
    implements UseCase<List<WordTestQuestion>, CreateWordTestParams> {
  const CreateWordTest(this._repository);

  static const maxQuestions = 10;
  static const choiceCount = 4;

  final VocabularyRepository _repository;

  /// 4지선다를 만들 수 있는 최소 단어 수 (모든 단어장 합).
  static const minWordsForChoice = choiceCount;

  @override
  Future<List<WordTestQuestion>> call(CreateWordTestParams params) async {
    final random = params.random ?? Random();
    final own = await _wordsOf(_repository, params.selection);
    if (own.isEmpty) return const [];
    final picked = [...own]..shuffle(random);
    final targets = picked.take(maxQuestions).toList();

    if (params.mode == WordTestMode.typing) {
      return [
        for (final word in targets)
          WordTestQuestion(
            wordId: word.id,
            wordbookId: word.wordbookId,
            mode: WordTestMode.typing,
            word: word.word,
            meaning: word.meaning,
          ),
      ];
    }

    // 같은 단어장 → 다른 단어장 순으로 오답 후보를 모은다. 같은 단어장만으로 넉넉하면 다른 단어장은 읽지 않는다.
    final others = <VocabularyWord>[];
    final seen = {for (final word in targets) word.id};
    final enough =
        {for (final w in own) w.meaning.trim().toLowerCase()}.length >=
        choiceCount;
    for (final book
        in enough ? const <Wordbook>[] : await _repository.wordbooks()) {
      if (params.selection.contains(book.id)) continue;
      for (final word in await _repository.words(book.id)) {
        if (seen.add(word.id)) others.add(word);
      }
    }
    final questions = <WordTestQuestion>[];
    for (final word in targets) {
      final meanings = <String>{word.meaning.trim().toLowerCase()};
      final wrong = <String>[];
      void collect(Iterable<VocabularyWord> pool) {
        final shuffled = [...pool]..shuffle(random);
        for (final candidate in shuffled) {
          if (wrong.length == choiceCount - 1) return;
          if (candidate.id == word.id) continue;
          if (meanings.add(candidate.meaning.trim().toLowerCase())) {
            wrong.add(candidate.meaning);
          }
        }
      }

      collect(own);
      collect(others);
      if (wrong.isEmpty) continue;
      questions.add(
        WordTestQuestion(
          wordId: word.id,
          wordbookId: word.wordbookId,
          mode: WordTestMode.choice,
          word: word.word,
          meaning: word.meaning,
          choices: [word.meaning, ...wrong]..shuffle(random),
        ),
      );
    }
    return questions;
  }
}

class CreateFlashcardDeckParams {
  const CreateFlashcardDeckParams(this.selection, {this.random});

  final WordbookSelection selection;

  /// 테스트에서 순서를 고정하려고 바꿔 끼운다.
  final Random? random;
}

/// 카드 학습용 단어 묶음 만들기 (AD-08): 단어장의 모든 단어를 무작위 순서로.
final class CreateFlashcardDeck
    implements UseCase<List<VocabularyWord>, CreateFlashcardDeckParams> {
  const CreateFlashcardDeck(this._repository);

  final VocabularyRepository _repository;

  @override
  Future<List<VocabularyWord>> call(CreateFlashcardDeckParams params) async {
    final words = await _wordsOf(_repository, params.selection);
    return [...words]..shuffle(params.random ?? Random());
  }
}

class CreateLineMatchGameParams {
  const CreateLineMatchGameParams(this.selection, {this.random});

  final WordbookSelection selection;

  /// 테스트에서 순서를 고정하려고 바꿔 끼운다.
  final Random? random;
}

/// 선 잇기 게임 만들기 (AD-11). 단어가 없으면 null.
final class CreateLineMatchGame
    implements UseCase<LineMatchGame?, CreateLineMatchGameParams> {
  const CreateLineMatchGame(this._repository);

  final VocabularyRepository _repository;

  @override
  Future<LineMatchGame?> call(CreateLineMatchGameParams params) async {
    final words = await _wordsOf(_repository, params.selection);
    if (words.isEmpty) return null;
    return LineMatchGame.start(words, random: params.random);
  }
}

class CreateFallingGameParams {
  const CreateFallingGameParams(
    this.selection,
    this.mode, {
    this.random,
    this.speedScale = 1.0,
  });

  final WordbookSelection selection;
  final FallingMode mode;

  /// 낙하 속도 배율 (0.5 ~ 2.0).
  final double speedScale;

  /// 테스트에서 순서를 고정하려고 바꿔 끼운다.
  final Random? random;
}

/// 하강형 타이핑 게임 만들기 (AD-12). 단어가 없으면 null.
final class CreateFallingGame
    implements UseCase<FallingGame?, CreateFallingGameParams> {
  const CreateFallingGame(this._repository);

  final VocabularyRepository _repository;

  @override
  Future<FallingGame?> call(CreateFallingGameParams params) async {
    final words = await _wordsOf(_repository, params.selection);
    if (words.isEmpty) return null;
    return FallingGame(
      words: words,
      mode: params.mode,
      random: params.random,
      speedScale: params.speedScale,
    );
  }
}

class CreateAssemblyGameParams {
  const CreateAssemblyGameParams(this.selection, this.mode, {this.random});

  final WordbookSelection selection;
  final AssemblyMode mode;

  /// 테스트에서 순서를 고정하려고 바꿔 끼운다.
  final Random? random;
}

/// 단어 조립 문제 만들기 (AD-13). 단어장에서 최대 [maxQuestions]개를 무작위로 뽑는다.
final class CreateAssemblyGame
    implements UseCase<List<AssemblyQuestion>, CreateAssemblyGameParams> {
  const CreateAssemblyGame(this._repository);

  static const maxQuestions = 10;

  final VocabularyRepository _repository;

  @override
  Future<List<AssemblyQuestion>> call(CreateAssemblyGameParams params) async {
    final random = params.random ?? Random();
    final words = await _wordsOf(_repository, params.selection);
    if (words.isEmpty) return const [];
    final targets = ([...words]..shuffle(random)).take(maxQuestions);
    return [
      for (final word in targets)
        AssemblyQuestion.build(
          word,
          params.mode,
          others: words,
          random: random,
        ),
    ];
  }
}

class GetWordsOfTheDayParams {
  const GetWordsOfTheDayParams(this.date, {this.skip = 0});

  final DateTime date;

  /// "다른 단어"를 누른 횟수. 누를 때마다 다음 [GetWordsOfTheDay.count]개로 넘어간다.
  final int skip;
}

/// 오늘의 단어 고르기 (AD-14, 새 시안 "홈"): 직접 만든 모든 단어장의 단어 중 날짜로 정한 순서에서 [count]개.
/// 직접 담은 단어가 하나도 없으면 먼저 받은 기본 제공 단어장 하나에서 고른다 (AD-24).
/// 같은 날에는 같은 단어가 나온다 (단어를 새로 저장하면 바뀔 수 있다). 외우지 않은 단어를 먼저 보여 준다.
final class GetWordsOfTheDay
    implements UseCase<List<VocabularyWord>, GetWordsOfTheDayParams> {
  const GetWordsOfTheDay(this._repository);

  static const count = 3;

  final VocabularyRepository _repository;

  @override
  Future<List<VocabularyWord>> call(GetWordsOfTheDayParams params) async {
    final unique = <int, VocabularyWord>{};
    for (final book in await _repository.wordbooks()) {
      // 직접 만든 단어장이 먼저 온다.
      if (book.isBuiltIn && unique.isNotEmpty) break;
      for (final word in await _repository.words(book.id)) {
        unique.putIfAbsent(word.id, () => word);
      }
    }
    if (unique.isEmpty) return const [];
    final date = params.date;
    final day = DateTime.utc(
      date.year,
      date.month,
      date.day,
    ).difference(DateTime.utc(2000)).inDays;
    final all = unique.values.toList()..sort((a, b) => a.id.compareTo(b.id));
    all.shuffle(Random(day));
    final ordered = [
      for (final w in all)
        if (!w.memorized) w,
      for (final w in all)
        if (w.memorized) w,
    ];
    final length = ordered.length < count ? ordered.length : count;
    return [
      for (var i = 0; i < length; i++)
        ordered[(params.skip * count + i) % ordered.length],
    ];
  }
}

/// 단어가 들어 있는 단어장마다의 진도.
final class GetWordProgress implements UseCase<List<WordbookProgress>, int> {
  const GetWordProgress(this._repository);

  final VocabularyRepository _repository;

  @override
  Future<List<WordbookProgress>> call(int id) => _repository.progressOf(id);
}

class FindSameWordParams {
  const FindSameWordParams(this.draft);

  final WordDraft draft;
}

/// 저장하기 전에 같은 단어(글자 · 언어쌍)가 이미 있는지 찾는다. 있으면 그 단어.
final class FindSameWord
    implements UseCase<VocabularyWord?, FindSameWordParams> {
  const FindSameWord(this._repository);

  final VocabularyRepository _repository;

  @override
  Future<VocabularyWord?> call(FindSameWordParams params) {
    final draft = params.draft;
    final word = draft.word.trim();
    if (word.isEmpty) return Future.value();
    return _repository.findSame(
      word,
      draft.sourceLanguage,
      draft.targetLanguage,
    );
  }
}

class MeaningParams {
  const MeaningParams(this.id, this.draft);

  /// 단어 id (뜻 더하기) 또는 뜻 id (뜻 고치기).
  final int id;
  final WordDraft draft;
}

/// 단어에 뜻 더하기. 비었거나 같은 뜻이 이미 있으면 false.
final class AddWordMeaning implements UseCase<bool, MeaningParams> {
  const AddWordMeaning(this._repository);

  final VocabularyRepository _repository;

  @override
  Future<bool> call(MeaningParams params) {
    if (params.draft.meaning.trim().isEmpty) return Future.value(false);
    return _repository.addMeaning(params.id, params.draft);
  }
}

/// 뜻 하나 고치기. 비었거나 같은 단어의 다른 뜻과 겹치면 false.
final class UpdateWordMeaning implements UseCase<bool, MeaningParams> {
  const UpdateWordMeaning(this._repository);

  final VocabularyRepository _repository;

  @override
  Future<bool> call(MeaningParams params) {
    if (params.draft.meaning.trim().isEmpty) return Future.value(false);
    return _repository.updateMeaning(params.id, params.draft);
  }
}

/// 뜻 하나 지우기. 마지막 뜻이면 false.
final class DeleteWordMeaning implements UseCase<bool, int> {
  const DeleteWordMeaning(this._repository);

  final VocabularyRepository _repository;

  @override
  Future<bool> call(int meaningId) => _repository.deleteMeaning(meaningId);
}

/// 단어장 색 · 아이콘 · 언어 바꾸기 (AD-23).
final class UpdateWordbookStyle implements UseCase<void, WordbookStyleParams> {
  const UpdateWordbookStyle(this._repository);

  final VocabularyRepository _repository;

  @override
  Future<void> call(WordbookStyleParams params) =>
      _repository.updateWordbookStyle(
        params.id,
        color: params.color,
        icon: params.icon,
        language: params.language,
      );
}

class WordbookStyleParams {
  const WordbookStyleParams(this.id, {this.color, this.icon, this.language});

  final int id;
  final int? color;
  final String? icon;
  final String? language;
}

/// 최근 틀린 단어 (AD-23, 홈 "모르는 단어").
final class GetRecentWrongWords implements UseCase<List<WrongWord>, int> {
  const GetRecentWrongWords(this._repository);

  final VocabularyRepository _repository;

  @override
  Future<List<WrongWord>> call(int limit) =>
      _repository.recentWrongWords(limit);
}

class SpeakTextParams {
  const SpeakTextParams(this.text, this.languageCode);

  final String text;

  /// BCP-47 언어 코드.
  final String languageCode;
}

/// 발음 듣기: 기기의 음성 합성으로 읽는다.
final class SpeakText implements UseCase<void, SpeakTextParams> {
  const SpeakText(this._repository);

  final SpeechRepository _repository;

  @override
  Future<void> call(SpeakTextParams params) =>
      _repository.speak(params.text, params.languageCode);
}
