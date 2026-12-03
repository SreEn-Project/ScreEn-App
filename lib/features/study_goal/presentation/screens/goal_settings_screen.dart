import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/study_goal.dart';
import '../view_models/study_record_view_model.dart';
import '../widgets/goal_widgets.dart';
import '../../../../app/theme/app_type.dart';

/// 학습 목표 설정 (시안 "StudyGoal", AD-23): 달력에서 고른 날만의 목표, 자동 집계 목표 3개
/// (켜고 끔 · 목표치), 매일 직접 체크하는 목표. 매일 목표는 바꾼 값이 오늘부터 적용된다.
class GoalSettingsScreen extends ConsumerWidget {
  const GoalSettingsScreen({super.key});

  static const _autoKinds = [
    GoalKind.memorized,
    GoalKind.minutes,
    GoalKind.sessions,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final state = ref.watch(goalSettingsViewModelProvider).value;
    final goals = state?.daily;
    final model = ref.read(goalSettingsViewModelProvider.notifier);
    final colors = theme.colorScheme;

    StudyGoal? auto(GoalKind kind) =>
        goals?.where((g) => g.kind == kind).firstOrNull;

    Widget autoRow(GoalKind kind) {
      final goal = auto(kind);
      final enabled = goal?.enabled ?? false;
      final target = goal?.target ?? defaultGoalTarget(kind);
      return Pressable(
        onTap: () async {
          final value = await showGoalTargetSheet(
            context,
            kind: kind,
            initial: target,
          );
          if (value != null) await model.setAuto(kind, value, enabled: true);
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
                      l10n.goalSettingName(kind),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontSize: AppType.title,
                        fontWeight: FontWeight.w600,
                        color: enabled ? null : colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(l10n.goalHint(kind), style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
              Text(
                l10n.goalTarget(kind, target),
                style: theme.textTheme.bodySmall?.copyWith(
                  fontSize: AppType.body,
                  color: enabled ? null : context.tokens.mute,
                ),
              ),
              const SizedBox(width: AppTokens.space12),
              AppSwitch(
                value: enabled,
                onChanged: (on) => model.setAuto(kind, target, enabled: on),
              ),
            ],
          ),
        ),
      );
    }

    final customs = [
      for (final g in goals ?? const <StudyGoal>[])
        if (g.kind == GoalKind.custom) g,
    ];

    return AppPage(
      title: l10n.goalSettingsTitle,
      padding: EdgeInsets.zero,
      topPadding: 0,
      children: [
        if (state != null) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppTokens.pagePadding,
              AppTokens.space12,
              AppTokens.pagePadding,
              14,
            ),
            child: GoalPickCalendar(
              month: state.month,
              selected: state.selected,
              dayGoalDates: state.dayGoalDates,
              onSelect: model.select,
              onMoveMonth: model.moveMonth,
            ),
          ),
          AppSectionBand(
            l10n.goalDayOnlyTitle(
              DateFormat.MMMEd(Localizations.localeOf(context).toString())
                  .format(state.selected),
            ),
          ),
          AppTileGroup(
            children: [
              for (final g in state.dayOnly)
                GoalTitleRow(
                  title: g.title ?? '',
                  onRemove: () => model.remove(g.id),
                ),
              GoalAddRow(
                label: l10n.goalAddForDay,
                onTap: () async {
                  final title = await showGoalTitleSheet(
                    context,
                    hint: l10n.goalAddHintDay,
                  );
                  if (title != null) await model.addForDay(title);
                },
              ),
            ],
          ),
          const SizedBox(height: 18),
        ],
        AppSectionBand(l10n.goalAutoSection),
        AppTileGroup(children: [for (final k in _autoKinds) autoRow(k)]),
        const SizedBox(height: 18),
        AppSectionBand(l10n.goalCustomSection),
        AppTileGroup(
          children: [
            for (final g in customs)
              GoalTitleRow(
                title: g.title ?? '',
                onRemove: () => model.remove(g.id),
              ),
            GoalAddRow(
              label: l10n.goalAddDaily,
              onTap: () async {
                final title = await showGoalTitleSheet(
                  context,
                  hint: l10n.goalAddHintDaily,
                );
                if (title != null) await model.addDaily(title);
              },
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppTokens.pagePadding,
            AppTokens.space12,
            AppTokens.pagePadding,
            0,
          ),
          child: Text(
            l10n.goalSettingsNote,
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: AppType.caption,
              height: 1.6,
            ),
          ),
        ),
      ],
    );
  }
}
