import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/bridge/bridge_providers.dart';
import 'data/datasources/ai_model_native_data_source.dart';
import 'data/datasources/model_native_data_source.dart';
import 'data/repositories/ai_model_repository_impl.dart';
import 'data/repositories/model_repository_impl.dart';
import 'domain/repositories/ai_model_repository.dart';
import 'domain/repositories/model_repository.dart';
import 'domain/usecases/ai_model_usecases.dart';
import 'domain/usecases/model_usecases.dart';

part 'di.g.dart';

// 언어 모델 기능의 의존성 연결 (D-018). 테스트는 modelRepositoryProvider를 바꿔 끼운다.

@Riverpod(keepAlive: true)
ModelRepository modelRepository(Ref ref) =>
    ModelRepositoryImpl(ModelNativeDataSource(ref.watch(modelHostApiProvider)));

@riverpod
GetDownloadedModels getDownloadedModels(Ref ref) =>
    GetDownloadedModels(ref.watch(modelRepositoryProvider));

@riverpod
DownloadModel downloadModel(Ref ref) =>
    DownloadModel(ref.watch(modelRepositoryProvider));

@riverpod
PrefetchModels prefetchModels(Ref ref) =>
    PrefetchModels(ref.watch(modelRepositoryProvider));

@riverpod
DeleteModel deleteModel(Ref ref) =>
    DeleteModel(ref.watch(modelRepositoryProvider));

// 온디바이스 번역 AI 모델 (NA-27). 테스트는 aiModelRepositoryProvider를 바꿔 끼운다.

@Riverpod(keepAlive: true)
AiModelRepository aiModelRepository(Ref ref) => AiModelRepositoryImpl(
  AiModelNativeDataSource(ref.watch(aiModelHostApiProvider)),
);

@riverpod
GetAiModelStatus getAiModelStatus(Ref ref) =>
    GetAiModelStatus(ref.watch(aiModelRepositoryProvider));

@riverpod
GetAiModelDownloadInfo getAiModelDownloadInfo(Ref ref) =>
    GetAiModelDownloadInfo(ref.watch(aiModelRepositoryProvider));

@riverpod
StartAiModelDownload startAiModelDownload(Ref ref) =>
    StartAiModelDownload(ref.watch(aiModelRepositoryProvider));

@riverpod
CancelAiModelDownload cancelAiModelDownload(Ref ref) =>
    CancelAiModelDownload(ref.watch(aiModelRepositoryProvider));

@riverpod
DeleteAiModel deleteAiModel(Ref ref) =>
    DeleteAiModel(ref.watch(aiModelRepositoryProvider));
