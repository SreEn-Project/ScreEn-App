import 'dart:async';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:translation_poc_app/features/settings/domain/entities/app_theme_choice.dart';
import 'package:translation_poc_app/features/about/di.dart';
import 'package:translation_poc_app/features/about/domain/entities/app_info.dart';
import 'package:translation_poc_app/features/about/domain/repositories/app_info_repository.dart';
import 'package:translation_poc_app/features/settings/di.dart';
import 'package:translation_poc_app/features/settings/domain/entities/translator_settings.dart';
import 'package:translation_poc_app/features/settings/domain/repositories/settings_repository.dart';
import 'package:translation_poc_app/features/history/di.dart';
import 'package:translation_poc_app/features/history/domain/entities/history_entry.dart';
import 'package:translation_poc_app/features/history/domain/repositories/history_repository.dart';
import 'package:translation_poc_app/features/models/di.dart';
import 'package:translation_poc_app/features/models/domain/entities/ai_model_status.dart';
import 'package:translation_poc_app/features/models/domain/repositories/ai_model_repository.dart';
import 'package:translation_poc_app/features/models/domain/repositories/model_repository.dart';
import 'package:translation_poc_app/features/permission/di.dart';
import 'package:translation_poc_app/features/permission/domain/entities/app_permissions.dart';
import 'package:translation_poc_app/features/permission/domain/repositories/permission_repository.dart';
import 'package:translation_poc_app/features/study_goal/di.dart';
import 'package:translation_poc_app/features/study_goal/domain/entities/study_goal.dart';
import 'package:translation_poc_app/features/study_goal/domain/repositories/study_goal_repository.dart';
import 'package:translation_poc_app/features/vocabulary/di.dart';
import 'package:translation_poc_app/features/vocabulary/domain/repositories/speech_repository.dart';
import 'package:translation_poc_app/features/vocabulary/domain/entities/vocabulary.dart';
import 'package:translation_poc_app/features/vocabulary/domain/entities/built_in_wordbook.dart';
import 'package:translation_poc_app/features/vocabulary/domain/repositories/built_in_wordbook_repository.dart';
import 'package:translation_poc_app/features/vocabulary/domain/repositories/vocabulary_repository.dart';
import 'package:translation_poc_app/features/service/di.dart';
import 'package:translation_poc_app/features/service/domain/entities/service_status.dart';
import 'package:translation_poc_app/features/service/domain/repositories/service_repository.dart';

/// 네이티브 없이 화면을 띄우는 위젯 · 스크린샷 테스트용 가짜 서비스.
class FakeServiceRepository implements ServiceRepository {
  FakeServiceRepository([this._state = ServiceStatus.stopped]);

  ServiceStatus _state;

  @override
  Future<ServiceStatus> currentStatus() async => _state;

  @override
  Stream<ServiceStatus> watchStatus() => const Stream.empty();

  @override
  Future<void> start() async => _state = ServiceStatus.running;

  @override
  Future<void> stop() async => _state = ServiceStatus.stopped;
}

/// 요청하면 바로 허용되는 가짜 권한.
class FakePermissionRepository implements PermissionRepository {
  FakePermissionRepository({this.overlay = false, this.notification = false});

  bool overlay;
  bool notification;

  @override
  Future<AppPermissions> check() async =>
      AppPermissions(overlay: overlay, notification: notification);

  @override
  Future<void> requestNotification() async => notification = true;

  @override
  Future<void> requestOverlay() async => overlay = true;
}

/// 기본 설정을 돌려주는 가짜 설정 저장소 (바꾸면 기억만 한다).
class FakeSettingsRepository implements SettingsRepository {
  FakeSettingsRepository([this.settings = const TranslatorSettings()]);

  TranslatorSettings settings;

  @override
  Future<TranslatorSettings> load() async => settings;

  @override
  Stream<TranslatorSettings> watch() => const Stream.empty();

  @override
  Future<void> setTargetLanguage(String languageCode) async =>
      settings = settings.copyWith(targetLanguage: languageCode);

