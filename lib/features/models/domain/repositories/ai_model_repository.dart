import '../entities/ai_model_status.dart';

/// 온디바이스 번역 AI 모델 파일 (NA-27). 원본은 네이티브가 가진 파일이다.
abstract interface class AiModelRepository {
  Future<AiModelStatus> status();

  /// 받기 확인창에 보여 줄 크기 · Wi-Fi · 남은 공간. 서버 manifest를 읽으므로 네트워크를 쓰고, 실패하면 예외를 던진다.
  Future<AiModelDownloadInfo> downloadInfo();

  /// 받기를 시작하거나 이어받는다. 진행은 [status]를 다시 불러 읽는다.
  Future<void> start({required bool wifiOnly});

  /// 받기를 멈춘다. 받은 부분은 남는다.
  Future<void> cancel();

  /// 받은 모델 · 받다 만 파일을 지운다.
  Future<void> delete();
}
