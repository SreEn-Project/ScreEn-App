import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 화면에서만 기억하는 스위치 · 선택 값. 네이티브 기능이 아직 없는 항목(오늘의 단어 알림,
/// 캐시 최대 용량 · 자동 정리)의 상태를 기기에 남긴다 (docs/design-audit.md "UI만 있는 항목").
class IntPref extends Notifier<int> {
  IntPref(this.key, this.fallback);

  final String key;
  final int fallback;

  @override
  int build() {
    _load();
    return fallback;
  }

  Future<void> _load() async {
    try {
      final saved = (await SharedPreferences.getInstance()).getInt(key);
      if (saved != null && saved != state) state = saved;
    } catch (_) {
      // 저장소를 못 읽으면 기본값을 쓴다.
    }
  }

  Future<void> set(int value) async {
    state = value;
    try {
      await (await SharedPreferences.getInstance()).setInt(key, value);
    } catch (_) {
      // 저장하지 못해도 이번 실행에서는 바뀐 채로 쓴다.
    }
  }
}

NotifierProvider<IntPref, int> _intPref(String key, int fallback) =>
    NotifierProvider<IntPref, int>(() => IntPref(key, fallback));

/// 오늘의 단어 알림 (0 = 꺼짐). 알림을 보내는 기능은 아직 없다.
final wordAlarmPrefProvider = _intPref('word_alarm', 0);

/// 번역 캐시 최대 용량 (MB). 아직 한도를 지키는 기능은 없다.
final cacheLimitPrefProvider = _intPref('cache_limit_mb', 256);

/// 한도를 넘으면 오래된 것부터 지우기 (1 = 켜짐). 아직 동작하지 않는다.
final cacheAutoTrimPrefProvider = _intPref('cache_auto_trim', 1);

/// 온보딩 뒤 "AI 번역 모델 받기" 안내 시트를 이미 보여 줬는가 (1 = 보여 줌). 한 번만 띄운다 (NA-27).
final aiPromptShownPrefProvider = _intPref('ai_prompt_shown', 0);