  @override
  Future<void> setSourceLanguage(String languageCode) async =>
      settings = settings.copyWith(sourceLanguage: languageCode);

  @override
  Future<void> setTheme(AppThemeChoice theme) async => nativeTheme = theme;

  AppThemeChoice? nativeTheme;

  @override
  Future<void> setSaveHistory(bool enabled) async =>
      settings = settings.copyWith(saveHistory: enabled);

  @override
  Future<void> setAiTranslation(bool enabled) async =>
      settings = settings.copyWith(aiTranslation: enabled);

  int cacheSize = 134217728;

  @override
  Future<int> cacheBytes() async => cacheSize;

  @override
  Future<void> clearCache() async => cacheSize = 0;

  @override
  Future<void> setCaptureMode(CaptureMode mode) async =>
      settings = settings.copyWith(captureMode: mode);

  @override
  Future<void> setDisplayMode(DisplayMode mode) async =>
      settings = settings.copyWith(
        displayMode: mode,
        // 네이티브처럼: 덮어쓰기가 아니면 자동 번역을 끈다.
        autoTranslate: mode == DisplayMode.overlay && settings.autoTranslate,
      );

  @override
  Future<void> setQuickLanguages(List<String> languageCodes) async =>
      settings = settings.copyWith(quickLanguages: languageCodes);

  @override
  Future<void> setAutoTranslate(bool enabled) async =>
      settings = settings.copyWith(autoTranslate: enabled);

  @override
  Future<void> setAutoShowDelayMs(int ms) async =>
      settings = settings.copyWith(autoShowDelayMs: ms);

  @override
  Future<void> setHideAfterInteractionMs(int ms) async =>
      settings = settings.copyWith(hideAfterInteractionMs: ms);

  @override
  Future<void> setWifiOnlyModelDownload(bool enabled) async =>
      settings = settings.copyWith(wifiOnlyModelDownload: enabled);

  @override
  Future<void> setButtonSizeDp(int dp) async =>
      settings = settings.copyWith(buttonSizeDp: dp);

  @override
  Future<void> setButtonOpacityPercent(int percent) async =>
      settings = settings.copyWith(buttonOpacityPercent: percent);

  @override
  Future<void> resetFixedRegion() async =>
      settings = settings.copyWith(hasFixedRegion: false);

  @override
  Future<void> setOnboardingCompleted(bool completed) async =>
      settings = settings.copyWith(onboardingCompleted: completed);

  @override
  Future<void> setAiTone(AiTone tone) async =>
      settings = settings.copyWith(aiTone: tone);

  @override
  Future<void> setGlossary(List<GlossaryEntry> entries) async =>
      settings = settings.copyWith(glossary: entries);
}

/// 받은 모델을 기억만 하는 가짜 모델 저장소.
class FakeModelRepository implements ModelRepository {
  FakeModelRepository([Set<String> installed = const {'ko', 'en'}])
    : installed = {...installed};

  final Set<String> installed;

  @override
  Future<Set<String>> downloaded() async => {...installed};

  @override
  Future<void> download(String languageCode, {required bool wifiOnly}) async =>
      installed.add(languageCode);

  @override
  Future<void> delete(String languageCode) async =>
      installed.remove(languageCode);
}

/// 온디바이스 번역 AI 모델을 메모리에서 흉내 내는 가짜 저장소 (NA-27). [start]하면 받는 중이 되고 [finish]로 끝낸다.
class FakeAiModelRepository implements AiModelRepository {
  FakeAiModelRepository([AiModelStatus status = const AiModelStatus()])
    : current = status;

  AiModelStatus current;
  bool? lastWifiOnly;

  @override
  Future<AiModelStatus> status() async => current;

  @override
  Future<AiModelDownloadInfo> downloadInfo() async => const AiModelDownloadInfo(
    version: '1',
    sizeBytes: 1000,
    wifiConnected: true,
    freeBytes: 1 << 40,
  );

