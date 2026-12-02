import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../di.dart';
import '../../domain/entities/vocabulary.dart';

part 'wrong_words_view_model.g.dart';

/// 홈 "모르는 단어" (AD-23): 최근 틀린 단어 10개.
@riverpod
Future<List<WrongWord>> recentWrongWords(Ref ref) =>
    ref.read(getRecentWrongWordsProvider)(10);

/// 오답 단어장의 단어 수 (시안 "오답 단어장 · 자동"): 틀린 적 있고 아직 못 외운 단어.
@riverpod
Future<int> wrongWordCount(Ref ref) async =>
    (await ref.read(getRecentWrongWordsProvider)(1 << 20)).length;
