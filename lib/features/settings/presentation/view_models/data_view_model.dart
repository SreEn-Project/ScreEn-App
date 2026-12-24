import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../di.dart';

part 'data_view_model.g.dart';

/// 번역 기록 저장 스위치 (NA-23). 원본은 네이티브 설정이다.
@riverpod
class SaveHistoryViewModel extends _$SaveHistoryViewModel {
  @override
  Stream<bool> build() async* {
    yield (await ref.watch(getSettingsProvider)()).saveHistory;
    yield* ref.watch(watchSettingsProvider)().map((s) => s.saveHistory);
  }

  Future<void> setEnabled(bool enabled) async {
    state = AsyncData(enabled);
    await ref.read(changeSaveHistoryProvider)(enabled);
  }
}

/// 앱 캐시 용량 (바이트) · 비우기.
@riverpod
class CacheViewModel extends _$CacheViewModel {
  @override
  Future<int> build() => ref.watch(getCacheSizeProvider)();

  Future<void> clear() async {
    await ref.read(clearCacheProvider)();
    state = AsyncData(await ref.read(getCacheSizeProvider)());
  }
}

/// 용량 표시: 1MB 미만은 "0MB", 그 위는 정수 MB, 1024MB부터 GB.
String cacheSizeLabel(int bytes) {
  final mb = bytes / (1024 * 1024);
  return mb >= 1024 ? '${(mb / 1024).toStringAsFixed(1)}GB' : '${mb.round()}MB';
}

/// 온디바이스 번역 AI 켜기 스위치 (NA-27). 원본은 네이티브 설정이다.
@riverpod
class AiTranslationViewModel extends _$AiTranslationViewModel {
  @override
  Stream<bool> build() async* {
    yield (await ref.watch(getSettingsProvider)()).aiTranslation;
    yield* ref.watch(watchSettingsProvider)().map((s) => s.aiTranslation);
  }

  Future<void> setEnabled(bool enabled) async {
    state = AsyncData(enabled);
    await ref.read(changeAiTranslationProvider)(enabled);
  }
}
