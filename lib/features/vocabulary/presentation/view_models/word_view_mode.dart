import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/vocabulary.dart';

/// 단어 목록 보기 방식 (시안 "보기 방식"): 단어와 뜻 모두 · 단어만 · 뜻만.
/// 가려진 쪽은 눌러서 확인한다. 모든 단어 목록에 같이 적용하고 기기에 저장한다.
enum WordViewMode { both, wordOnly, meaningOnly }

/// 열거형 값 하나를 기기에 저장해 두는 provider.
class EnumPref<T extends Enum> extends Notifier<T> {
  EnumPref(this.key, this.values, this.fallback);

  final String key;
  final List<T> values;
  final T fallback;

  @override
  T build() {
    _load();
    return fallback;
  }

  Future<void> _load() async {
    try {
      final saved = (await SharedPreferences.getInstance()).getString(key);
      final value = values.where((v) => v.name == saved).firstOrNull;
      if (value != null && value != state) state = value;
    } catch (_) {
      // 저장소를 못 읽으면 기본값을 쓴다.
    }
  }

  Future<void> set(T value) async {
    state = value;
    try {
      await (await SharedPreferences.getInstance()).setString(key, value.name);
    } catch (_) {
      // 저장하지 못해도 이번 실행에서는 바뀐 채로 쓴다.
    }
  }
}

final wordViewModeProvider =
    NotifierProvider<EnumPref<WordViewMode>, WordViewMode>(
      () => EnumPref('word_view_mode', WordViewMode.values, WordViewMode.both),
    );

/// 단어장 안 단어 정렬 (시안 "단어 정렬": 모든 단어 목록에 똑같이 적용).
final wordSortProvider = NotifierProvider<EnumPref<WordSort>, WordSort>(
  () => EnumPref('word_sort', WordSort.values, WordSort.newest),
);
