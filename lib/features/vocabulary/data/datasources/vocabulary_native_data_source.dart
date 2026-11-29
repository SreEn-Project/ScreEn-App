import '../../../../core/bridge/translator_api.g.dart' as pigeon;

/// 네이티브 단어장 API(Pigeon, Room)를 감싼다.
class VocabularyNativeDataSource {
  const VocabularyNativeDataSource(this._api);

  final pigeon.VocabularyHostApi _api;

  Future<List<pigeon.Wordbook>> getWordbooks() => _api.getWordbooks();

  Future<pigeon.Wordbook?> createWordbook(String name) =>
      _api.createWordbook(name);

  Future<bool> renameWordbook(int id, String name) =>
      _api.renameWordbook(id, name);

  Future<void> deleteWordbook(int id) => _api.deleteWordbook(id);

  Future<List<pigeon.VocabWord>> getWords(
    int wordbookId,
    String query,
    pigeon.VocabSort sort,
  ) => _api.getWords(wordbookId, query, sort);

  Future<pigeon.VocabWord?> getWord(int id) => _api.getWord(id);

  Future<List<int>> getWordWordbookIds(int id) => _api.getWordWordbookIds(id);

  Future<void> moveWord(int id, int fromWordbookId, int toWordbookId) =>
      _api.moveWord(id, fromWordbookId, toWordbookId);

  Future<bool> addWordToWordbook(int id, int wordbookId) =>
      _api.addWordToWordbook(id, wordbookId);

  Future<void> removeWordFromWordbook(int id, int wordbookId) =>
      _api.removeWordFromWordbook(id, wordbookId);

  Future<void> deleteWord(int id) => _api.deleteWord(id);

  Future<List<pigeon.WordbookProgress>> getWordProgress(int id) =>
      _api.getWordProgress(id);

  Future<pigeon.VocabWord?> findSameWord(
    String word,
    String sourceLanguage,
    String targetLanguage,
  ) => _api.findSameWord(word, sourceLanguage, targetLanguage);

  Future<void> setMemorized(int wordbookId, int id, bool memorized) =>
      _api.setMemorized(wordbookId, id, memorized);

  Future<bool> addWordMeaning(int id, pigeon.VocabWordInput input) =>
      _api.addWordMeaning(id, input);

  Future<bool> updateWordMeaning(int meaningId, pigeon.VocabWordInput input) =>
      _api.updateWordMeaning(meaningId, input);

  Future<bool> deleteWordMeaning(int meaningId) =>
      _api.deleteWordMeaning(meaningId);

  Future<void> recordAnswers(List<pigeon.WordAnswer> answers) =>
      _api.recordAnswers(answers);

  Future<int?> saveWord(int wordbookId, pigeon.VocabWordInput input) =>
      _api.saveWord(wordbookId, input);

  Future<bool> updateWord(int id, pigeon.VocabWordInput input) =>
      _api.updateWord(id, input);

  Future<void> updateWordbookStyle(
    int id,
    int? color,
    String? icon,
    String? language,
  ) => _api.updateWordbookStyle(id, color, icon, language);

  Future<List<pigeon.WrongWord>> getRecentWrongWords(int limit) =>
      _api.getRecentWrongWords(limit);
}
