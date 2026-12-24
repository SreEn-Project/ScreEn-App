import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../study_log/di.dart';
import '../../di.dart';
import '../../domain/usecases/vocabulary_usecases.dart';

part 'study_result_view_model.g.dart';

/// 학습 결과 화면의 상태: 외운 것으로 표시된 단어와 연속 학습 일수.
class StudyResultState {
  const StudyResultState({this.memorized = const {}, this.streak = 0});

  final Set<int> memorized;
  final int streak;

  StudyResultState copyWith({Set<int>? memorized}) =>
      StudyResultState(memorized: memorized ?? this.memorized, streak: streak);
}

/// 결과 화면의 "외움" 표시 (AD-15): 맞힌 단어를 하나씩 또는 한꺼번에 외움으로 바꾼다.
@riverpod
class StudyResultViewModel extends _$StudyResultViewModel {
  @override
  Future<StudyResultState> build() async {
    final words = await ref.read(getAllWordsProvider)(
      // 기본 제공 단어장으로 학습한 결과도 보여 준다.
      const GetAllWordsParams(includeBuiltIn: true),
    );
    final streak = await ref.read(getStudyStreakProvider)();
    return StudyResultState(
      memorized: {
        for (final w in words)
          if (w.memorized) w.id,
      },
      streak: streak.current,
    );
  }

  Future<void> setMemorized(int wordId, int wordbookId, bool memorized) async {
    final current = state.value;
    if (current == null) return;
    final next = {...current.memorized};
    memorized ? next.add(wordId) : next.remove(wordId);
    state = AsyncData(current.copyWith(memorized: next));
    await ref.read(setWordMemorizedProvider)(
      SetMemorizedParams(wordId, wordbookId: wordbookId, memorized: memorized),
    );
  }

  /// "전체 외움 표시". [words]는 (단어 id, 단어장 id).
  Future<void> memorizeAll(Iterable<(int, int)> words) async {
    for (final (wordId, wordbookId) in words) {
      if (state.value?.memorized.contains(wordId) ?? true) continue;
      await setMemorized(wordId, wordbookId, true);
    }
  }
}
