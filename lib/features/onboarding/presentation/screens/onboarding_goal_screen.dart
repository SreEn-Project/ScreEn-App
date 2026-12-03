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
  final _enabled = {for (final k in _kinds) k: true};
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
            horizontal: AppTokens.pagePadding,
            vertical: AppTokens.space12,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.goalName(kind),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontSize: AppType.title,
                        color: on ? null : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(l10n.goalHint(kind), style: theme.textTheme.bodySmall),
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

    return AppPage(
      padding: EdgeInsets.zero,
      bottom: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppButton(
            label: l10n.onboardingStart,
            height: AppTokens.largeButtonHeight,
            onPressed: _saving ? null : _start,
          ),
          const SizedBox(height: AppTokens.space8),
          AppButton.text(
            label: l10n.onboardingGoalLater,
            onPressed: () => context.go(AppRoutes.home),
          ),
        ],
      ),
      children: [
        const SizedBox(height: 40),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTokens.pagePadding,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AccentTitle(
                text: l10n.onboardingGoalTitle,
                highlight: l10n.onboardingGoalHighlight,
                style: theme.textTheme.headlineLarge,
              ),
              const SizedBox(height: AppTokens.space12),
              Text(
                l10n.onboardingGoalBody,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppTokens.space24),
        AppSectionBand(l10n.onboardingGoalAuto),
        AppTileGroup(children: [for (final k in _kinds) row(k)]),
        const SizedBox(height: 18),
        AppSectionBand(l10n.onboardingGoalManual),
        AppTileGroup(
          children: [
            AppListTile(
              title: l10n.onboardingGoalSample,
              onTap: () => setState(() => _sample = !_sample),
              trailing: AppSwitch(
                value: _sample,
                onChanged: (v) => setState(() => _sample = v),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
