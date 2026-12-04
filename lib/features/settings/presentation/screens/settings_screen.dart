import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../app/router.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../app/theme/app_type.dart';
import '../../../../app/theme/theme_mode_provider.dart';
import '../../../../core/l10n/labels.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../gemma/presentation/view_models/gemma_view_model.dart';
import '../../../language/presentation/widgets/language_pair_bar.dart';
import '../../../study_goal/presentation/view_models/study_record_view_model.dart';
import '../../../vocabulary/presentation/view_models/word_view_mode.dart';
import '../../../vocabulary/presentation/widgets/word_list_sheets.dart';
import '../../domain/entities/translator_settings.dart';
import '../view_models/app_prefs.dart';
import '../view_models/auto_translate_view_model.dart';
import '../view_models/capture_settings_view_model.dart';
import '../view_models/data_view_model.dart';
import '../view_models/display_settings_view_model.dart';
import '../view_models/engine_order_view_model.dart';
import '../view_models/hide_after_interaction_view_model.dart';
import '../widgets/setting_sheets.dart';

/// 설정 탭 (S-04, FL-06, 시안 "설정"): 테마 → 번역(언어 · 번역 설정) → 학습 → 데이터 → 기타.
/// 번역에 관한 값은 "번역 설정"에 모은다.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppPage(
      header: const AppHeader.blank(),
      topPadding: 0,
      withBottomNav: true,
      padding: EdgeInsets.zero,
      children: [
        const _ThemeSection(),
        const _TranslateSection(),
        const _LearnSection(),
        const _DataSection(),
        AppRowSection(
          title: l10n.settingsSectionEtc,
          children: [
            AppSettingRow(
              title: l10n.settingsAbout,
              onTap: () => context.push(AppRoutes.about),
            ),
            AppSettingRow(
              title: l10n.contactTitle,
              onTap: () => context.push(AppRoutes.contact),
            ),
          ],
        ),
      ],
    );
  }
}

/// 번역: 언어 두 칸(+ 자세히 보기) · 번역 설정으로 들어가는 줄.
class _TranslateSection extends StatelessWidget {
  const _TranslateSection();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return AppRowSection(
      title: l10n.settingsSectionTranslate,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(
                left: AppTokens.pagePadding,
                right: AppTokens.pagePadding,
                top: AppTokens.space12,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.languagesTitle,
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontSize: AppType.caption,
                      fontWeight: FontWeight.w700,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  Pressable(
                    onTap: () => context.push(AppRoutes.languages),
                    child: Row(
                      children: [
                        Text(
                          l10n.seeDetail,
                          style: theme.textTheme.labelLarge?.copyWith(
                            fontSize: AppType.body,
                            fontWeight: FontWeight.w700,
                            color: colors.primary,
                          ),
                        ),
                        const SizedBox(width: 2),
                        Icon(
                          LucideIcons.chevronRight,
                          size: 14,
                          color: colors.primary,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const LanguagePairBar(
              padding: EdgeInsets.fromLTRB(
                AppTokens.pagePadding,
                AppTokens.space8,
                AppTokens.pagePadding,
                AppTokens.rowPaddingV,
              ),
            ),
          ],
        ),
        AppSettingRow(
          title: l10n.translateSettingsTitle,
          subtitle: l10n.translateSettingsHint,
          onTap: () => context.push(AppRoutes.translateSettings),
        ),
      ],
    );
  }
}

/// 학습: 학습 목표 · 오늘의 단어 알림 · 단어 정렬 · 단어 보기 방식.
class _LearnSection extends ConsumerWidget {
  const _LearnSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final goals = ref.watch(goalSettingsViewModelProvider).value?.daily;
    final alarm = ref.watch(wordAlarmPrefProvider) == 1;
    final sort = ref.watch(wordSortProvider);
    final view = ref.watch(wordViewModeProvider);
    void setAlarm(bool on) =>
        ref.read(wordAlarmPrefProvider.notifier).set(on ? 1 : 0);

