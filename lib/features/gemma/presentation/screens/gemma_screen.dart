import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../app/theme/app_type.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../language/presentation/view_models/target_language_view_model.dart';
import '../../../settings/domain/entities/translator_settings.dart';
import '../../../settings/presentation/view_models/engine_view_model.dart';
import '../../domain/entities/gemma_status.dart';
import '../view_models/gemma_view_model.dart';

final _licenseUrl = Uri.parse(
  'https://huggingface.co/litert-community/Gemma3-1B-IT',
);
final _tokenUrl = Uri.parse('https://huggingface.co/settings/tokens');

const _gb = 1024 * 1024 * 1024;

/// 크기를 "555MB" · "1.2GB"로.
String _sizeLabel(int bytes) => bytes < _gb
    ? '${(bytes / (1024 * 1024)).round()}MB'
    : '${(bytes / _gb).toStringAsFixed(1).replaceAll('.0', '')}GB';

/// 전용 번역 AI (#174, 시안 "전용 번역 AI" 받기 전 · 받는 중 · 받음).
/// Hugging Face 토큰 칸은 토큰이 필요해 받기가 막혔을 때만 나타난다.
class GemmaScreen extends ConsumerWidget {
  const GemmaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final status =
        ref.watch(gemmaViewModelProvider).value ?? const GemmaStatus();
    final model = ref.read(gemmaViewModelProvider.notifier);
    final engine = ref.watch(engineViewModelProvider).value;
    final inUse = status.isReady && engine == EngineType.gemma;

    final badge = status.isDownloading
        ? l10n.gemmaBadgeLoading
        : !status.isReady
        ? l10n.gemmaBadgeNone
        : inUse
        ? l10n.gemmaBadgeInUse
        : l10n.gemmaBadgeReady;

    final failureText = switch (status.failure) {
      GemmaFailure.none => null,
      GemmaFailure.tokenRequired => l10n.gemmaErrorToken,
      GemmaFailure.licenseNotAccepted => l10n.gemmaErrorLicense,
      GemmaFailure.network => l10n.gemmaErrorNetwork,
      GemmaFailure.notEnoughSpace => l10n.gemmaErrorSpace,
      GemmaFailure.unknown => l10n.gemmaErrorUnknown,
    };
    final needsToken =
        status.failure == GemmaFailure.tokenRequired ||
        status.failure == GemmaFailure.licenseNotAccepted;

    Widget inset(Widget child, {double top = AppTokens.space12}) => Padding(
      padding: EdgeInsets.fromLTRB(
        AppTokens.pagePadding,
        top,
        AppTokens.pagePadding,
        0,
      ),
      child: child,
    );

