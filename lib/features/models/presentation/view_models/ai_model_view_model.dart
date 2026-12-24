import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../settings/di.dart';
import '../../di.dart';
import '../../domain/entities/ai_model_status.dart';

part 'ai_model_view_model.g.dart';

/// 온디바이스 번역 AI 모델 상태 (NA-27). 받는 중에는 1초마다 네이티브에서 다시 읽는다.
@Riverpod(keepAlive: true)
class AiModelViewModel extends _$AiModelViewModel {
  Timer? _poll;

  @override
  Future<AiModelStatus> build() async {
    ref.onDispose(() => _poll?.cancel());
    final status = await ref.watch(getAiModelStatusProvider)();
    _schedule(status);
    return status;
  }

  void _schedule(AiModelStatus status) {
    _poll?.cancel();
    if (!status.isDownloading) return;
    _poll = Timer(const Duration(seconds: 1), refresh);
  }

  Future<void> refresh() async {
    final status = await ref.read(getAiModelStatusProvider)();
    state = AsyncData(status);
    _schedule(status);
  }

  /// 받기 확인창에 보여 줄 정보를 서버에서 읽는다. 실패하면 예외를 던진다.
  Future<AiModelDownloadInfo> loadDownloadInfo() =>
      ref.read(getAiModelDownloadInfoProvider)();

  /// 모델 받기 시작 · 이어받기. 번역 중에는 받지 않고, 여기서 사용자가 누를 때만 받는다.
  Future<void> download() async {
    final settings = await ref.read(getSettingsProvider)();
    await ref.read(startAiModelDownloadProvider)(
      settings.wifiOnlyModelDownload,
    );
    await refresh();
  }

  Future<void> cancel() async {
    await ref.read(cancelAiModelDownloadProvider)();
    await refresh();
  }

  Future<void> delete() async {
    await ref.read(deleteAiModelProvider)();
    await refresh();
  }
}
