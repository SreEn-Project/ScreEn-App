import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../gemma/presentation/view_models/gemma_view_model.dart';
import '../../di.dart';
import '../../domain/entities/translator_settings.dart';
import 'ai_options_view_model.dart';
import 'api_key_view_model.dart';
import 'engine_view_model.dart';

part 'engine_order_view_model.g.dart';

/// 지금 쓸 수 있는 AI 엔진: Gemma는 모델을 받아 둬야, Gemini · Groq는 연령 확인(FL-09)과 키가 있어야 한다.
@riverpod
Set<EngineType> readyAiEngines(Ref ref) {
  final ageConfirmed =
      ref.watch(aiOptionsViewModelProvider).value?.ageConfirmed ?? false;
  return {
    if (ref.watch(gemmaViewModelProvider).value?.isReady ?? false)
      EngineType.gemma,
    for (final e in defaultAiOrder)
      if (e.needsApiKey &&
          ageConfirmed &&
          ref.watch(apiKeyViewModelProvider(e)).value != null)
        e,
  };
}

/// AI 엔진 우선순위 (시안 "사용할 엔진"). 순서를 바꾸면 쓸 수 있는 맨 위 엔진을 1순위로 고른다.
/// 쓸 수 있는 AI 엔진이 없으면 ML Kit만 쓴다.
@riverpod
class EngineOrderViewModel extends _$EngineOrderViewModel {
  @override
  Stream<List<EngineType>> build() async* {
    yield (await ref.watch(getSettingsProvider)()).aiOrder;
    yield* ref.watch(watchSettingsProvider)().map((s) => s.aiOrder);
  }

  /// [from] 자리의 엔진을 [to] 자리로 옮긴다.
  Future<void> move(int from, int to) async {
    final next = [...state.value ?? defaultAiOrder];
    final engine = next.removeAt(from);
    next.insert(to.clamp(0, next.length), engine);
    state = AsyncData(next);
    await ref.read(changeAiOrderProvider)(next);
    final ready = ref.read(readyAiEnginesProvider);
    final first = next.where(ready.contains).firstOrNull ?? EngineType.mlKit;
    await ref.read(engineViewModelProvider.notifier).select(first);
  }
}
