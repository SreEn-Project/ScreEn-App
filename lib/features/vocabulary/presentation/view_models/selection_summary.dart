import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../di.dart';
import '../../domain/entities/vocabulary.dart';

/// 고른 단어장(들)을 하나로 요약한다. 오답 단어장은 진짜 단어장이 아니라서 단어 수만 따로 세고,
/// 이름은 화면이 문구(`learnWrongBook`)로 채운다 ([WordbookSelection.isWrongBook]).
Future<Wordbook?> summarizeSelection(
  Ref ref,
  WordbookSelection selection,
  List<Wordbook> books,
) async {
  if (!selection.isWrongBook) return selection.summarize(books);
  final wrong = await ref.read(getRecentWrongWordsProvider)(1 << 20);
  return Wordbook(
    id: WordbookSelection.wrongBookId,
    name: '',
    wordCount: wrong.length,
    memorizedCount: 0,
    createdAt: DateTime.now(),
  );
}