    return AppRowSection(
      title: l10n.learnTitle,
      children: [
        AppSettingRow(
          title: l10n.goalSettingsTitle,
          value: goals == null ? null : l10n.settingsGoalCount(goals.length),
          onTap: () => context.push(AppRoutes.goals),
        ),
        AppSettingRow(
          title: l10n.settingsWordAlarm,
          onTap: () => setAlarm(!alarm),
          trailing: AppSwitch(value: alarm, onChanged: setAlarm),
        ),
        AppSettingRow(
          title: l10n.vocabMenuSort,
          value: wordSortLabel(l10n, sort),
          onTap: () => showWordSortSheet(context),
        ),
        AppSettingRow(
          title: l10n.settingsWordView,
          value: wordViewShortLabel(l10n, view),
          onTap: () => showWordViewSheet(context),
        ),
      ],
    );
  }
}

/// 데이터: 기록 저장 · 캐시 정리 · 백업 · 복원.
class _DataSection extends ConsumerWidget {
  const _DataSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final save = ref.watch(saveHistoryViewModelProvider).value ?? true;
    final model = ref.read(saveHistoryViewModelProvider.notifier);
    final cache = ref.watch(cacheViewModelProvider).value;

    return AppRowSection(
      title: l10n.settingsSectionData,
      children: [
        AppSettingRow(
          title: l10n.settingsSaveHistory,
          onTap: () => model.setEnabled(!save),
          trailing: AppSwitch(value: save, onChanged: model.setEnabled),
        ),
        AppSettingRow(
          title: l10n.cacheTitle,
          value: cache == null ? null : cacheSizeLabel(cache),
          onTap: () => context.push(AppRoutes.cache),
        ),
        AppSettingRow(
          title: l10n.backupTitle,
          onTap: () => context.push(AppRoutes.backup),
        ),
      ],
    );
  }
}

/// 번역 설정 (시안 "번역 설정"): 언어 · 엔진 · 캡처 · 표시 · 자동 번역. 설정 허브와 플로팅 버튼에서 들어온다.
/// 값은 네이티브 설정(DataStore)에 바로 저장되고 실행 중인 오버레이에 반영된다.
class TranslateSettingsScreen extends StatelessWidget {
  const TranslateSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppPage(
      title: l10n.translateSettingsTitle,
      padding: EdgeInsets.zero,
      topPadding: 0,
      children: const [
        LanguagePairBar(showChevron: false),
        _EngineSection(),
        _CaptureSection(),
        _DisplaySection(),
        _AutoTranslateSection(),
      ],
    );
  }
}

/// 번역 엔진: 사용할 엔진(우선순위) · 전용 번역 AI · 외부 AI 키.
class _EngineSection extends ConsumerWidget {
  const _EngineSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final engine = ref.watch(activeEngineProvider);
    final gemmaReady =
        ref.watch(gemmaViewModelProvider).value?.isReady ?? false;

