import 'data/datasources/speech_native_data_source.dart';
import 'data/repositories/search_history_repository_impl.dart';
import 'data/repositories/speech_repository_impl.dart';
import 'domain/repositories/search_history_repository.dart';
import 'domain/usecases/search_history_usecases.dart';
import 'domain/repositories/speech_repository.dart';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/bridge/bridge_providers.dart';
import '../study_log/di.dart';
import 'data/datasources/vocabulary_native_data_source.dart';
import 'data/repositories/vocabulary_repository_impl.dart';
import 'data/datasources/built_in_wordbook_native_data_source.dart';
import 'data/repositories/built_in_wordbook_repository_impl.dart';
import 'domain/repositories/built_in_wordbook_repository.dart';
import 'domain/repositories/vocabulary_repository.dart';
import 'domain/usecases/built_in_wordbook_usecases.dart';
import 'domain/usecases/vocabulary_usecases.dart';

part 'di.g.dart';

// 단어장 기능의 의존성 연결 (D-018). 테스트는 vocabularyRepositoryProvider를 바꿔 끼운다.

@Riverpod(keepAlive: true)
VocabularyRepository vocabularyRepository(Ref ref) => VocabularyRepositoryImpl(
  VocabularyNativeDataSource(ref.watch(vocabularyHostApiProvider)),
  onStudied: ref.watch(studyLogRepositoryProvider).markToday,
);

@Riverpod(keepAlive: true)
BuiltInWordbookRepository builtInWordbookRepository(Ref ref) =>
    BuiltInWordbookRepositoryImpl(
      BuiltInWordbookNativeDataSource(
        ref.watch(builtInWordbookHostApiProvider),
      ),
    );

@riverpod
GetBuiltInWordbooks getBuiltInWordbooks(Ref ref) =>
    GetBuiltInWordbooks(ref.watch(builtInWordbookRepositoryProvider));

@riverpod
DownloadBuiltInWordbook downloadBuiltInWordbook(Ref ref) =>
    DownloadBuiltInWordbook(ref.watch(builtInWordbookRepositoryProvider));

@riverpod
GetWordbooks getWordbooks(Ref ref) =>
    GetWordbooks(ref.watch(vocabularyRepositoryProvider));

@riverpod
CreateWordbook createWordbook(Ref ref) =>
    CreateWordbook(ref.watch(vocabularyRepositoryProvider));

@riverpod
RenameWordbook renameWordbook(Ref ref) =>
    RenameWordbook(ref.watch(vocabularyRepositoryProvider));

@riverpod
DeleteWordbook deleteWordbook(Ref ref) =>
    DeleteWordbook(ref.watch(vocabularyRepositoryProvider));

@riverpod
GetWords getWords(Ref ref) => GetWords(ref.watch(vocabularyRepositoryProvider));

@riverpod
GetAllWords getAllWords(Ref ref) =>
    GetAllWords(ref.watch(vocabularyRepositoryProvider));

@riverpod
GetWord getWord(Ref ref) => GetWord(ref.watch(vocabularyRepositoryProvider));

@riverpod
MoveWord moveWord(Ref ref) => MoveWord(ref.watch(vocabularyRepositoryProvider));

@riverpod
AddWordToWordbook addWordToWordbook(Ref ref) =>
    AddWordToWordbook(ref.watch(vocabularyRepositoryProvider));

@riverpod
RemoveWordFromWordbook removeWordFromWordbook(Ref ref) =>
    RemoveWordFromWordbook(ref.watch(vocabularyRepositoryProvider));

@riverpod
GetWordWordbookIds getWordWordbookIds(Ref ref) =>
    GetWordWordbookIds(ref.watch(vocabularyRepositoryProvider));

@riverpod
GetWordProgress getWordProgress(Ref ref) =>
    GetWordProgress(ref.watch(vocabularyRepositoryProvider));

@riverpod
FindSameWord findSameWord(Ref ref) =>
    FindSameWord(ref.watch(vocabularyRepositoryProvider));

@riverpod
AddWordMeaning addWordMeaning(Ref ref) =>
    AddWordMeaning(ref.watch(vocabularyRepositoryProvider));

@riverpod
UpdateWordMeaning updateWordMeaning(Ref ref) =>
    UpdateWordMeaning(ref.watch(vocabularyRepositoryProvider));

@riverpod
DeleteWordMeaning deleteWordMeaning(Ref ref) =>
    DeleteWordMeaning(ref.watch(vocabularyRepositoryProvider));

@riverpod
DeleteWord deleteWord(Ref ref) =>
    DeleteWord(ref.watch(vocabularyRepositoryProvider));

@riverpod
RecordWordAnswers recordWordAnswers(Ref ref) =>
    RecordWordAnswers(ref.watch(vocabularyRepositoryProvider));

@riverpod
SetWordMemorized setWordMemorized(Ref ref) =>
    SetWordMemorized(ref.watch(vocabularyRepositoryProvider));

@riverpod
SaveWord saveWord(Ref ref) => SaveWord(ref.watch(vocabularyRepositoryProvider));

@riverpod
UpdateWord updateWord(Ref ref) =>
    UpdateWord(ref.watch(vocabularyRepositoryProvider));

@riverpod
CreateWordTest createWordTest(Ref ref) =>
    CreateWordTest(ref.watch(vocabularyRepositoryProvider));

@riverpod
CreateFlashcardDeck createFlashcardDeck(Ref ref) =>
    CreateFlashcardDeck(ref.watch(vocabularyRepositoryProvider));

@riverpod
CreateLineMatchGame createLineMatchGame(Ref ref) =>
    CreateLineMatchGame(ref.watch(vocabularyRepositoryProvider));

@riverpod
CreateFallingGame createFallingGame(Ref ref) =>
    CreateFallingGame(ref.watch(vocabularyRepositoryProvider));

@riverpod
CreateAssemblyGame createAssemblyGame(Ref ref) =>
    CreateAssemblyGame(ref.watch(vocabularyRepositoryProvider));

@riverpod
GetWordsOfTheDay getWordsOfTheDay(Ref ref) =>
    GetWordsOfTheDay(ref.watch(vocabularyRepositoryProvider));

@riverpod
SpeechRepository speechRepository(Ref ref) =>
    SpeechRepositoryImpl(SpeechNativeDataSource());

@riverpod
SpeakText speakText(Ref ref) => SpeakText(ref.watch(speechRepositoryProvider));

@riverpod
UpdateWordbookStyle updateWordbookStyle(Ref ref) =>
    UpdateWordbookStyle(ref.watch(vocabularyRepositoryProvider));

@riverpod
GetRecentWrongWords getRecentWrongWords(Ref ref) =>
    GetRecentWrongWords(ref.watch(vocabularyRepositoryProvider));

@Riverpod(keepAlive: true)
SearchHistoryRepository searchHistoryRepository(Ref ref) =>
    SearchHistoryRepositoryImpl();

@riverpod
GetRecentSearches getRecentSearches(Ref ref) =>
    GetRecentSearches(ref.watch(searchHistoryRepositoryProvider));

@riverpod
AddRecentSearch addRecentSearch(Ref ref) =>
    AddRecentSearch(ref.watch(searchHistoryRepositoryProvider));

@riverpod
RemoveRecentSearch removeRecentSearch(Ref ref) =>
    RemoveRecentSearch(ref.watch(searchHistoryRepositoryProvider));

@riverpod
ClearRecentSearches clearRecentSearches(Ref ref) =>
    ClearRecentSearches(ref.watch(searchHistoryRepositoryProvider));