  @override
  Future<void> start({required bool wifiOnly}) async {
    lastWifiOnly = wifiOnly;
    current = const AiModelStatus(
      phase: AiModelPhase.downloading,
      downloadedBytes: 100,
      totalBytes: 1000,
    );
  }

  void finish() => current = const AiModelStatus(
    phase: AiModelPhase.installed,
    downloadedBytes: 1000,
    totalBytes: 1000,
  );

  @override
  Future<void> cancel() async =>
      current = const AiModelStatus(downloadedBytes: 100);

  @override
  Future<void> delete() async => current = const AiModelStatus();
}

/// 기록을 메모리에 들고 있는 가짜 번역 기록 저장소 (최신순).
class FakeHistoryRepository implements HistoryRepository {
  FakeHistoryRepository([List<HistoryEntry> entries = const []])
    : entries = [...entries];

  final List<HistoryEntry> entries;

  @override
  Future<List<HistoryEntry>> search({
    String query = '',
    DateTime? since,
    required int limit,
  }) async {
    final q = query.toLowerCase();
    return entries
        .where(
          (e) =>
              (since == null || !e.translatedAt.isBefore(since)) &&
              (q.isEmpty ||
                  e.original.toLowerCase().contains(q) ||
                  e.translated.toLowerCase().contains(q)),
        )
        .take(limit)
        .toList();
  }

  @override
  Future<void> delete(int id) async => entries.removeWhere((e) => e.id == id);

  @override
  Future<void> clear() async => entries.clear();
}

/// 고정된 앱 버전을 돌려주는 가짜 앱 정보.
class FakeAppInfoRepository implements AppInfoRepository {
  const FakeAppInfoRepository();

  @override
  Future<AppInfo> load() async =>
      const AppInfo(version: '1.2.3', buildNumber: '45');
}

/// 메모리에 단어장 · 단어를 두는 가짜 저장소. 네이티브 Room 규칙을 따라 한다:
/// 이름 중복 금지, 옮길 때 같은 단어가 있으면 합침.
/// 기본 제공 단어장: 받으면 [vocabulary]에 단어장이 생긴다.
class FakeBuiltInWordbookRepository implements BuiltInWordbookRepository {
  FakeBuiltInWordbookRepository({this.books = const [], this.vocabulary});

  final List<BuiltInWordbook> books;
  final FakeVocabularyRepository? vocabulary;
  BuiltInDownloadResult result = BuiltInDownloadResult.done;
  Completer<void>? gate;
  final List<String> downloads = [];

  @override
  Future<List<BuiltInWordbook>> catalog() async => books;

  @override
  Future<BuiltInDownloadResult> download(String id, String name) async {
    downloads.add(id);
    await gate?.future;
    if (result == BuiltInDownloadResult.done) {
      vocabulary?.books.add(
        Wordbook(
          id: 900 + downloads.length,
          name: name,
          wordCount: 0,
          memorizedCount: 0,
          createdAt: DateTime(2026, 12, 24),
          builtInId: id,
        ),
      );
    }
    return result;
  }
}

class FakeVocabularyRepository implements VocabularyRepository {
  FakeVocabularyRepository({
    List<Wordbook> books = const [],
    List<VocabularyWord> words = const [],
  }) : books = [...books],
       savedWords = [...words];

  final List<Wordbook> books;
  final List<VocabularyWord> savedWords;

  int _nextId = 100;

  /// 단어 id → 대표 단어장([VocabularyWord.wordbookId]) 말고 더 들어 있는 단어장 id.
  final Map<int, Set<int>> extraBooks = {};

  bool _in(VocabularyWord w, int bookId) =>
      w.wordbookId == bookId || (extraBooks[w.id]?.contains(bookId) ?? false);

