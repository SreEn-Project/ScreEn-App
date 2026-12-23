import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../app/theme/app_type.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../language/domain/entities/supported_language.dart';
import '../../../language/presentation/view_models/target_language_view_model.dart';
import '../../../language/presentation/widgets/language_pair_bar.dart';
import '../../../settings/domain/entities/translator_settings.dart';
import '../../../settings/presentation/view_models/quick_languages_view_model.dart';
import '../view_models/language_models_view_model.dart';
import '../widgets/quick_language_sheet.dart';

/// 언어 (시안 "언어"): 번역할 · 번역될 언어(FL-04), 빠른 언어, 받은 언어 · 받을 수 있는 언어(S-05, FL-05).
/// 받은 모델은 ML Kit이 기기에 둔 것을 그대로 보여 준다. ML Kit은 진행률 · 중단을 주지 않아
/// 받는 중에는 "받는 중"만 보이고, 취소하면 다 받은 뒤 지운다.
class LanguageModelsScreen extends ConsumerStatefulWidget {
  const LanguageModelsScreen({super.key});

  @override
  ConsumerState<LanguageModelsScreen> createState() =>
      _LanguageModelsScreenState();
}

const _modelSizeMb = 30;

/// 영어 모델은 ML Kit 번역에 항상 들어 있어 지울 수 없다.
const _builtInCode = 'en';

class _LanguageModelsScreenState extends ConsumerState<LanguageModelsScreen> {
  bool _showInstalled = true;
  bool _showAvailable = true;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final target = ref.watch(targetLanguageViewModelProvider).value ?? 'ko';
    final quick =
        ref.watch(quickLanguagesViewModelProvider).value ??
        defaultQuickLanguages;
    final models =
        ref.watch(languageModelsViewModelProvider).value ??
        const LanguageModelsState();
    final viewModel = ref.read(languageModelsViewModelProvider.notifier);
    final quickModel = ref.read(quickLanguagesViewModelProvider.notifier);
    ref.listen(languageModelsViewModelProvider, (previous, next) {
      final before = previous?.value?.failed ?? const <String>{};
      final now = next.value?.failed ?? const <String>{};
      if (now.difference(before).isNotEmpty) {
        AppToast.show(
          context,
          l10n.modelsDownloadFailed,
          kind: AppMessageKind.error,
        );
      }
    });

    final installed = SupportedLanguage.all
        .where((l) => models.installed.contains(l.code))
        .toList();
    final available = SupportedLanguage.all
        .where((l) => !models.installed.contains(l.code))
        .toList();
    Widget chevron(bool open) => Icon(
      open ? LucideIcons.chevronUp : LucideIcons.chevronDown,
      size: 16,
      color: colors.primary,
    );

    return AppPage(
      title: l10n.languagesTitle,
      padding: EdgeInsets.zero,
      topPadding: 0,
      children: [
        const LanguagePairBar(),
        AppSectionBand(l10n.settingsQuickLanguages),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppTokens.pagePadding + AppTokens.space4,
            AppTokens.space4,
            AppTokens.pagePadding + AppTokens.space4,
            14,
          ),
          child: Text(
            l10n.quickLanguagesNote(maxQuickLanguages),
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: AppType.caption,
              height: 1.6,
            ),
          ),
        ),
        AppTileGroup(
          children: [
            for (final code in quick)
              _LanguageRow(
                name: SupportedLanguage.byCode(code).nativeName,
                action: AppPillButton(
                  label: l10n.quickRemove,
                  kind: AppPillKind.outline,
                  onPressed: quick.length > minQuickLanguages
                      ? () => quickModel.toggle(code)
                      : null,
                ),
              ),
            if (quick.length < maxQuickLanguages)
              Pressable(
                scale: 1,
                onTap: () async {
                  final picked = await showQuickLanguageSheet(
                    context,
                    candidates: [
                      for (final l in installed)
                        if (!quick.contains(l.code)) l,
                    ],
                    room: maxQuickLanguages - quick.length,
                  );
                  if (picked != null) await quickModel.addAll(picked);
                },
                child: SizedBox(
                  height: AppTokens.rowHeight,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(LucideIcons.plus, size: 18, color: colors.primary),
                      const SizedBox(width: 6),
                      Text(
                        l10n.quickAdd,
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontSize: AppType.bodyL,
                          fontWeight: FontWeight.w700,
                          color: colors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppTokens.space16),
        AppRowSection(
          title: l10n.modelsSectionInstalled,
          count: l10n.countItems(installed.length),
          trailing: chevron(_showInstalled),
          onTitleTap: () => setState(() => _showInstalled = !_showInstalled),
          expanded: _showInstalled,
          children: [
            for (final language in installed)
              if (language.code == target || language.code == _builtInCode)
                _LanguageRow(
                  name: language.nativeName,
                  subtitle: language.code == target
                      ? l10n.modelsBaseLanguage
                      : null,
                  action: AppPillButton(
                    label: l10n.modelsBase,
                    kind: AppPillKind.muted,
                  ),
                )
              else
                _LanguageRow(
                  name: language.nativeName,
                  size: l10n.modelsSizeShort(_modelSizeMb),
                  action: AppPillButton(
                    label: l10n.modelsDelete,
                    kind: AppPillKind.danger,
                    onPressed: () => viewModel.delete(language.code),
                  ),
                ),
          ],
        ),
        // 받은 언어의 용량 합계는 그 목록 바로 밑에 둔다.
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppTokens.pagePadding + AppTokens.space4,
            AppTokens.space4,
            AppTokens.pagePadding + AppTokens.space4,
            AppTokens.space16,
          ),
          child: Text(
            l10n.modelsTotal(installed.length * _modelSizeMb),
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: AppType.caption,
            ),
          ),
        ),
        AppRowSection(
          title: l10n.modelsSectionAvailable,
          count: l10n.countItems(available.length),
          trailing: chevron(_showAvailable),
          onTitleTap: () => setState(() => _showAvailable = !_showAvailable),
          expanded: _showAvailable,
          children: [
            for (final language in available)
              if (models.downloading.contains(language.code))
                _LanguageRow(
                  name: language.nativeName,
                  subtitle: l10n.modelsDownloading,
                  action: AppPillButton(
                    label: l10n.modelsCancel,
                    kind: AppPillKind.outline,
                    onPressed: () => viewModel.cancel(language.code),
                  ),
                )
              else
                _LanguageRow(
                  name: language.nativeName,
                  subtitle: models.failed.contains(language.code)
                      ? l10n.modelsDownloadFailedShort
                      : null,
                  size: l10n.modelsSizeShort(_modelSizeMb),
                  action: AppPillButton(
                    label: l10n.modelsDownload,
                    onPressed: () => viewModel.download(language.code),
                  ),
                ),
          ],
        ),
      ],
    );
  }
}

/// 언어 한 줄: 이름(+ 설명), 오른쪽에 용량과 작은 버튼.
class _LanguageRow extends StatelessWidget {
  const _LanguageRow({
    required this.name,
    required this.action,
    this.subtitle,
    this.size,
  });

  final String name;
  final String? subtitle;
  final String? size;
  final Widget action;

  @override
  Widget build(BuildContext context) => AppSettingRow(
    title: name,
    subtitle: subtitle,
    value: size,
    trailing: action,
  );
}
