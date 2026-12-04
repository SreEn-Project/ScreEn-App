import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../app/theme/app_type.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../view_models/app_prefs.dart';
import '../view_models/data_view_model.dart';
import '../widgets/setting_sheets.dart';

/// 캐시 정리 (시안 "캐시 정리"): 앱 캐시 용량 확인 · 비우기. 최대 용량 · 자동 정리는 아직 값만 남긴다.
class CacheScreen extends ConsumerWidget {
  const CacheScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final bytes = ref.watch(cacheViewModelProvider).value;
    final limit = ref.watch(cacheLimitPrefProvider);
    final autoTrim = ref.watch(cacheAutoTrimPrefProvider) == 1;
    void setAutoTrim(bool on) =>
        ref.read(cacheAutoTrimPrefProvider.notifier).set(on ? 1 : 0);

    return AppPage(
      title: l10n.cacheTitle,
      padding: EdgeInsets.zero,
      topPadding: 0,
      children: [
        Padding(
          padding: const EdgeInsets.all(AppTokens.pagePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.cacheHeadline,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontSize: AppType.tile,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(l10n.cacheBody, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
        AppRowSection(
          title: l10n.cacheUsage,
          children: [
            AppSettingRow(
              title: l10n.cacheCurrent,
              value: bytes == null ? '' : cacheSizeLabel(bytes),
            ),
            AppSettingRow(
              title: l10n.cacheLimit,
              value: '${limit}MB',
              onTap: () async {
                final v = await showSettingChoiceSheet<int>(
                  context,
                  title: l10n.cacheLimit,
                  selected: limit,
                  choices: [
                    for (final mb in [128, 256, 512])
                      SettingChoice(mb, '${mb}MB'),
                  ],
                );
                if (v != null) {
                  await ref.read(cacheLimitPrefProvider.notifier).set(v);
                }
              },
            ),
          ],
        ),
        AppRowSection(
          title: l10n.cacheAuto,
          children: [
            AppSettingRow(
              title: l10n.cacheAutoTrim,
              onTap: () => setAutoTrim(!autoTrim),
              trailing: AppSwitch(value: autoTrim, onChanged: setAutoTrim),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
          child: AppButton.secondary(
            label: l10n.cacheClear,
            quietBorder: true,
            height: 54,
            onPressed: bytes == null
                ? null
                : () async {
                    await ref.read(cacheViewModelProvider.notifier).clear();
                    if (context.mounted) {
                      AppToast.show(context, l10n.cacheCleared);
                    }
                  },
          ),
        ),
      ],
    );
  }
}

/// 백업 · 복원 (시안 "백업 · 복원"). 파일 내보내기 · 가져오기는 아직 없어 누르면 안내만 한다.
class BackupScreen extends StatelessWidget {
  const BackupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    void notYet() => AppToast.show(context, l10n.notReady);

    return AppPage(
      title: l10n.backupTitle,
      padding: EdgeInsets.zero,
      topPadding: 0,
      children: [
        AppRowSection(
          title: l10n.backupSection,
          children: [
            AppSettingRow(
              title: l10n.backupExport,
              subtitle: l10n.backupExportHint,
              onTap: notYet,
            ),
            AppSettingRow(
              title: l10n.backupImport,
              subtitle: l10n.backupImportHint,
              onTap: notYet,
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(40, 16, 40, 0),
          child: Text(l10n.backupKeyNote, style: theme.textTheme.bodySmall),
        ),
      ],
    );
  }
}
