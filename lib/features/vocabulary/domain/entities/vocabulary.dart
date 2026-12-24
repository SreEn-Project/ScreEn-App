/// 단어장 (AD-03, AD-04).
class Wordbook {
  const Wordbook({
    required this.id,
    required this.name,
    required this.wordCount,
    required this.memorizedCount,
    required this.createdAt,
    this.correctCount = 0,
    this.attemptCount = 0,
    this.color,
    this.icon,
    this.language,
    this.lastStudiedAt,
    this.builtInId,
  });

  final int id;
  final String name;
  final int wordCount;
  final int memorizedCount;
  final DateTime createdAt;

  /// 파스텔 색 번호 0~5 (AD-23). null이면 목록 순서대로 돌려 쓴다.
  final int? color;

  /// 아이콘 이름 · 언어 코드 (AD-23).
  final String? icon;
  final String? language;

  /// 마지막으로 외우거나 틀린 시각. 학습한 적 없으면 null.
  final DateTime? lastStudiedAt;

  /// 기본 제공 단어장이면 그 id, 직접 만든 것이면 null (AD-24).
  final String? builtInId;

  bool get isBuiltIn => builtInId != null;

  /// 단어장 안 모든 단어의 맞힌 횟수 · 푼 횟수 합 (AD-18).
  final int correctCount;
  final int attemptCount;

  /// 정답률 0~1. 아직 푼 적이 없으면 null.
  double? get accuracy =>
      attemptCount == 0 ? null : correctCount / attemptCount;
}

/// 한 번에 학습할 단어장 모음 (AD-07). 값으로 비교하므로 Riverpod family 인자로 쓴다.
class WordbookSelection {
  WordbookSelection(Iterable<int> ids, {this.limit})
    : ids = List.unmodifiable({...ids}.toList()..sort());

  /// 오답 단어장 (시안 "학습 단어장 선택"): 진짜 단어장이 아니라 "틀린 적 있고 아직 못 외운 단어" 모음이다.
  /// 단어장 id는 1부터라 겹치지 않는다.
  static const wrongBookId = -1;

  /// 일부만 학습할 때 뽑을 단어 수 (시안 "학습 범위"). null이면 전부.
  final int? limit;

  bool get isWrongBook => ids.contains(wrongBookId);

  /// 정렬된 단어장 id (중복 없음).
  final List<int> ids;

  bool get isEmpty => ids.isEmpty;

  bool contains(int id) => ids.contains(id);

