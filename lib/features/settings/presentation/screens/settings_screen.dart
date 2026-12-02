import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../../app/router.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../app/theme/theme_mode_provider.dart';
import '../../../gemma/presentation/view_models/gemma_view_model.dart';
import '../../../language/domain/entities/supported_language.dart';
import '../../domain/entities/translator_settings.dart';
import '../view_models/ai_options_view_model.dart';
import '../view_models/api_key_view_model.dart';
import '../view_models/auto_translate_view_model.dart';
import '../view_models/capture_settings_view_model.dart';
import '../view_models/display_settings_view_model.dart';
import '../view_models/engine_view_model.dart';
import '../view_models/hide_after_interaction_view_model.dart';
import '../view_models/quick_languages_view_model.dart';
import '../widgets/setting_sheets.dart';
import '../../../../core/l10n/labels.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';

/// 설정 탭 (S-04, FL-06). FL-07 표시, FL-08 캡처 모드 항목도 여기 있다.
/// 대상 언어 · 언어 모델은 "언어" 탭으로 옮겼다 (D-016).
/// 값은 네이티브 설정(DataStore)에 바로 저장되고 실행 중인 오버레이에 반영된다.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppPage(
      title: l10n.settingsTitle,
      withBottomNav: true,
      padding: EdgeInsets.zero,
      children: [
        // 시안 "설정": 테마 → 번역(언어 · 번역 설정으로 들어가는 줄) → 학습 → 기타.
        const _ThemeSection(),
        AppSection(
          title: l10n.settingsSectionTranslate,
          child: AppCard.flat(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                AppListTile(
                  icon: Symbols.translate_rounded,
                  title: l10n.languagesTitle,
                  subtitle: l10n.modelsBody,
                  onTap: () => context.push(AppRoutes.languages),
                ),
                const AppDivider(),
                AppListTile(
                  icon: Symbols.tune_rounded,
                  title: l10n.translateSettingsTitle,
                  subtitle: l10n.translateSettingsHint,
                  onTap: () => context.push(AppRoutes.translateSettings),
                ),
              ],
            ),
          ),
        ),
        AppSection(
          title: l10n.learnTitle,
          child: AppCard.flat(
            padding: EdgeInsets.zero,
            child: AppListTile(
              icon: Symbols.flag_rounded,
              title: l10n.goalSettingsTitle,
              onTap: () => context.push(AppRoutes.goals),
            ),
          ),
        ),
        AppSection(
          title: l10n.settingsSectionEtc,
          child: AppCard.flat(
            padding: EdgeInsets.zero,
            child: AppListTile(
              icon: Symbols.info_rounded,
              title: l10n.settingsAbout,
              onTap: () => context.push(AppRoutes.about),
            ),
          ),
        ),
      ],
    );
  }
}

/// 번역 설정 (시안 "번역 설정"): 엔진 · 캡처 · 표시 · 빠른 언어 · 자동 번역. 설정 허브에서 들어온다.
/// 값은 네이티브 설정(DataStore)에 바로 저장되고 실행 중인 오버레이에 반영된다.
class TranslateSettingsScreen extends StatelessWidget {
  const TranslateSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppPage(
      title: l10n.translateSettingsTitle,
      padding: EdgeInsets.zero,
      children: const [
        _EngineSection(),
        _CaptureSection(),
        _DisplaySection(),
        _QuickLanguagesSection(),
        _AutoTranslateSection(),
      ],
    );
  }
}

