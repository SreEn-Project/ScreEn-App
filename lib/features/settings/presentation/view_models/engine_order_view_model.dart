import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../gemma/presentation/view_models/gemma_view_model.dart';
import '../../di.dart';
import '../../domain/entities/translator_settings.dart';
import 'ai_options_view_model.dart';
import 'api_key_view_model.dart';

part 'engine_order_view_model.g.dart';

/// 번역 엔진 우선순위와 꺼 둔 AI.
typedef EnginePlan = ({List<EngineType> order, Set<EngineType> disabled});

const EnginePlan defaultEnginePlan = (order: defaultEngineOrder, disabled: {});

/// 지금 쓸 수 있는 AI 엔진: Gemma는 모델을 받아 둬야, Gemini · Groq는 연령 확인(FL-09)과 키가 있어야 한다.
@riverpod
Set<EngineType> readyAiEngines(Ref ref) {
  final ageConfirmed =
      ref.watch(aiOptionsViewModelProvider).value?.ageConfirmed ?? false;
  return {
    if (ref.watch(gemmaViewModelProvider).value?.isReady ?? false)
      EngineType.gemma,
    for (final e in defaultEngineOrder)
      if (e.needsApiKey &&
          ageConfirmed &&
          ref.watch(apiKeyViewModelProvider(e)).value != null)
        e,
  };
}

/// 실제로 1순위로 번역하는 엔진: 우선순위에서 처음 만나는 ML Kit 또는 켜져 있고 준비된 AI.
@riverpod
EngineType activeEngine(Ref ref) {
  final plan =
      ref.watch(engineOrderViewModelProvider).value ?? defaultEnginePlan;
  final ready = ref.watch(readyAiEnginesProvider);
  return plan.order.firstWhere(
    (e) =>
        e == EngineType.mlKit ||
        (ready.contains(e) && !plan.disabled.contains(e)),
    orElse: () => EngineType.mlKit,
  );
}

/// 번역 엔진 우선순위 (시안 "사용할 엔진"). ML Kit도 순서를 바꿀 수 있고, AI는 켜고 끌 수 있다.
@riverpod
class EngineOrderViewModel extends _$EngineOrderViewModel {
  @override
  Stream<EnginePlan> build() async* {
    EnginePlan plan(TranslatorSettings s) =>
        (order: s.engineOrder, disabled: s.disabledEngines);
    yield plan(await ref.watch(getSettingsProvider)());
    yield* ref.watch(watchSettingsProvider)().map(plan);
  }

  EnginePlan get _plan => state.value ?? defaultEnginePlan;

  /// [from] 자리의 엔진을 [to] 자리로 옮긴다.
  Future<void> move(int from, int to) async {
    final next = [..._plan.order];
    final engine = next.removeAt(from);
    next.insert(to.clamp(0, next.length), engine);
    state = AsyncData((order: next, disabled: _plan.disabled));
    await ref.read(changeEngineOrderProvider)(next);
  }

  /// 준비된 [engine]을 1순위로 올리고, 꺼져 있었으면 켠다.
  Future<void> useFirst(EngineType engine) async {
    state = AsyncData((
      order: [engine, ..._plan.order.where((e) => e != engine)],
      disabled: {..._plan.disabled}..remove(engine),
    ));
    await ref.read(changeEngineProvider)(engine);
  }

  /// AI 엔진을 켜거나 끈다. ML Kit은 끌 수 없다.
  Future<void> setEnabled(EngineType engine, bool enabled) async {
    if (engine == EngineType.mlKit) return;
    final disabled = {..._plan.disabled};
    enabled ? disabled.remove(engine) : disabled.add(engine);
    state = AsyncData((order: _plan.order, disabled: disabled));
    await ref.read(changeEngineEnabledProvider)((
      engine: engine,
      enabled: enabled,
    ));
  }
}