  /// 고른 단어장들을 합친 하나의 단어장처럼 요약한다 (이름은 쉼표로 이음). 하나도 없으면 null.
  Wordbook? summarize(List<Wordbook> books) {
    final picked = [
      for (final book in books)
        if (contains(book.id)) book,
    ];
    if (picked.isEmpty) return null;
    if (picked.length == 1) return picked.first;
    return Wordbook(
      id: picked.first.id,
      name: picked.map((b) => b.name).join(', '),
      wordCount: picked.fold(0, (sum, b) => sum + b.wordCount),
      memorizedCount: picked.fold(0, (sum, b) => sum + b.memorizedCount),
      createdAt: picked.first.createdAt,
      correctCount: picked.fold(0, (sum, b) => sum + b.correctCount),
      attemptCount: picked.fold(0, (sum, b) => sum + b.attemptCount),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is WordbookSelection &&
      other.limit == limit &&
      other.ids.length == ids.length &&
      [for (var i = 0; i < ids.length; i++) other.ids[i] == ids[i]]
          .every((e) => e);

  @override
  int get hashCode => Object.hash(limit, Object.hashAll(ids));
}

/// 단어의 뜻 하나. 한 단어에 여러 개 둘 수 있다.
class WordMeaning {
  const WordMeaning({
    required this.id,
    required this.meaning,
    this.contextMeaning,
    this.sentence,
    this.sourceApp,
  });

  final int id;
  final String meaning;
  final String? contextMeaning;
  final String? sentence;
  final String? sourceApp;
}

/// 단어가 들어 있는 단어장 하나에서의 학습 진도.
class WordbookProgress {
  const WordbookProgress({
    required this.wordbookId,
    required this.memorized,
    this.correctCount = 0,
    this.attemptCount = 0,
  });

  final int wordbookId;
  final bool memorized;
  final int correctCount;
  final int attemptCount;

  /// 정답률 0~1. 아직 푼 적이 없으면 null.
  double? get accuracy =>
      attemptCount == 0 ? null : correctCount / attemptCount;
}

/// 저장한 단어 (AD-03, AD-05, AD-06).
///
/// 단어 하나가 여러 단어장에 들 수 있다. [meaning] · [contextMeaning] · [sentence] · [sourceApp]은 대표 뜻(첫 뜻)이고
/// [meanings]가 모든 뜻이다. [memorized] · [correctCount] · [attemptCount]는 [wordbookId] 단어장에서의 진도다.
class VocabularyWord {
  const VocabularyWord({
    required this.id,
    required this.wordbookId,
    required this.word,
    required this.meaning,
    this.pronunciation,
    this.partOfSpeech,
    this.contextMeaning,
    this.sentence,
    this.sourceApp,
    required this.sourceLanguage,
    required this.targetLanguage,
    required this.memorized,
    required this.savedAt,
    this.correctCount = 0,
    this.attemptCount = 0,
    this.meanings = const [],
    this.wordbookIds = const [],
  });

  final int id;
  final int wordbookId;
  final String word;
  final String meaning;
  final String? pronunciation;
  final String? partOfSpeech;

  /// 주변 문장 기준 문맥 뜻 (AI 엔진으로 저장했을 때만).
  final String? contextMeaning;

  /// 단어를 고른 원래 문장 (문맥 예문).
  final String? sentence;
  final String? sourceApp;

  /// BCP-47 언어 코드.
  final String sourceLanguage;
  final String targetLanguage;
  final bool memorized;
  final DateTime savedAt;

  /// 테스트 · 게임에서 맞힌 횟수와 푼 횟수 (AD-18).
  final int correctCount;
  final int attemptCount;

  /// 모든 뜻 (대표 뜻이 맨 앞). 비어 있으면 대표 뜻 하나만 있는 것이다.
  final List<WordMeaning> meanings;

  /// 이 단어가 들어 있는 단어장들 (전체 단어 목록에서만 채운다).
  final List<int> wordbookIds;

  /// 정답률 0~1. 아직 푼 적이 없으면 null.
  double? get accuracy =>
      attemptCount == 0 ? null : correctCount / attemptCount;

  /// 수정 시트에 채울 내용.
  WordDraft toDraft() => WordDraft(
    word: word,
    meaning: meaning,
    pronunciation: pronunciation,
    partOfSpeech: partOfSpeech,
    contextMeaning: contextMeaning,
    sentence: sentence,
    sourceLanguage: sourceLanguage,
    targetLanguage: targetLanguage,
  );
}

/// 단어 목록 정렬 (AD-05).
enum WordSort {
  newest,
  oldest,
  alphabetical,

  /// 정답률 높은 순 · 낮은 순 (AD-18). 아직 안 푼 단어는 맨 뒤.
  accuracyHigh,
  accuracyLow,
}

/// 단어 목록 필터 (AD-18): 정답률 구간.
enum WordFilter {
  all,
  notStudied,

  /// 50% 미만
  low,

  /// 50% 이상 80% 미만
  mid,

  /// 80% 이상
  high;

  bool matches(VocabularyWord word) {
    final a = word.accuracy;
    return switch (this) {
      WordFilter.all => true,
      WordFilter.notStudied => a == null,
      WordFilter.low => a != null && a < 0.5,
      WordFilter.mid => a != null && a >= 0.5 && a < 0.8,
      WordFilter.high => a != null && a >= 0.8,
    };
  }
}

/// 단어 하나를 푼 결과 (AD-18). 테스트 · 게임이 끝날 때 쌓는다.
class WordAnswer {
  const WordAnswer(
    this.wordId, {
    required this.wordbookId,
    required this.correct,
  });

  final int wordId;

  /// 푼 단어를 가져온 단어장 (진도는 단어장별로 쌓인다).
  final int wordbookId;
  final bool correct;
}

/// 저장할 단어 한 건 (AD-03): 직접 추가 · 번역 기록에서 추가에서 편집 시트가 만든다.
class WordDraft {
  const WordDraft({
    required this.word,
    required this.meaning,
    this.pronunciation,
    this.partOfSpeech,
    this.contextMeaning,
    this.sentence,
    required this.sourceLanguage,
    required this.targetLanguage,
  });

  final String word;
  final String meaning;
  final String? pronunciation;
  final String? partOfSpeech;
  final String? contextMeaning;
  final String? sentence;

  /// BCP-47 언어 코드. 모르면 "und".
  final String sourceLanguage;
  final String targetLanguage;
}

/// 최근 틀린 단어 (AD-23, 홈 "모르는 단어"). [wrongCount]는 최근 10번 중 틀린 횟수.
class WrongWord {
  const WrongWord({
    required this.id,
    required this.word,
    this.pronunciation,
    this.meaning,
    required this.wrongCount,
    required this.lastWrongAt,
  });

  final int id;
  final String word;
  final String? pronunciation;
  final String? meaning;
  final int wrongCount;
  final DateTime lastWrongAt;
}