class _EngineSection extends ConsumerWidget {
  const _EngineSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final selected =
        ref.watch(engineViewModelProvider).value ?? EngineType.mlKit;
    final viewModel = ref.read(engineViewModelProvider.notifier);
    final hasKey = {
      for (final e in EngineType.values)
        if (e.needsApiKey)
          e: ref.watch(apiKeyViewModelProvider(e)).value != null,
    };
    final ageConfirmed =
        ref.watch(aiOptionsViewModelProvider).value?.ageConfirmed ?? false;
    final gemmaReady =
        ref.watch(gemmaViewModelProvider).value?.isReady ?? false;
    return AppSection(
      title: l10n.settingsSectionEngine,
      child: AppCard.flat(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            for (final engine in EngineType.values) ...[
              _EngineTile(
                engine: engine,
                selected: engine == selected,
                // AI 엔진은 만 18세 확인(FL-09)과 그 엔진의 키가 있어야 고를 수 있다.
                disabledReason: engine == EngineType.gemma
                    ? (gemmaReady ? null : l10n.engineNeedsModel)
                    : !engine.needsApiKey
                    ? null
                    : !ageConfirmed
                    ? l10n.engineNeedsAge
                    : (hasKey[engine]! ? null : l10n.engineNeedsKey),
                onTap: () => viewModel.select(engine),
              ),
              const AppDivider(),
            ],
            AppListTile(
              title: l10n.settingsGemma,
              subtitle: l10n.settingsGemmaDetail,
              onTap: () => context.push(AppRoutes.gemma),
            ),
            const AppDivider(),
            AppListTile(
              title: l10n.settingsAiSetup,
              subtitle: l10n.settingsAiSetupDetail,
              onTap: () => context.push(AppRoutes.aiSetup),
            ),
          ],
        ),
      ),
    );
  }
}

class _EngineTile extends StatelessWidget {
  const _EngineTile({
    required this.engine,
    required this.selected,
    required this.disabledReason,
    required this.onTap,
  });

  final EngineType engine;
  final bool selected;
  final String? disabledReason;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;

    return AppListTile(
      title: l10n.engineName(engine),
      subtitle: disabledReason ?? l10n.engineDetail(engine),
      enabled: disabledReason == null,
      onTap: onTap,
      trailing: _RadioMark(selected: selected, color: colors.primary),
    );
  }
}

/// 원형 선택 표시 (Radio 대신).
class _RadioMark extends StatelessWidget {
  const _RadioMark({required this.selected, required this.color});

  final bool selected;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final outline = Theme.of(context).colorScheme.outline;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? color : outline,
          width: selected ? 6 : 2,
        ),
      ),
    );
  }
}

/// 캡처 모드 (FL-08): 기본 캡처 모드 · 고정 영역 초기화. 플로팅 버튼 메뉴에서 고른 모드와 같은 값이다.
class _CaptureSection extends ConsumerWidget {
  const _CaptureSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings =
        ref.watch(captureSettingsViewModelProvider).value ??
        const CaptureSettings();
    final viewModel = ref.read(captureSettingsViewModelProvider.notifier);

    return AppSection(
      title: l10n.settingsSectionCapture,
      child: AppCard.flat(
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppListTile(
              title: l10n.settingsDefaultCaptureMode,
              value: l10n.captureModeName(settings.mode),
              onTap: () async {
                final mode = await showSettingChoiceSheet<CaptureMode>(
                  context,
                  title: l10n.settingsDefaultCaptureMode,
                  selected: settings.mode,
                  choices: [
                    SettingChoice(
                      CaptureMode.fullScreen,
                      l10n.captureModeFull,
                      hint: l10n.captureHintFull,
                    ),
                    SettingChoice(
                      CaptureMode.dragRegion,
                      l10n.captureModeRegion,
                      hint: l10n.captureHintRegion,
                    ),
                    SettingChoice(
                      CaptureMode.fixedRegion,
                      l10n.captureModeFixed,
                      hint: l10n.captureHintFixed,
                    ),
                  ],
                );
                if (mode != null) await viewModel.setMode(mode);
              },
            ),
            const AppDivider(),
            AppListTile(
              title: l10n.settingsResetFixedRegion,
              subtitle: settings.hasFixedRegion
                  ? null
                  : l10n.settingsResetFixedRegionEmpty,
              enabled: settings.hasFixedRegion,
              onTap: viewModel.resetFixedRegion,
            ),
          ],
        ),
      ),
    );
  }
}

/// 표시 (FL-07): 결과 표시 방식 · 조작 뒤 숨김 · 플로팅 버튼 크기 · 투명도.
class _DisplaySection extends ConsumerWidget {
  const _DisplaySection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings =
        ref.watch(displaySettingsViewModelProvider).value ??
        const DisplaySettings();
    final viewModel = ref.read(displaySettingsViewModelProvider.notifier);

