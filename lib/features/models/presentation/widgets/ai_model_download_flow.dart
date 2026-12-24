import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../settings/di.dart';
import '../../domain/entities/ai_model_status.dart';
import '../view_models/ai_model_view_model.dart';

/// 용량 표시: 1GB부터 소수 한 자리 GB, 그 아래는 정수 MB.
String aiModelSizeLabel(int bytes) {
  final mb = bytes / (1024 * 1024);
  return mb >= 1024 ? '${(mb / 1024).toStringAsFixed(1)}GB' : '${mb.round()}MB';
}

/// AI 모델 받기 흐름 (NA-27): 서버에서 크기 · 버전을 읽고 → 용량 · Wi-Fi · 남은 공간을 보여 주는 확인 창 → 확인했을 때만 받는다.
/// 설정 타일과 온보딩 뒤 안내 시트가 같이 쓴다. 번역 중에는 절대 부르지 않는다.
Future<void> confirmAndDownloadAiModel(
  BuildContext context,
  WidgetRef ref,
) async {
  final l10n = AppLocalizations.of(context);
  final model = ref.read(aiModelViewModelProvider.notifier);

  final AiModelDownloadInfo info;
  try {
    info = await model.loadDownloadInfo();
  } catch (_) {
    if (context.mounted) AppToast.show(context, l10n.settingsAiFailNetwork);
    return;
  }
  if (!context.mounted) return;
  if (!info.hasEnoughSpace) {
    AppToast.show(context, l10n.settingsAiFailSpace);
    return;
  }

  final wifiOnly = (await ref.read(
    getSettingsProvider,
  )()).wifiOnlyModelDownload;
  if (!context.mounted) return;
  final ok = await showAppConfirm(
    context,
    title: l10n.settingsAiDownloadConfirmTitle,
    message: l10n.settingsAiDownloadConfirmMessage(
      aiModelSizeLabel(info.freeBytes), // free
      wifiOnly
          ? l10n.settingsAiConfirmNoteWifiOnly
          : l10n.settingsAiConfirmNoteData, // note
      aiModelSizeLabel(info.sizeBytes), // size
      info.wifiConnected
          ? l10n.settingsAiWifiConnected
          : l10n.settingsAiWifiNotConnected, // wifi
    ),
    confirmLabel: l10n.settingsAiDownloadConfirmAction,
    cancelLabel: l10n.modelsCancel,
  );
  if (ok) await model.download();
}