  Wordbook _counted(Wordbook book) {
    final inBook = savedWords.where((w) => _in(w, book.id));
    return Wordbook(
      id: book.id,
      name: book.name,
      wordCount: inBook.length,
      memorizedCount: inBook.where((w) => w.memorized).length,
      createdAt: book.createdAt,
      color: book.color,
      icon: book.icon,
      language: book.language,
      correctCount: inBook.fold(0, (a, w) => a + w.correctCount),
      attemptCount: inBook.fold(0, (a, w) => a + w.attemptCount),
      builtInId: book.builtInId,
    );
  }

  @override
  Future<List<Wordbook>> wordbooks() async => [
    for (final b in books) _counted(b),
  ];

  @override
  Future<Wordbook?> createWordbook(String name) async {
    if (name.isEmpty) return null;
    for (final book in books) {
      if (book.name == name) return _counted(book);
    }
    final book = Wordbook(
      id: _nextId++,
      name: name,
      wordCount: 0,
      memorizedCount: 0,
      createdAt: DateTime(2026, 10, 6),
    );
    books.add(book);
    return book;
  }

  @override
  Future<bool> renameWordbook(int id, String name) async {
    if (name.isEmpty) return false;
    for (final book in books) {
      if (book.name == name) return book.id == id;
    }
    final index = books.indexWhere((b) => b.id == id);
    final old = books[index];
    books[index] = Wordbook(
      id: id,
      name: name,
      wordCount: old.wordCount,
      memorizedCount: old.memorizedCount,
      createdAt: old.createdAt,
      color: old.color,
      icon: old.icon,
      language: old.language,
    );
    return true;
  }

  @override
  Future<void> deleteWordbook(int id) async {
    books.removeWhere((b) => b.id == id);
    savedWords.removeWhere(
      (w) => w.wordbookId == id && !extraBooks.containsKey(w.id),
    );
    for (final extra in extraBooks.values) {
      extra.remove(id);
    }
  }

  @override
  Future<List<VocabularyWord>> words(
    int wordbookId, {
    String query = '',
    WordSort sort = WordSort.newest,
  }) async {
    final q = query.toLowerCase();
    final found =
        [
              for (final w in savedWords)
                if (_in(w, wordbookId)) _view(w, wordbookId),
            ]
            .where(
              (w) =>
                  true &&
                  (q.isEmpty ||
                      w.word.toLowerCase().contains(q) ||
                      w.meaning.toLowerCase().contains(q)),
            )
            .toList();
    found.sort(
      (a, b) => switch (sort) {
        WordSort.newest => b.savedAt.compareTo(a.savedAt),
        WordSort.oldest => a.savedAt.compareTo(b.savedAt),
        WordSort.alphabetical => a.word.toLowerCase().compareTo(
          b.word.toLowerCase(),
        ),
        WordSort.accuracyHigh ||
        WordSort.accuracyLow => b.savedAt.compareTo(a.savedAt),
      },
    );
    return found;
  }

  @override
  Future<VocabularyWord?> word(int id) async {
    final w = savedWords.where((w) => w.id == id).firstOrNull;
    return w == null ? null : _view(w, w.wordbookId);
  }

  /// 단어장 [bookId]에서 본 단어: 그 단어장의 진도와 모든 뜻을 담는다.
  VocabularyWord _view(VocabularyWord w, int bookId) {
    final progress = bookId == w.wordbookId
        ? WordbookProgress(
            wordbookId: bookId,
            memorized: w.memorized,
            correctCount: w.correctCount,
            attemptCount: w.attemptCount,
          )
        : (_progress['${w.id}:$bookId'] ??
              WordbookProgress(wordbookId: bookId, memorized: false));
    return _copy(
      w,
      wordbookId: bookId,
      memorized: progress.memorized,
      correctCount: progress.correctCount,
      attemptCount: progress.attemptCount,
      meanings: [
        WordMeaning(
          id: -w.id,
          meaning: w.meaning,
          contextMeaning: w.contextMeaning,
          sentence: w.sentence,
          sourceApp: w.sourceApp,
        ),
        ...?extraMeanings[w.id],
      ],
    );
  }

  /// (단어, 대표가 아닌 단어장) → 진도.
  final Map<String, WordbookProgress> _progress = {};

