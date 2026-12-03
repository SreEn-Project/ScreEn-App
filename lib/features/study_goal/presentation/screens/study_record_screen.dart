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
    final colors = theme.colorScheme;
    final locale = Localizations.localeOf(context).toString();
    final state = ref.watch(studyRecordViewModelProvider).value;
    final model = ref.read(studyRecordViewModelProvider.notifier);
    const side = EdgeInsets.symmetric(horizontal: AppTokens.pagePadding);
    final total = ref.watch(historyCountProvider).value;

    Widget heading(String title, {String? note, Widget? trailing}) => Padding(
      padding: side,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(
            title,
            style: theme.textTheme.titleLarge?.copyWith(
              fontSize: AppType.featureTitle,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(width: AppTokens.space8),
          Expanded(
            child: Text(
              note ?? '',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: AppType.caption,
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );

    Widget link(String label, VoidCallback onTap, {bool bold = false}) =>
        Pressable(
          onTap: onTap,
          semanticLabel: label,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppTokens.space4),
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: AppType.caption,
                color: colors.primary,
                fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        );

    Future<void> openGoals() async {
      await context.push(AppRoutes.goals);
      await model.reload();
    }

    final todayRatio = state?.today.ratio;
    final day = state?.dayGoals;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: AppHeaderColumn(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AppHeader.blank(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(
                  top: 18,
                  bottom: AppTokens.bottomNavSpace + AppTokens.space16,
                ),
                children: [
                  heading(
                    l10n.recordStudy,
                    note: todayRatio == null
                        ? null
                        : l10n.recordTodayRatio((todayRatio * 100).round()),
                  ),
                  const SizedBox(height: 10),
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
                  const Padding(
                    padding: EdgeInsets.fromLTRB(
                      AppTokens.pagePadding,
                      AppTokens.sectionGap,
                      AppTokens.pagePadding,
                      AppTokens.space16,
                    ),
                    child: AppAdSlot(),
                  ),
                  if (state != null && day != null)
                    DecoratedBox(
                      decoration: BoxDecoration(
                        border: Border.symmetric(
                          horizontal: BorderSide(color: colors.outline),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(
                              AppTokens.pagePadding,
                              10,
                              AppTokens.pagePadding,
                              4,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    l10n.goalDayTitle(
                                      DateFormat.MMMd(locale)
                                          .format(state.selected),
                                    ),
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(
                                          fontSize: AppType.bodyL,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                ),
                                link(
                                  day.items.isEmpty
                                      ? '${l10n.goalSettings} ›'
                                      : '${l10n.goalDoneCount(day.doneCount, day.items.length)} · ${l10n.goalSettings} ›',
                                  openGoals,
                                  bold: true,
                                ),
                              ],
                            ),
                          ),
                          if (day.items.isEmpty)
                            Padding(
                              padding: const EdgeInsets.all(
                                AppTokens.pagePadding,
                              ),
                              child: Text(
                                l10n.goalNone,
                                style: theme.textTheme.bodySmall,
                              ),
                            ),
                          for (final item in day.items) ...[
                            Container(height: 1, color: colors.outlineVariant),
                            GoalProgressRow(
                              item: item,
                              onToggle: item.goal.isAuto
                                  ? null
                                  : (checked) => model.toggleCheck(
                                      item.goal,
                                      checked: checked,
                                    ),
                            ),
                          ],
                          Container(height: 1, color: colors.outlineVariant),
                          GoalAddRow(
                            label: l10n.goalAddForDay,
                            onTap: () async {
                              final title = await showGoalTitleSheet(
                                context,
                                hint: l10n.goalAddHintDay,
                              );
                              if (title != null) await model.addDayGoal(title);
                            },
                          ),
                        ],
                      ),
                    ),
                  const Padding(
                    padding: EdgeInsets.fromLTRB(
                      AppTokens.pagePadding,
                      AppTokens.sectionGap,
                      AppTokens.pagePadding,
                      0,
                    ),
                    child: AppAdSlot(),
                  ),
                  const SizedBox(height: AppTokens.sectionGap),
                  Container(height: 8, color: colors.surfaceContainer),
                  const SizedBox(height: AppTokens.pagePadding),
                  heading(
                    l10n.recordTranslations,
                    note: total == null || total == 0
                        ? null
                        : l10n.recordTotal(total),
                    trailing: link(
                      '${l10n.homeRecentSeeAll} ›',
                      () => context.push(AppRoutes.translations),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const _RecentTranslations(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 번역 기록 미리보기 (최근 5개).
class _RecentTranslations extends ConsumerWidget {
  const _RecentTranslations();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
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
      children: [for (final e in entries.take(5)) HistoryCard(entry: e)],
    );
  }
}
