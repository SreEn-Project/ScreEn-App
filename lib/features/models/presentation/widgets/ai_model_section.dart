import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../settings/di.dart';
import '../../../settings/presentation/view_models/data_view_model.dart';
import '../../domain/entities/ai_model_status.dart';
import '../view_models/ai_model_view_model.dart';

/// 온디바이스 번역 AI (NA-27): 켜기 · 모델 받기 · 진행 · 실패 · 삭제.
/// 번역 중에는 모델을 받지 않는다 — 여기서 사용자가 누를 때만 받고, 받는 동안은 ML Kit으로 번역한다.
class AiModelSection extends ConsumerWidget {
  const AiModelSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final enabled = ref.watch(aiTranslationViewModelProvider).value ?? false;
    final status =
        ref.watch(aiModelViewModelProvider).value ?? const AiModelStatus();
    final settings = ref.read(aiTranslationViewModelProvider.notifier);

    final switchSubtitle = !status.supported
        ? l10n.settingsAiUnsupported
        : enabled && !status.isInstalled
        ? l10n.settingsAiNeedsModel
        : l10n.settingsAiDescription;

    return AppRowSection(
      title: l10n.settingsSectionAi,
      children: [
        AppSettingRow(
          title: l10n.settingsAiTitle,
          subtitle: switchSubtitle,
          enabled: status.supported,
          onTap: () => settings.setEnabled(!enabled),
          trailing: AppSwitch(
            value: enabled && status.supported,
            onChanged: status.supported ? settings.setEnabled : null,
          ),
        ),
        if (status.supported) _ModelRow(status: status),
      ],
    );
  }
}

class _ModelRow extends ConsumerWidget {
  const _ModelRow({required this.status});

  final AiModelStatus status;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final model = ref.read(aiModelViewModelProvider.notifier);
    final size = _sizeLabel(AiModelStatus.approximateBytes);

    switch (status.phase) {
      case AiModelPhase.downloading:
        final total = status.totalBytes > 0 ? status.totalBytes : null;
        return Column(
          children: [
            AppSettingRow(
              title: l10n.settingsAiModelDownloading,
              subtitle: total == null
                  ? l10n.settingsAiModelDownloadingUnknown(
                      _sizeLabel(status.downloadedBytes),
                    )
                  : l10n.settingsAiModelDownloadingDetail(
                      _sizeLabel(status.downloadedBytes),
                      _sizeLabel(total),
                    ),
              value: status.progress == null
                  ? null
                  : '${(status.progress! * 100).floor()}%',
              onTap: () async {
                final ok = await showAppConfirm(
                  context,
                  title: l10n.settingsAiCancelConfirmTitle,
                  message: l10n.settingsAiCancelConfirmMessage,
                  confirmLabel: l10n.settingsAiCancelConfirmAction,
                  cancelLabel: l10n.modelsCancel,
                );
                if (ok) await model.cancel();
              },
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: AppProgressBar(value: status.progress),
            ),
          ],
        );
      case AiModelPhase.installed:
        return AppSettingRow(
          title: l10n.settingsAiModelInstalled,
          subtitle: l10n.settingsAiModelInstalledDetail,
          value: _sizeLabel(status.downloadedBytes),
          onTap: () async {
            final ok = await showAppConfirm(
              context,
              title: l10n.settingsAiDeleteConfirmTitle,
              message: l10n.settingsAiDeleteConfirmMessage,
              confirmLabel: l10n.modelsDelete,
              cancelLabel: l10n.modelsCancel,
              destructive: true,
            );
            if (ok) await model.delete();
          },
        );
      case AiModelPhase.notInstalled:
      case AiModelPhase.failed:
        final failed = status.phase == AiModelPhase.failed;
        final resumable = status.downloadedBytes > 0;
        return AppSettingRow(
          title: resumable
              ? l10n.settingsAiModelResume
              : l10n.settingsAiModelDownload,
          subtitle: !status.configured
              ? l10n.settingsAiModelNotReady
              : failed
              ? _failureText(l10n, status.failure)
              : null,
          value: l10n.settingsAiModelApprox(size),
          enabled: status.configured,
          onTap: () async {
            final wifiOnly = (await ref.read(
              getSettingsProvider,
            )()).wifiOnlyModelDownload;
            if (!context.mounted) return;
            final ok = await showAppConfirm(
              context,
              title: l10n.settingsAiDownloadConfirmTitle,
              message: wifiOnly
                  ? l10n.settingsAiDownloadConfirmWifi(size)
                  : l10n.settingsAiDownloadConfirmData(size),
              confirmLabel: l10n.settingsAiDownloadConfirmAction,
              cancelLabel: l10n.modelsCancel,
            );
            if (ok) await model.download();
          },
        );
    }
  }

  static String _failureText(AppLocalizations l10n, AiModelFailure failure) =>
      switch (failure) {
        AiModelFailure.network => l10n.settingsAiFailNetwork,
        AiModelFailure.notEnoughSpace => l10n.settingsAiFailSpace,
        AiModelFailure.wifiRequired => l10n.settingsAiFailWifi,
        _ => l10n.settingsAiFailUnknown,
      };

  /// 용량 표시: 1GB부터 소수 한 자리 GB, 그 아래는 정수 MB.
  static String _sizeLabel(int bytes) {
    final mb = bytes / (1024 * 1024);
    return mb >= 1024
        ? '${(mb / 1024).toStringAsFixed(1)}GB'
        : '${mb.round()}MB';
  }
}
