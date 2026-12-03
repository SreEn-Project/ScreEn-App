import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../../app/router.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../history/domain/entities/history_entry.dart';
import '../../../history/presentation/view_models/history_view_model.dart';
import '../../../history/presentation/widgets/history_card.dart';
import '../../../history/presentation/widgets/history_detail_sheet.dart';
import '../view_models/study_record_view_model.dart';
import '../widgets/goal_widgets.dart';
import '../../../../app/theme/app_type.dart';

/// 기록 탭 (새 시안 "기록", AD-23): 학습 기록 달력(날짜별 목표 달성률) → 고른 날의 목표 → 번역 기록 미리보기.
/// 번역 기록 전체(검색 · 삭제)는 "전체 보기"로 연다.
class StudyRecordScreen extends ConsumerWidget {
  const StudyRecordScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toString();
    final state = ref.watch(studyRecordViewModelProvider).value;
    final model = ref.read(studyRecordViewModelProvider.notifier);
    const side = EdgeInsets.symmetric(horizontal: AppTokens.pagePadding);

    Widget sectionHead(String title, {String? note, Widget? trailing}) =>
        Padding(
          padding: side,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (note != null) ...[
                const SizedBox(width: AppTokens.space8),
                Flexible(
                  child: Text(
                    note,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
              const Spacer(),
              ?trailing,
            ],
          ),
        );

    final todayRatio = state?.today.ratio;
    final day = state?.dayGoals;

    return AppPage(
      title: l10n.navHistory,
      withBottomNav: true,
      padding: EdgeInsets.zero,
      children: [
        sectionHead(
          l10n.recordStudy,
          note: todayRatio == null
              ? null
              : l10n.recordTodayRatio((todayRatio * 100).round()),
        ),
        const SizedBox(height: AppTokens.space12),
        if (state != null)
          Padding(
            padding: side,
            child: GoalCalendar(
              month: state.month,
              selected: state.selected,
              ratios: state.monthGoals.ratios,
              dayGoalDates: state.monthGoals.dayGoalDates,
              onSelect: model.select,
              onMoveMonth: model.moveMonth,
            ),
          ),
        const SizedBox(height: AppTokens.space24),
        if (state != null && day != null) ...[
          AppSectionBand(
            l10n.goalDayTitle(DateFormat.MMMEd(locale).format(state.selected)),
            trailing: AppButton.text(
              label: day.items.isEmpty
                  ? '${l10n.goalSettings} ›'
                  : '${l10n.goalDoneCount(day.doneCount, day.items.length)} · ${l10n.goalSettings} ›',
              onPressed: () async {
                await context.push(AppRoutes.goals);
                await model.reload();
              },
            ),
          ),
          AppTileGroup(
            children: [
              if (day.items.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(AppTokens.pagePadding),
                  child: Text(l10n.goalNone, style: theme.textTheme.bodySmall),
                ),
              for (final item in day.items)
                GoalProgressRow(
                  item: item,
                  onToggle: item.goal.isAuto
                      ? null
                      : (checked) =>
                            model.toggleCheck(item.goal, checked: checked),
                  onRemove: item.goal.isAuto || item.goal.isDaily
                      ? null
                      : () => model.removeGoal(item.goal.id),
                ),
              GoalAddRow(
                label: l10n.goalAddForDay,
                onTap: () async {
                  final title = await showGoalTitleSheet(
                    context,
                    title: l10n.goalAddForDay,
                  );
                  if (title != null) await model.addDayGoal(title);
                },
              ),
            ],
          ),
        ],
        const SizedBox(height: AppTokens.space24),
        sectionHead(
          l10n.recordTranslations,
          trailing: AppButton.text(
            label: '${l10n.homeRecentSeeAll} ›',
            onPressed: () => context.push(AppRoutes.translations),
          ),
        ),
        const SizedBox(height: AppTokens.space8),
        const _RecentTranslations(),
      ],
    );
  }
}

/// 번역 기록 미리보기 (최근 5개): 원문(작게) · 번역 · 시간 · 언어 방향.
class _RecentTranslations extends ConsumerWidget {
  const _RecentTranslations();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context);
    final entries =
        ref.watch(recentHistoryProvider(HistoryPeriod.all)).value ??
        const <HistoryEntry>[];
    if (entries.isEmpty) {
      return AppEmptyState(
        icon: Symbols.history_rounded,
        title: l10n.homeRecentEmpty,
      );
    }
    return AppTileGroup(
      children: [
        for (final e in entries.take(5))
          Pressable(
            onTap: () => HistoryDetailSheet.show(context, e),
            scale: 0.99,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTokens.pagePadding,
                vertical: 13,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          e.original,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          e.translated,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontSize: AppType.title,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppTokens.space12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        DateFormat.jm(locale.toString()).format(e.translatedAt),
                        style: theme.textTheme.bodySmall,
                      ),
                      Text(
                        '${historyLanguageName(e.sourceLanguage, locale.languageCode)} → '
                        '${historyLanguageName(e.targetLanguage, locale.languageCode)}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