    return AppRowSection(
      title: l10n.settingsSectionEngine,
      children: [
        AppSettingRow(
          title: l10n.enginePickTitle,
          value: l10n.engineShortName(engine),
          onTap: () => context.push(AppRoutes.engines),
        ),
        AppSettingRow(
          title: l10n.enginePrivateAi,
          subtitle: l10n.enginePrivateAiHint,
          value: gemmaReady ? l10n.engineReady : l10n.engineNotDownloaded,
          onTap: () => context.push(AppRoutes.gemma),
        ),
        AppSettingRow(
          title: l10n.externalKeysTitle,
          subtitle: l10n.externalKeysHint,
          onTap: () => context.push(AppRoutes.aiSetup),
        ),
      ],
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

    return AppRowSection(
      title: l10n.settingsSectionCapture,
      children: [
        AppSettingRow(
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
                  l10n.captureModeRegionLong,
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
        // 저장해 둔 고정 영역이 있을 때만: 지우면 다음 번역에서 영역을 새로 고른다.
        if (settings.hasFixedRegion)
          AppSettingRow(
            title: l10n.settingsResetFixedRegion,
            onTap: viewModel.resetFixedRegion,
          ),
      ],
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

    return AppRowSection(
      title: l10n.settingsSectionDisplay,
      children: [
        AppSettingRow(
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
            if (mode == null) return;
            final turnedOff = await viewModel.setMode(mode);
            if (turnedOff && context.mounted) {
              AppToast.show(context, l10n.settingsAutoTranslateTurnedOff);
            }
          },
        ),
        AppSettingRow(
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
              preview: (v) =>
                  (v.toDouble(), settings.buttonOpacityPercent / 100),
            );
            if (v != null) await viewModel.setButtonSize(v);
          },
        ),
        AppSettingRow(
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
              preview: (v) => (settings.buttonSizeDp.toDouble(), v / 100),
            );
            if (v != null) await viewModel.setButtonOpacity(v);
          },
        ),
      ],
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
    String label(int ms, String Function(String) seconds) => ms == hideNever
        ? l10n.settingsAutoNever
        : ms == 0
        ? l10n.settingsAutoInstant
        : seconds((ms / 1000).toStringAsFixed(ms % 1000 == 0 ? 0 : 1));

    final shown = hideMs < 0 && !autoOn
        ? hideNever
        : nearestChoice(hideAfterInteractionChoicesMs.sublist(0, 4), hideMs);
    return AppSettingRow(
      title: l10n.settingsHideAfterInteraction,
      value: overlay
          ? label(autoOn && hideMs < 0 ? 0 : hideMs, l10n.secondsLater)
          : l10n.settingsHideOverlayOnly,
      enabled: overlay,
      onTap: () async {
        final ms = await showSettingChoiceSheet<int>(
          context,
          title: l10n.settingsHideAfterInteraction,
          selected: shown,
          choices: [
            for (final c in choices)
              SettingChoice(
                c,
                label(c, l10n.secondsAfter),
                hint: c == hideNever ? l10n.settingsCloseManualHint : null,
              ),
          ],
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

    return AppRowSection(
      title: l10n.settingsSectionAuto,
      children: [
        AppSettingRow(
          title: l10n.settingsAutoTranslate,
          subtitle: settings.available
              ? null
              : settings.overlay
              ? l10n.settingsAutoTranslateUnavailable
              : l10n.settingsAutoTranslateOverlayOnly,
          enabled: settings.available,
          onTap: () => viewModel.setEnabled(!settings.enabled),
          trailing: AppSwitch(
            value: settings.enabled && settings.available,
            onChanged: settings.available ? viewModel.setEnabled : null,
          ),
        ),
        AppSettingRow(
          title: l10n.settingsAutoShowDelay,
          value: delayLabel(settings.showDelayMs),
          enabled: settings.enabled && settings.available,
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
                  SettingChoice(
                    c,
                    c == 0
                        ? l10n.settingsAutoInstant
                        : l10n.secondsAfter('${c ~/ 1000}'),
                    hint: switch (c) {
                      0 => l10n.settingsShowDelayInstantHint,
                      1000 => l10n.settingsShowDelayHint('1'),
                      _ => null,
                    },
                  ),
              ],
            );
            if (ms != null) await viewModel.setShowDelay(ms);
          },
        ),
        const _HideAfterInteraction(),
      ],
    );
  }
}

/// 테마: 라이트 · 다크 · 시스템. 값은 기기에만 저장되고 바로 반영된다.
class _ThemeSection extends ConsumerWidget {
  const _ThemeSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final mode = ref.watch(themeModeProvider);

    return AppRowSection(
      title: l10n.settingsSectionTheme,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTokens.pagePadding,
            vertical: AppTokens.space12,
          ),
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
      ],
    );
  }
}
