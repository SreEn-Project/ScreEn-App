import '../../../../core/bridge/translator_api.g.dart' as pigeon;
import '../../domain/entities/ai_model_status.dart';

extension AiModelStatusMapper on pigeon.AiModelStatus {
  AiModelStatus toEntity() => AiModelStatus(
    phase: switch (phase) {
      pigeon.AiModelPhase.notInstalled => AiModelPhase.notInstalled,
      pigeon.AiModelPhase.downloading => AiModelPhase.downloading,
      pigeon.AiModelPhase.installed => AiModelPhase.installed,
      pigeon.AiModelPhase.failed => AiModelPhase.failed,
    },
    downloadedBytes: downloadedBytes,
    totalBytes: totalBytes,
    failure: switch (failure) {
      pigeon.AiModelFailure.none => AiModelFailure.none,
      pigeon.AiModelFailure.network => AiModelFailure.network,
      pigeon.AiModelFailure.notEnoughSpace => AiModelFailure.notEnoughSpace,
      pigeon.AiModelFailure.wifiRequired => AiModelFailure.wifiRequired,
      pigeon.AiModelFailure.unknown => AiModelFailure.unknown,
    },
    supported: supported,
    configured: configured,
    installedVersion: installedVersion,
  );
}
