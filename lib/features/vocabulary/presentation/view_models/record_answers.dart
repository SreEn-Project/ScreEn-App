import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../di.dart';
import '../../domain/entities/vocabulary.dart';
import 'all_words_view_model.dart';
import 'word_detail_view_model.dart';
import 'wordbook_detail_view_model.dart';
import 'wordbooks_view_model.dart';

/// 푼 결과를 정답률에 쌓고, 정답률을 보여 주는 목록들이 오래된 값을 쥐고 있지 않게 다시 읽게 한다 (AD-22).
/// 테스트 · 게임 화면은 단어장 상세 위에 쌓여 있어서, 돌아와도 상세가 다시 만들어지지 않기 때문이다.
Future<void> recordAnswersAndRefresh(Ref ref, List<WordAnswer> answers) async {
  if (answers.isEmpty) return;
  await ref.read(recordWordAnswersProvider)(answers);
  if (!ref.mounted) return;
  // 다시 만들어지는 동안에도 화면은 이전 값을 그대로 보여 준다.
  ref.invalidate(wordbookDetailViewModelProvider);
  ref.invalidate(allWordsViewModelProvider);
  ref.invalidate(wordDetailViewModelProvider);
  ref.invalidate(wordProgressProvider);
  ref.invalidate(wordbooksViewModelProvider);
}
