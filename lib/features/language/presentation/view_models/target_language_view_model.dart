import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../models/di.dart';
import '../../../models/domain/usecases/model_usecases.dart';
import '../../../models/presentation/view_models/language_models_view_model.dart';
import '../../../settings/di.dart';

part 'target_language_view_model.g.dart';

/// 대상 언어 (FL-04). 네이티브 설정(DataStore)이 원본이라 바꾸면 이벤트로 다시 돌아와 화면이 갱신된다.
/// 홈 · 언어 탭 · 선택 화면이 함께 쓴다.
@riverpod
class TargetLanguageViewModel extends _$TargetLanguageViewModel {
  @override
  Stream<String> build() async* {
    yield (await ref.watch(getSettingsProvider)()).targetLanguage;
    yield* ref.watch(watchSettingsProvider)().map((s) => s.targetLanguage);
  }

  Future<void> select(String code) async {
    await ref.read(changeTargetLanguageProvider)(code);
    await prefetchModels();
  }

  /// 지금 고른 언어 쌍의 모델을 미리 받는다 (NA-12). 기다리지 않고 뒤에서 받으며,
  /// "Wi-Fi에서만 받기" 설정을 따른다. 실패하면 첫 번역 때 다시 받는다.
  Future<void> prefetchModels() => _prefetchPair(ref);
}

Future<void> _prefetchPair(Ref ref) async {
  final settings = await ref.read(getSettingsProvider)();
  final prefetch = ref.read(prefetchModelsProvider);
  unawaited(
    prefetch(
      PrefetchModelsParams.forPair(
        source: settings.sourceLanguage,
        target: settings.targetLanguage,
        wifiOnly: settings.wifiOnlyModelDownload,
      ),
    ).whenComplete(() {
      // 뒤에서 받은 모델이 언어 모델 화면 · 홈 타일 개수에 바로 보이게 목록을 다시 읽는다.
      if (ref.mounted) ref.invalidate(languageModelsViewModelProvider);
    }),
  );
}

/// 번역할(원문) 언어. "auto"면 화면 글자에서 알아낸다. 플로팅 버튼 메뉴와 같은 값이다.
@riverpod
class SourceLanguageViewModel extends _$SourceLanguageViewModel {
  @override
  Stream<String> build() async* {
    yield (await ref.watch(getSettingsProvider)()).sourceLanguage;
    yield* ref.watch(watchSettingsProvider)().map((s) => s.sourceLanguage);
  }

  Future<void> select(String code) async {
    state = AsyncData(code);
    await ref.read(changeSourceLanguageProvider)(code);
    await _prefetchPair(ref);
  }
}

/// 언어 모델 화면의 Wi-Fi 전용 받기 스위치 (FL-05).
@riverpod
class WifiOnlyDownloadViewModel extends _$WifiOnlyDownloadViewModel {
  @override
  Stream<bool> build() async* {
    yield (await ref.watch(getSettingsProvider)()).wifiOnlyModelDownload;
    yield* ref
        .watch(watchSettingsProvider)()
        .map((s) => s.wifiOnlyModelDownload);
  }

  Future<void> setEnabled(bool enabled) =>
      ref.read(changeWifiOnlyModelDownloadProvider)(enabled);
}
