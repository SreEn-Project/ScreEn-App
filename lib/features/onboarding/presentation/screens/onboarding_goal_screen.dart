import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../study_goal/domain/entities/study_goal.dart';
import '../../../study_goal/presentation/view_models/study_record_view_model.dart';
import '../../../study_goal/presentation/widgets/goal_widgets.dart';
import '../../../../app/theme/app_type.dart';
import '../widgets/onboarding_parts.dart';

/// 온보딩 마지막 단계 (새 시안 "온보딩 · 학습 목표"): 자동 집계 목표 3개의 켜고 끔 · 목표치와
/// 직접 체크할 추천 목표 하나를 정하고 시작한다. "나중에 하기"는 아무것도 저장하지 않고 홈으로 간다.
class OnboardingGoalScreen extends ConsumerStatefulWidget {
  const OnboardingGoalScreen({super.key});

  @override
  ConsumerState<OnboardingGoalScreen> createState() =>
      _OnboardingGoalScreenState();
}

class _OnboardingGoalScreenState extends ConsumerState<OnboardingGoalScreen> {
  static const _kinds = [
    GoalKind.memorized,
    GoalKind.minutes,
    GoalKind.sessions,
  ];

  /// 추천 목표치 (시안: 5개 · 10분 · 1회).
  final _targets = {
    GoalKind.memorized: 5,
    GoalKind.minutes: 10,
    GoalKind.sessions: 1,
  };

  /// 추천: 외운 단어 · 학습 시간은 켜고 학습 횟수는 끈 채로 시작한다 (시안).
  final _enabled = {for (final k in _kinds) k: k != GoalKind.sessions};
  bool _sample = false;
  bool _saving = false;

  Future<void> _start() async {
    if (_saving) return;
    setState(() => _saving = true);
    final l10n = AppLocalizations.of(context);
    await ref.read(goalSettingsViewModelProvider.future);
    final model = ref.read(goalSettingsViewModelProvider.notifier);
    for (final kind in _kinds) {
      await model.setAuto(kind, _targets[kind]!, enabled: _enabled[kind]!);
    }
    if (_sample) await model.addDaily(l10n.onboardingGoalSample);
    if (mounted) context.go(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    // 저장하는 동안 ViewModel이 사라지지 않게 붙들고 있는다.
    ref.watch(goalSettingsViewModelProvider);

    Widget row(GoalKind kind) {
      final on = _enabled[kind]!;
      final hint = switch (kind) {
        GoalKind.memorized => l10n.onboardingMemorizedHint,
        GoalKind.sessions => l10n.onboardingSessionsHint,
        _ => l10n.goalHint(kind),
      };
      return Pressable(
        onTap: () async {
          final value = await showGoalTargetSheet(
            context,
            kind: kind,
            initial: _targets[kind]!,
          );
          if (value != null) setState(() => _targets[kind] = value);
        },
        scale: 0.99,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTokens.rowPaddingH,
            vertical: 14,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.goalSettingName(kind),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontSize: AppType.titleL,
                        fontWeight: FontWeight.w700,
                        color: on ? null : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      hint,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: AppType.body,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                l10n.goalTarget(kind, _targets[kind]!),
                style: theme.textTheme.bodySmall?.copyWith(
                  fontSize: AppType.body,
                  color: on ? null : context.tokens.mute,
                ),
              ),
              const SizedBox(width: AppTokens.space12),
              AppSwitch(
                value: on,
                onChanged: (v) => setState(() => _enabled[kind] = v),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            OnboardingTop(onBack: () => context.go(AppRoutes.permission)),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  OnboardingHeading(
                    title: l10n.onboardingGoalTitle,
                    highlight: l10n.onboardingGoalHighlight,
                    body: l10n.onboardingGoalBody,
                  ),
                  const SizedBox(height: 18),
                  AppSectionBand(l10n.onboardingGoalAuto),
                  AppTileGroup(children: [for (final k in _kinds) row(k)]),
                  const SizedBox(height: 14),
                  AppSectionBand(l10n.onboardingGoalManual),
                  AppTileGroup(
                    children: [
                      Semantics(
                        selected: _sample,
                        child: Pressable(
                          onTap: () => setState(() => _sample = !_sample),
                          scale: 0.99,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppTokens.rowPaddingH,
                              vertical: AppTokens.space16,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    l10n.onboardingGoalSample,
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(
                                          fontSize: AppType.titleL,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                ),
                                AppRadioDot(selected: _sample),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            OnboardingBottom(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Pressable(
                      onTap: () => context.go(AppRoutes.home),
                      semanticLabel: l10n.onboardingGoalLater,
                      child: Padding(
                        padding: const EdgeInsets.only(
                          top: AppTokens.space4,
                          bottom: 14,
                        ),
                        child: Text(
                          l10n.onboardingGoalLater,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontSize: AppType.bodyL,
                          ),
                        ),
                      ),
                    ),
                  ),
                  AppButton(
                    label: l10n.onboardingStart,
                    height: AppTokens.largeButtonHeight,
                    onPressed: _saving ? null : _start,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
