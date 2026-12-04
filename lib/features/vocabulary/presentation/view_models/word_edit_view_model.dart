import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../di.dart';
import '../../domain/entities/vocabulary.dart';
import '../../domain/usecases/vocabulary_usecases.dart';

part 'word_edit_view_model.g.dart';

/// 단어 수정 화면의 뜻 칸 하나와 거기 딸린 예문. [source]가 null이면 새로 더한 뜻이고,
/// [sentence]가 null이면 예문이 없는 뜻이다.
class MeaningInput {
  const MeaningInput(this.text, {this.source, this.sentence});

  final WordMeaning? source;
  final String text;
  final String? sentence;
}

/// 단어 수정 화면(시안 "단어 수정")에서 저장할 내용.
class WordEdit {
  const WordEdit({
    required this.word,
    required this.meanings,
    this.pronunciation,
    this.partOfSpeech,
    this.addBooks = const {},
    this.removeBooks = const {},
  });

  final String word;
  final String? pronunciation;
  final String? partOfSpeech;
  final List<MeaningInput> meanings;
  final Set<int> addBooks;
  final Set<int> removeBooks;
}

/// 단어의 모든 뜻. 목록이 비어 있으면 대표 뜻 하나(id가 음수)로 본다.
List<WordMeaning> meaningsOf(VocabularyWord w) => w.meanings.isEmpty
    ? [
        WordMeaning(
          id: -1,
          meaning: w.meaning,
          contextMeaning: w.contextMeaning,
          sentence: w.sentence,
          sourceApp: w.sourceApp,
        ),
      ]
    : w.meanings;

/// 단어 편집 시트(AD-03)의 저장 동작. 직접 추가 · 기록에서 추가가 같이 쓴다.
/// 시트가 닫히는 동안에도 여러 번 await 하며 쓰므로 살려 둔다 (상태가 없는 동작 모음이라 비용이 없다).
@Riverpod(keepAlive: true)
class WordEditViewModel extends _$WordEditViewModel {
  @override
  void build() {}

  /// [wordbookId] 단어장에 저장하고 단어 id를 돌려준다. 단어 · 뜻이 비어 저장하지 못하면 null.
  Future<int?> save(int wordbookId, WordDraft draft) =>
      ref.read(saveWordProvider)(SaveWordParams(wordbookId, draft));

  /// 같은 단어(글자 · 언어쌍)가 이미 저장돼 있으면 그 단어. 저장 전에 뜻을 더할지 물을 때 쓴다.
  Future<VocabularyWord?> findSame(WordDraft draft) =>
      ref.read(findSameWordProvider)(FindSameWordParams(draft));

  /// 단어가 들어 있는 단어장 id.
  Future<List<int>> wordbookIds(int id) =>
      ref.read(getWordWordbookIdsProvider)(id);

  /// 단어 [wordId]에 뜻을 더한다. 비었거나 같은 뜻이 이미 있으면 false.
  Future<bool> addMeaning(int wordId, WordDraft draft) =>
      ref.read(addWordMeaningProvider)(MeaningParams(wordId, draft));

  /// 뜻 [meaningId]를 고친다. 비었거나 같은 단어의 다른 뜻과 겹치면 false.
  Future<bool> updateMeaning(int meaningId, WordDraft draft) =>
      ref.read(updateWordMeaningProvider)(MeaningParams(meaningId, draft));

  /// 단어 수정 화면의 저장: 단어 · 발음 · 품사 · 뜻과 예문 · 단어장을 한 번에 고친다.
  /// 예문은 뜻마다 따로 저장한다. 겹치는 단어 · 뜻이 있어 다 고치지 못하면 false.
  Future<bool> applyEdit(VocabularyWord original, WordEdit edit) async {
    final id = original.id;
    final before = meaningsOf(original);
    var entries = [
      for (final m in edit.meanings)
        if (m.text.trim().isNotEmpty) m,
    ];
    final texts = {for (final m in entries) m.text.trim().toLowerCase()};
    if (edit.word.trim().isEmpty ||
        entries.isEmpty ||
        texts.length != entries.length) {
      return false;
    }
    // 뜻을 지웠다가 같은 글로 다시 넣으면 원래 뜻을 이어 쓴다 (새로 더했다가 함께 지워지지 않게).
    final claimed = {for (final m in entries) ?m.source?.id};
    entries = [
      for (final m in entries)
        if (m.source != null)
          m
        else
          MeaningInput(
            m.text,
            sentence: m.sentence,
            source: before
                .where(
                  (o) =>
                      !claimed.contains(o.id) &&
                      o.meaning.trim().toLowerCase() ==
                          m.text.trim().toLowerCase(),
                )
                .firstOrNull,
          ),
    ];
    WordDraft draft(WordMeaning? source, String meaning, String? sentence) =>
        WordDraft(
          word: edit.word.trim(),
          meaning: meaning.trim(),
          pronunciation: edit.pronunciation,
          partOfSpeech: edit.partOfSpeech,
          contextMeaning: source?.contextMeaning,
          sentence: sentence,
          sourceLanguage: original.sourceLanguage,
          targetLanguage: original.targetLanguage,
        );
    // 단어가 겹치면 아무것도 바꾸기 전에 멈춘다.
    final primary = before.first;
    if (!await update(id, draft(primary, primary.meaning, primary.sentence))) {
      return false;
    }
    var ok = true;
    for (final m in entries.where((m) => m.source == null)) {
      ok = await addMeaning(id, draft(null, m.text, m.sentence)) && ok;
    }
    final kept = {for (final m in entries) ?m.source?.id};
    // 뜻 목록이 비어 대표 뜻 하나로 본 경우에는 지울 줄이 없다.
    if (original.meanings.isNotEmpty) {
      for (final m in before) {
        if (!kept.contains(m.id)) {
          await ref.read(deleteWordMeaningProvider)(m.id);
        }
      }
    }
    // 남은 뜻 중 가장 먼저 저장한 것이 대표 뜻이다. 원래 뜻이 하나도 안 남으면 새로 넣은 첫 뜻.
    final lead =
        [for (final o in before) ...entries.where((m) => m.source?.id == o.id)]
            .firstOrNull ??
        entries.first;
    ok = await update(id, draft(lead.source, lead.text, lead.sentence)) && ok;
    for (final m in entries) {
      final source = m.source;
      if (identical(m, lead) || source == null || source.id == -1) continue;
      if (source.meaning == m.text.trim() && source.sentence == m.sentence) {
        continue;
      }
      final changed = draft(source, m.text, m.sentence);
      ok = await updateMeaning(source.id, changed) && ok;
    }
    for (final book in edit.addBooks) {
      final link = WordbookLinkParams(id, book);
      ok = await ref.read(addWordToWordbookProvider)(link) && ok;
    }
    for (final book in edit.removeBooks) {
      await ref.read(removeWordFromWordbookProvider)(
        WordbookLinkParams(id, book),
      );
    }
    return ok;
  }

  /// 저장된 단어 [id]의 내용을 고친다. 비었거나 같은 단어장의 다른 단어와 겹쳐 못 고치면 false.
  Future<bool> update(int id, WordDraft draft) =>
      ref.read(updateWordProvider)(UpdateWordParams(id, draft));
}