    return Scaffold(
      body: SafeArea(
        child: AppHeaderColumn(
          children: [
            AppHeader(title: l10n.gemmaTitle),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: AppTokens.sectionGap),
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTokens.pagePadding,
                      vertical: 18,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                l10n.gemmaHeading,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontSize: AppType.featureTitle,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppTokens.space8),
                            AppPillButton(label: badge),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          l10n.gemmaTagline,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontSize: AppType.body,
                            color: bodyInkColor(colors),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (status.isDownloading) ...[
                    AppRowSection(
                      title: l10n.gemmaBadgeLoading,
                      children: [_ProgressRow(status)],
                    ),
                    inset(
                      AppButton.dangerOutline(
                        label: l10n.gemmaCancel,
                        height: 54,
                        onPressed: model.cancel,
                      ),
                      top: AppTokens.space16,
                    ),
                  ] else if (status.isReady) ...[
                    AppRowSection(
                      title: l10n.gemmaModelBand,
                      children: [
                        AppSettingRow(
                          title: l10n.gemmaVersionRow,
                          value: l10n.gemmaVersionValue,
                          trailing: const SizedBox.shrink(),
                        ),
                        AppSettingRow(
                          title: l10n.gemmaUsedRow,
                          value: _sizeLabel(status.totalBytes),
                          trailing: const SizedBox.shrink(),
                        ),
                        AppSettingRow(
                          title: l10n.gemmaUpdateRow,
                          value: l10n.gemmaUpToDate,
                          onTap: () => AppToast.show(context, l10n.notReady),
                        ),
                      ],
                    ),
                    AppRowSection(
                      title: l10n.gemmaManageBand,
                      children: [
                        AppSettingRow(
                          title: l10n.gemmaDeleteRow,
                          subtitle: l10n.gemmaDeleteRowSub,
                          onTap: () => _confirmDelete(context, ref),
                        ),
                      ],
                    ),
                  ] else ...[
                    AppRowSection(
                      title: l10n.gemmaDeviceBand,
                      children: [
                        AppSettingRow(
                          title: l10n.gemmaRecommended,
                          subtitle: status.deviceRamMb == 0
                              ? null
                              : l10n.gemmaRamBasis(
                                  '${(status.deviceRamMb / 1024).round()}',
                                ),
                          value: status.ramSufficient
                              ? l10n.gemmaTierStandard
                              : l10n.gemmaTierUnsupported,
                          trailing: const SizedBox.shrink(),
                        ),
                        AppSettingRow(
                          title: l10n.gemmaSizeRow,
                          value: l10n.gemmaAbout(_sizeLabel(status.totalBytes)),
                          trailing: const SizedBox.shrink(),
                        ),
                        if (status.freeBytes > 0)
                          AppSettingRow(
                            title: l10n.gemmaFreeRow,
                            value: _sizeLabel(status.freeBytes),
                            trailing: const SizedBox.shrink(),
                          ),
                      ],
                    ),
                    AppRowSection(
                      title: l10n.gemmaDownloadBand,
                      children: [
                        AppSettingRow(
                          title: l10n.gemmaWifiOnly,
                          trailing: AppSwitch(
                            value:
                                ref
                                    .watch(wifiOnlyDownloadViewModelProvider)
                                    .value ??
                                true,
                            onChanged: (on) => ref
                                .read(
                                  wifiOnlyDownloadViewModelProvider.notifier,
                                )
                                .setEnabled(on),
                          ),
                        ),
                      ],
                    ),
                    inset(
                      AppButton(
                        label: status.downloadedBytes > 0
                            ? l10n.gemmaResume
                            : l10n.gemmaDownloadButton(
                                _sizeLabel(status.totalBytes),
                              ),
                        height: 52,
                        onPressed: status.ramSufficient ? model.download : null,
                      ),
                      top: AppTokens.space16,
                    ),
                    if (!status.ramSufficient)
                      inset(
                        AppNotice.error(
                          l10n.gemmaRamLow(
                            (status.deviceRamMb / 1024).toStringAsFixed(1),
                            (status.minRamMb / 1024).toStringAsFixed(1),
                          ),
                        ),
                      ),
                    if (failureText != null)
                      inset(AppNotice.error(failureText)),
                    if (needsToken) inset(_TokenForm(status)),
                  ],
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      24,
                      AppTokens.space16,
                      24,
                      0,
                    ),
                    child: Text(
                      l10n.gemmaFootnote,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: AppType.caption,
                        height: 1.6,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final model = ref.read(gemmaViewModelProvider.notifier);
    final ok = await showAppConfirm(
      context,
      title: l10n.gemmaDeleteTitle,
      message: l10n.gemmaDeleteBody,
      confirmLabel: l10n.modelsDelete,
      cancelLabel: l10n.modelsCancel,
      destructive: true,
    );
    if (ok) await model.delete();
  }
}

/// "모델 받는 중 · 420MB / 1GB" + 진행 막대.
class _ProgressRow extends StatelessWidget {
  const _ProgressRow(this.status);

  final GemmaStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTokens.pagePadding,
        vertical: AppTokens.space16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(l10n.gemmaProgressRow, style: rowTitleStyle(theme)),
              ),
              Text(
                '${_sizeLabel(status.downloadedBytes)} / '
                '${_sizeLabel(status.totalBytes)}',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontSize: AppType.body,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          AppProgressBar(value: status.progress, height: 8),
        ],
      ),
    );
  }
}

/// Hugging Face 토큰 칸: 사용 조건 동의 · 토큰이 필요해 받기가 막혔을 때.
class _TokenForm extends ConsumerStatefulWidget {
  const _TokenForm(this.status);

  final GemmaStatus status;

  @override
  ConsumerState<_TokenForm> createState() => _TokenFormState();
}

class _TokenFormState extends ConsumerState<_TokenForm> {
  final _token = TextEditingController();

  @override
  void dispose() {
    _token.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    await ref.read(gemmaViewModelProvider.notifier).saveToken(_token.text);
    if (!mounted) return;
    _token.clear();
    setState(() {});
    AppToast.show(context, l10n.gemmaTokenSaved);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    Future<void> open(Uri url) =>
        launchUrl(url, mode: LaunchMode.externalApplication);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.gemmaTokenIntro, style: theme.textTheme.bodySmall),
        const SizedBox(height: AppTokens.space12),
        AppTextField(
          controller: _token,
          hint: widget.status.hasToken
              ? l10n.gemmaTokenSavedHint
              : l10n.gemmaTokenHint,
          obscure: true,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: AppTokens.space8),
        AppButton(
          label: l10n.apiKeySave,
          height: 52,
          onPressed: _token.text.trim().isEmpty ? null : _save,
        ),
        AppButton.text(
          label: l10n.gemmaLicenseLink,
          onPressed: () => open(_licenseUrl),
        ),
        AppButton.text(
          label: l10n.gemmaTokenLink,
          onPressed: () => open(_tokenUrl),
        ),
      ],
    );
  }
}