  /// 단어 id → 대표 뜻 말고 더 있는 뜻.
  final Map<int, List<WordMeaning>> extraMeanings = {};
  int _nextMeaningId = 1000;

  @override
  Future<List<WordbookProgress>> progressOf(int id) async {
    final w = savedWords.where((w) => w.id == id).firstOrNull;
    if (w == null) return [];
    return [
      for (final bookId in await wordbookIdsOf(id))
        () {
          final v = _view(w, bookId);
          return WordbookProgress(
            wordbookId: bookId,
            memorized: v.memorized,
            correctCount: v.correctCount,
            attemptCount: v.attemptCount,
          );
        }(),
    ];
  }

  @override
  Future<VocabularyWord?> findSame(
    String word,
    String sourceLanguage,
    String targetLanguage,
  ) async {
    final w = savedWords
        .where(
          (w) =>
              w.word == word &&
              w.sourceLanguage == sourceLanguage &&
              w.targetLanguage == targetLanguage,
        )
        .firstOrNull;
    return w == null ? null : _view(w, w.wordbookId);
  }

  @override
  Future<bool> addMeaning(int id, WordDraft draft) async {
    final w = savedWords.where((w) => w.id == id).firstOrNull;
    final meaning = draft.meaning.trim();
    if (w == null || meaning.isEmpty) return false;
    final all = _view(w, w.wordbookId).meanings;
    if (all.any((m) => m.meaning.toLowerCase() == meaning.toLowerCase())) {
      return false;
    }
    (extraMeanings[id] ??= []).add(
      WordMeaning(
        id: _nextMeaningId++,
        meaning: meaning,
        contextMeaning: draft.contextMeaning,
        sentence: draft.sentence,
      ),
    );
    return true;
  }

  @override
  Future<bool> updateMeaning(int meaningId, WordDraft draft) async {
    final meaning = draft.meaning.trim();
    if (meaning.isEmpty) return false;
    if (meaningId < 0) {
      final i = savedWords.indexWhere((w) => w.id == -meaningId);
      if (i < 0) return false;
      final w = savedWords[i];
      savedWords[i] = VocabularyWord(
        id: w.id,
        wordbookId: w.wordbookId,
        word: w.word,
        meaning: meaning,
        pronunciation: w.pronunciation,
        partOfSpeech: w.partOfSpeech,
        contextMeaning: draft.contextMeaning,
        sentence: draft.sentence,
        sourceApp: w.sourceApp,
        sourceLanguage: w.sourceLanguage,
        targetLanguage: w.targetLanguage,
        memorized: w.memorized,
        savedAt: w.savedAt,
        correctCount: w.correctCount,
        attemptCount: w.attemptCount,
      );
      return true;
    }
    for (final list in extraMeanings.values) {
      final i = list.indexWhere((m) => m.id == meaningId);
      if (i < 0) continue;
      list[i] = WordMeaning(
        id: meaningId,
        meaning: meaning,
        contextMeaning: draft.contextMeaning,
        sentence: draft.sentence,
      );
      return true;
    }
    return false;
  }

  @override
  Future<bool> deleteMeaning(int meaningId) async {
    if (meaningId < 0) {
      // 대표 뜻을 지우면 다음 뜻이 대표가 된다.
      final id = -meaningId;
      final extras = extraMeanings[id];
      if (extras == null || extras.isEmpty) return false;
      final next = extras.removeAt(0);
      await updateMeaning(
        meaningId,
        WordDraft(
          word: '',
          meaning: next.meaning,
          contextMeaning: next.contextMeaning,
          sentence: next.sentence,
          sourceLanguage: 'en',
          targetLanguage: 'ko',
        ),
      );
      return true;
    }
    for (final list in extraMeanings.values) {
      if (list.any((m) => m.id == meaningId)) {
        list.removeWhere((m) => m.id == meaningId);
        return true;
      }
    }
    return false;
  }

