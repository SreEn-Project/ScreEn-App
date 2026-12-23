/// 온디바이스 번역 AI 모델 상태 (NA-27).
enum AiModelPhase { notInstalled, downloading, installed, failed }

enum AiModelFailure { none, network, notEnoughSpace, wifiRequired, unknown }

class AiModelStatus {
  const AiModelStatus({
    this.phase = AiModelPhase.notInstalled,
    this.downloadedBytes = 0,
    this.totalBytes = 0,
    this.failure = AiModelFailure.none,
    this.supported = true,
    this.configured = true,
  });

  final AiModelPhase phase;
  final int downloadedBytes;

  /// 전체 바이트. 모르면 0.
  final int totalBytes;
  final AiModelFailure failure;

  /// 이 기기에서 AI를 켤 수 있는가 (RAM 기준).
  final bool supported;

  /// 모델 받을 주소가 정해져 있는가.
  final bool configured;

  /// 받은 비율 0~1. 전체 크기를 모르면 null.
  double? get progress =>
      totalBytes > 0 ? (downloadedBytes / totalBytes).clamp(0.0, 1.0) : null;

  bool get isInstalled => phase == AiModelPhase.installed;
  bool get isDownloading => phase == AiModelPhase.downloading;

  /// 사용자에게 알리는 대략적인 모델 크기 (바이트). 안내 문구용.
  static const approximateBytes = 1133088512;
}
