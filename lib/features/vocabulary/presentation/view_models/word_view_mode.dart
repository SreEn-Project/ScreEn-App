import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 단어 목록 보기 방식 (시안 "보기 방식"): 단어와 뜻 모두 · 단어만 · 뜻만.
/// 가려진 쪽은 눌러서 확인한다. 모든 단어 목록에 같이 적용한다.
enum WordViewMode { both, wordOnly, meaningOnly }

class WordViewModeNotifier extends Notifier<WordViewMode> {
  @override
  WordViewMode build() => WordViewMode.both;

  void set(WordViewMode mode) => state = mode;
}

final wordViewModeProvider =
    NotifierProvider<WordViewModeNotifier, WordViewMode>(
      WordViewModeNotifier.new,
    );