  VocabularyWord _copy(
    VocabularyWord w, {
    int? wordbookId,
    bool? memorized,
    int? correctCount,
    int? attemptCount,
    List<WordMeaning>? meanings,
  }) => VocabularyWord(
    meanings: meanings ?? w.meanings,
    id: w.id,
    wordbookId: wordbookId ?? w.wordbookId,
    word: w.word,
    meaning: w.meaning,
    pronunciation: w.pronunciation,
    partOfSpeech: w.partOfSpeech,
    contextMeaning: w.contextMeaning,
    sentence: w.sentence,
    sourceApp: w.sourceApp,
    sourceLanguage: w.sourceLanguage,
    targetLanguage: w.targetLanguage,
    memorized: memorized ?? w.memorized,
    savedAt: w.savedAt,
    correctCount: correctCount ?? w.correctCount,
    attemptCount: attemptCount ?? w.attemptCount,
  );

  @override
  Future<List<int>> wordbookIdsOf(int id) async {
    final w = savedWords.where((w) => w.id == id).firstOrNull;
    if (w == null) return [];
    return ({w.wordbookId, ...?extraBooks[id]}.toList()..sort());
  }

  @override
  Future<bool> addToWordbook(int id, int wordbookId) async {
    final w = savedWords.where((w) => w.id == id).firstOrNull;
    if (w == null || _in(w, wordbookId)) return false;
    if (savedWords.any((o) => _in(o, wordbookId) && o.word == w.word)) {
      return false;
    }
    (extraBooks[id] ??= {}).add(wordbookId);
    return true;
  }

  @override
  Future<void> removeFromWordbook(int id, int wordbookId) async {
    final index = savedWords.indexWhere((w) => w.id == id);
    if (index < 0) return;
    final ids = (await wordbookIdsOf(id))..remove(wordbookId);
    if (ids.isEmpty) {
      savedWords.removeAt(index);
      extraBooks.remove(id);
      return;
    }
    extraBooks[id] = {...ids.skip(1)};
    savedWords[index] = _copy(savedWords[index], wordbookId: ids.first);
  }

  @override
  Future<void> moveWord(int id, int fromWordbookId, int toWordbookId) async {
    final index = savedWords.indexWhere((w) => w.id == id);
    final moving = savedWords[index];
    final duplicate = savedWords.any(
      (w) => _in(w, toWordbookId) && w.word == moving.word,
    );
    if (!duplicate) await addToWordbook(id, toWordbookId);
    await removeFromWordbook(id, fromWordbookId);
  }

  @override
  Future<void> deleteWord(int id) async =>
      savedWords.removeWhere((w) => w.id == id);

  @override
  Future<void> setMemorized(int wordbookId, int id, bool memorized) async {
    final index = savedWords.indexWhere((w) => w.id == id);
    final w = savedWords[index];
    if (w.wordbookId == wordbookId) {
      savedWords[index] = _copy(w, memorized: memorized);
      return;
    }
    final old = _view(w, wordbookId);
    _progress['$id:$wordbookId'] = WordbookProgress(
      wordbookId: wordbookId,
      memorized: memorized,
      correctCount: old.correctCount,
      attemptCount: old.attemptCount,
    );
  }

  /// 테스트에서 확인하려고 받은 결과를 모아 둔다.
  final List<WordAnswer> recorded = [];

  @override
  Future<void> recordAnswers(List<WordAnswer> answers) async {
    recorded.addAll(answers);
    for (final a in answers) {
      final i = savedWords.indexWhere((w) => w.id == a.wordId);
      if (i < 0) continue;
      final w = savedWords[i];
      if (w.wordbookId == a.wordbookId) {
        savedWords[i] = _copy(
          w,
          correctCount: w.correctCount + (a.correct ? 1 : 0),
          attemptCount: w.attemptCount + 1,
        );
        continue;
      }
      final old = _view(w, a.wordbookId);
      _progress['${a.wordId}:${a.wordbookId}'] = WordbookProgress(
        wordbookId: a.wordbookId,
        memorized: old.memorized,
        correctCount: old.correctCount + (a.correct ? 1 : 0),
        attemptCount: old.attemptCount + 1,
      );
    }
  }