    return AppSection(
      title: l10n.settingsSectionDisplay,
      child: AppCard.flat(
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppListTile(
              title: l10n.settingsDisplayMode,
              value: l10n.displayModeName(settings.mode),
              onTap: () async {
                final mode = await showSettingChoiceSheet<DisplayMode>(
                  context,
                  title: l10n.settingsDisplayMode,
                  selected: settings.mode,
                  choices: [
                    SettingChoice(
                      DisplayMode.list,
                      l10n.displayModeList,
                      hint: l10n.displayHintList,
                    ),
                    SettingChoice(
                      DisplayMode.paragraph,
                      l10n.displayModeParagraph,
                      hint: l10n.displayHintParagraph,
                    ),
                    SettingChoice(
                      DisplayMode.overlay,
                      l10n.displayModeOverlay,
                      hint: l10n.displayHintOverlay,
                    ),
                  ],
                );
                if (mode != null) await viewModel.setMode(mode);
              },
            ),
            const AppDivider(),
            const _HideAfterInteraction(),
            const AppDivider(),
            AppListTile(
              title: l10n.settingsButtonSize,
              value: '${settings.buttonSizeDp}dp',
              onTap: () async {
                final v = await showSettingSliderSheet(
                  context,
                  title: l10n.settingsButtonSize,
                  value: settings.buttonSizeDp,
                  min: minButtonSizeDp,
                  max: maxButtonSizeDp,
                  step: buttonSizeStepDp,
                  format: (v) => '${v}dp',
                );
                if (v != null) await viewModel.setButtonSize(v);
              },
            ),
            const AppDivider(),
            AppListTile(
              title: l10n.settingsButtonOpacity,
              value: '${settings.buttonOpacityPercent}%',
              onTap: () async {
                final v = await showSettingSliderSheet(
                  context,
                  title: l10n.settingsButtonOpacity,
                  value: settings.buttonOpacityPercent,
                  min: minButtonOpacityPercent,
                  max: maxButtonOpacityPercent,
                  step: buttonOpacityStepPercent,
                  format: (v) => '$v%',
                );
                if (v != null) await viewModel.setButtonOpacity(v);
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// 빠른 언어 (FL-04): 플로팅 버튼 "빠른 언어" 버블에 나올 언어. 눌러서 편집 화면으로.
class _QuickLanguagesSection extends ConsumerWidget {
  const _QuickLanguagesSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final uiLanguage = Localizations.localeOf(context).languageCode;
    final codes =
        ref.watch(quickLanguagesViewModelProvider).value ??
        defaultQuickLanguages;

    return AppSection(
      title: l10n.settingsQuickLanguages,
      child: AppCard.flat(
        padding: EdgeInsets.zero,
        child: AppListTile(
          icon: Symbols.translate_rounded,
          title: l10n.settingsQuickLanguagesDetail,
          subtitle: codes
              .map(
                (code) =>
                    SupportedLanguage.byCode(code).displayName(uiLanguage),
              )
              .join(' · '),
          onTap: () => context.push(AppRoutes.quickLanguages),
        ),
      ),
    );
  }
}

/// 사용자가 화면을 조작한 뒤 이전 번역(덮어쓰기)을 숨기기까지의 시간 (#35). 자동 번역을 켜지 않아도 적용된다.
class _HideAfterInteraction extends ConsumerWidget {
  const _HideAfterInteraction();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final hideMs =
        ref.watch(hideAfterInteractionViewModelProvider).value ??
        defaultHideAfterInteractionMs;
    final viewModel = ref.read(hideAfterInteractionViewModelProvider.notifier);
    // 닫힘 시간은 덮어쓰기('본문 위에 표시')에서만 쓴다. 단어장 · 문장 시트는 항상 직접 닫는다.
    final overlay =
        ref.watch(displaySettingsViewModelProvider).value?.mode ==
        DisplayMode.overlay;
    // 자동 번역이 켜져 있으면 직접 닫기는 쓸 수 없다 (#86): 선택지에서 빼고, 저장된 값은 그대로 두되 네이티브가 즉시로 다룬다.
    final auto = ref.watch(autoTranslateViewModelProvider).value;
    final autoOn = (auto?.enabled ?? false) && (auto?.available ?? false);
    final choices = autoOn
        ? hideAfterInteractionChoicesMs.sublist(0, 4)
        : hideAfterInteractionChoicesMs;
    String label(int ms) => ms == hideNever
        ? l10n.settingsAutoNever
        : ms == 0
        ? l10n.settingsAutoInstant
        : l10n.secondsShort(
            (ms / 1000).toStringAsFixed(ms % 1000 == 0 ? 0 : 1),
          );

    final shown = hideMs < 0 && !autoOn
        ? hideNever
        : nearestChoice(hideAfterInteractionChoicesMs.sublist(0, 4), hideMs);
    return AppListTile(
      title: l10n.settingsHideAfterInteraction,
      value: overlay
          ? label(autoOn && hideMs < 0 ? 0 : hideMs)
          : l10n.settingsHideOverlayOnly,
      enabled: overlay,
      onTap: () async {
        final ms = await showSettingChoiceSheet<int>(
          context,
          title: l10n.settingsHideAfterInteraction,
          selected: shown,
          choices: [for (final c in choices) SettingChoice(c, label(c))],
        );
        if (ms != null) await viewModel.setHide(ms);
      },
    );
  }
}

/// 자동 번역 (#23): 켜기 · 새 번역을 보여 줄 시점 (#35). 값은 네이티브 설정에 바로 저장된다.
class _AutoTranslateSection extends ConsumerWidget {
  const _AutoTranslateSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings =
        ref.watch(autoTranslateViewModelProvider).value ??
        const AutoTranslateSettings();
    final viewModel = ref.read(autoTranslateViewModelProvider.notifier);
    String delayLabel(int ms) => ms == 0
        ? l10n.settingsAutoInstant
        : l10n.secondsShort(
            (ms / 1000).toStringAsFixed(ms % 1000 == 0 ? 0 : 1),
          );

    return AppSection(
      title: l10n.settingsSectionAuto,
      child: AppCard.flat(
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppListTile(
              icon: Symbols.autorenew_rounded,
              title: l10n.settingsAutoTranslate,
              subtitle: settings.available
                  ? l10n.settingsAutoTranslateDetail
                  : l10n.settingsAutoTranslateUnavailable,
              enabled: settings.available,
              onTap: () => viewModel.setEnabled(!settings.enabled),
              trailing: AppSwitch(
                value: settings.enabled && settings.available,
                onChanged: settings.available ? viewModel.setEnabled : null,
              ),
            ),
            if (settings.enabled && settings.available) ...[
              const AppDivider(),
              AppListTile(
                title: l10n.settingsAutoShowDelay,
                value: delayLabel(settings.showDelayMs),
                onTap: () async {
                  final ms = await showSettingChoiceSheet<int>(
                    context,
                    title: l10n.settingsAutoShowDelay,
                    selected: nearestChoice(
                      autoShowDelayChoicesMs,
                      settings.showDelayMs,
                    ),
                    choices: [
                      for (final c in autoShowDelayChoicesMs)
                        SettingChoice(c, delayLabel(c)),
                    ],
                  );
                  if (ms != null) await viewModel.setShowDelay(ms);
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// 테마: 시스템 · 라이트 · 다크. 값은 기기에만 저장되고 바로 반영된다.
class _ThemeSection extends ConsumerWidget {
  const _ThemeSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final mode = ref.watch(themeModeProvider);

    return AppSection(
      title: l10n.settingsSectionTheme,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppTokens.space12),
        child: AppSegmented<ThemeMode>(
          values: const [ThemeMode.light, ThemeMode.dark, ThemeMode.system],
          selected: mode,
          label: (m) => switch (m) {
            ThemeMode.light => l10n.themeLight,
            ThemeMode.dark => l10n.themeDark,
            ThemeMode.system => l10n.themeSystem,
          },
          onChanged: ref.read(themeModeProvider.notifier).set,
        ),
      ),
    );
  }
}