  @override
  Future<int?> saveWord(int wordbookId, WordDraft draft) async {
    final text = draft.word.trim();
    final meaning = draft.meaning.trim();
    if (text.isEmpty || meaning.isEmpty) return null;
    // 같은 단어가 있으면(어느 단어장이든) 그 단어를 이 단어장에도 넣고 새 뜻이면 뜻을 더한다.
    final existing = savedWords
        .where(
          (w) =>
              w.word == text &&
              (_in(w, wordbookId) ||
                  (w.sourceLanguage == draft.sourceLanguage &&
                      w.targetLanguage == draft.targetLanguage)),
        )
        .firstOrNull;
    if (existing != null) {
      if (!_in(existing, wordbookId)) {
        (extraBooks[existing.id] ??= {}).add(wordbookId);
      }
      await addMeaning(existing.id, draft);
      return existing.id;
    }
    final id = _nextId++;
    savedWords.add(
      VocabularyWord(
        id: id,
        wordbookId: wordbookId,
        word: text,
        meaning: meaning,
        pronunciation: draft.pronunciation,
        partOfSpeech: draft.partOfSpeech,
        contextMeaning: draft.contextMeaning,
        sentence: draft.sentence,
        sourceLanguage: draft.sourceLanguage,
        targetLanguage: draft.targetLanguage,
        memorized: false,
        savedAt: DateTime(2026, 10, 7),
      ),
    );
    return id;
  }

  @override
  Future<bool> updateWord(int id, WordDraft draft) async {
    final i = savedWords.indexWhere((w) => w.id == id);
    final word = draft.word.trim();
    if (i < 0 || word.isEmpty || draft.meaning.trim().isEmpty) return false;
    final w = savedWords[i];
    if (savedWords.any(
      (o) => o.id != id && o.wordbookId == w.wordbookId && o.word == word,
    )) {
      return false;
    }
    savedWords[i] = VocabularyWord(
      id: w.id,
      wordbookId: w.wordbookId,
      word: word,
      meaning: draft.meaning.trim(),
      pronunciation: draft.pronunciation,
      partOfSpeech: draft.partOfSpeech,
      contextMeaning: draft.contextMeaning,
      sentence: draft.sentence,
      sourceApp: w.sourceApp,
      sourceLanguage: w.sourceLanguage,
      targetLanguage: w.targetLanguage,
      memorized: w.memorized,
      savedAt: w.savedAt,
      correctCount: w.correctCount,
      attemptCount: w.attemptCount,
    );
    return true;
  }

  final List<WrongWord> wrongWords = [];

  @override
  Future<void> updateWordbookStyle(
    int id, {
    int? color,
    String? icon,
    String? language,
  }) async {
    final i = books.indexWhere((b) => b.id == id);
    if (i < 0) return;
    final b = books[i];
    books[i] = Wordbook(
      id: b.id,
      name: b.name,
      wordCount: b.wordCount,
      memorizedCount: b.memorizedCount,
      createdAt: b.createdAt,
      correctCount: b.correctCount,
      attemptCount: b.attemptCount,
      color: color,
      icon: icon,
      language: language,
    );
  }

  @override
  Future<List<WrongWord>> recentWrongWords(int limit) async =>
      wrongWords.take(limit).toList();
}

/// 메모리 학습 목표 저장소 (AD-23).
class FakeStudyGoalRepository implements StudyGoalRepository {
  final List<StudyGoal> goals = [];
  final Map<DateTime, StudyDay> dayData = {};
  final Map<DateTime, Set<int>> checks = {};
  int sessions = 0;
  int seconds = 0;
  int _nextId = 1;

  DateTime _d(DateTime d) => DateTime(d.year, d.month, d.day);

  @override
  Future<List<StudyGoal>> goalsOn(DateTime date) async => [
    for (final g in goals)
      if (g.date == null || _d(g.date!) == _d(date)) g,
  ];

  @override
  Future<List<StudyGoal>> dailyGoals() async => [
    for (final g in goals)
      if (g.date == null) g,
  ];

  @override
  Future<Set<DateTime>> dayGoalDates(DateTime from, DateTime to) async => {
    for (final g in goals)
      if (g.date != null) _d(g.date!),
  };

  @override
  Future<Set<int>> checkedOn(DateTime date) async => {...?checks[_d(date)]};

  @override
  Future<List<StudyDay>> days(DateTime from, DateTime to) async {
    final out = <StudyDay>[];
    for (
      var d = _d(from);
      !d.isAfter(_d(to));
      d = d.add(const Duration(days: 1))
    ) {
      out.add(dayData[d] ?? StudyDay(date: d));
    }
    return out;
  }

  @override
  Future<void> setAutoGoal(GoalKind kind, int target, bool enabled) async {
    goals.removeWhere((g) => g.date == null && g.kind == kind);
    goals.add(
      StudyGoal(id: _nextId++, kind: kind, target: target, enabled: enabled),
    );
  }

  @override
  Future<int?> addCustomGoal(String title, {DateTime? date}) async {
    if (title.trim().isEmpty) return null;
    final id = _nextId++;
    goals.add(
      StudyGoal(
        id: id,
        kind: GoalKind.custom,
        title: title.trim(),
        target: 1,
        enabled: true,
        date: date == null ? null : _d(date),
      ),
    );
    return id;
  }

  @override
  Future<void> removeGoal(int id) async => goals.removeWhere((g) => g.id == id);

  @override
  Future<void> setChecked(int goalId, DateTime date, bool checked) async {
    final set = checks.putIfAbsent(_d(date), () => {});
    checked ? set.add(goalId) : set.remove(goalId);
  }

  @override
  Future<void> addStudyTime(int seconds) async => this.seconds += seconds;

  @override
  Future<void> addSession() async => sessions++;
}

/// 네이티브 연결 provider를 가짜로 바꾼다.
List<Override> fakeNativeOverrides({
  ServiceStatus service = ServiceStatus.stopped,
  bool permissionsGranted = false,
  bool onboardingCompleted = false,
  FakeSettingsRepository? settings,
  FakeVocabularyRepository? vocabulary,
  FakeBuiltInWordbookRepository? builtIn,
  FakeHistoryRepository? history,
  FakeStudyGoalRepository? study,
  FakeSpeechRepository? speech,
}) => [
  studyGoalRepositoryProvider.overrideWithValue(
    study ?? FakeStudyGoalRepository(),
  ),
  serviceRepositoryProvider.overrideWithValue(FakeServiceRepository(service)),
  settingsRepositoryProvider.overrideWithValue(
    settings ??
        FakeSettingsRepository(
          TranslatorSettings(onboardingCompleted: onboardingCompleted),
        ),
  ),
  appInfoRepositoryProvider.overrideWithValue(const FakeAppInfoRepository()),
  modelRepositoryProvider.overrideWithValue(FakeModelRepository()),
  historyRepositoryProvider.overrideWithValue(
    history ?? FakeHistoryRepository(),
  ),
  vocabularyRepositoryProvider.overrideWithValue(
    vocabulary ?? FakeVocabularyRepository(),
  ),
  builtInWordbookRepositoryProvider.overrideWithValue(
    builtIn ?? FakeBuiltInWordbookRepository(),
  ),
  speechRepositoryProvider.overrideWithValue(speech ?? FakeSpeechRepository()),
  permissionRepositoryProvider.overrideWithValue(
    FakePermissionRepository(
      overlay: permissionsGranted,
      notification: permissionsGranted,
    ),
  ),
];

class FakeSpeechRepository implements SpeechRepository {
  final spoken = <(String, String)>[];

  @override
  Future<void> speak(String text, String languageCode) async =>
      spoken.add((text, languageCode));
}
