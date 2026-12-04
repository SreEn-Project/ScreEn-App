import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../app/theme/app_type.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../settings/presentation/view_models/data_view_model.dart';
import '../../domain/entities/history_entry.dart';
import '../view_models/history_view_model.dart';
import '../widgets/history_card.dart';

/// 번역 기록 전체 (FL-13, 시안 "HistoryAll"): 날짜별 접는 묶음. 상단 바에 저장 멈춤 · 전체 삭제.
/// 한 줄은 옆으로 밀어서 지운다.
class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  /// 사용자가 눌러 접힘 상태를 바꾼 날. 처음에는 최근 이틀만 펼친다.
  final _flipped = <DateTime>{};

  Future<void> _clear() async {
    final l10n = AppLocalizations.of(context);
    final ok = await showAppConfirm(
      context,
      title: l10n.historyClearTitle,
      message: l10n.historyClearBody,
      confirmLabel: l10n.historyClearAll,
      cancelLabel: l10n.vocabCancel,
      destructive: true,
    );
    if (!ok || !mounted) return;
    await ref.read(historyViewModelProvider.notifier).clear();
    ref
      ..invalidate(recentHistoryProvider)
      ..invalidate(historyCountProvider);
  }

  void _delete(int id) {
    ref.read(historyViewModelProvider.notifier).delete(id);
    ref
      ..invalidate(recentHistoryProvider)
      ..invalidate(historyCountProvider);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final locale = Localizations.localeOf(context).toString();
    final state = ref.watch(historyViewModelProvider).value;
    final saving = ref.watch(saveHistoryViewModelProvider).value ?? true;
    final entries = state?.entries ?? const <HistoryEntry>[];

    final days = <DateTime, List<HistoryEntry>>{};
    for (final e in entries) {
      final at = e.translatedAt;
      (days[DateTime(at.year, at.month, at.day)] ??= []).add(e);
    }
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    String dayTitle(DateTime day) {
      final date = DateFormat.MMMd(locale).format(day);
      if (day == today) return l10n.historyDayToday(date);
      if (day == yesterday) return l10n.historyDayYesterday(date);
      return date;
    }

    final sections = <Widget>[];
    for (final (i, MapEntry(key: day, value: list)) in days.entries.indexed) {
      final open = (i < 2) != _flipped.contains(day);
      sections.add(
        Padding(
          padding: EdgeInsets.only(top: i == 0 ? 0 : AppTokens.space16),
          child: Pressable(
            onTap: () => setState(() {
              if (!_flipped.remove(day)) _flipped.add(day);
            }),
            scale: 1,
            child: Container(
              height: 56,
              padding: const EdgeInsets.symmetric(
                horizontal: AppTokens.pagePadding,
              ),
              decoration: BoxDecoration(
                color: colors.surfaceContainer,
                border: Border.symmetric(
                  horizontal: BorderSide(color: colors.outline),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      dayTitle(day),
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontSize: AppType.body,
                        fontWeight: FontWeight.w700,
                        color: colors.primary,
                      ),
                    ),
                  ),
                  Text(
                    '${list.length}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontSize: AppType.body,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    open ? LucideIcons.chevronDown : LucideIcons.chevronRight,
                    size: 16,
                    color: colors.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      if (open) {
        sections.add(
          AppTileGroup(
            children: [
              for (final e in list)
                Dismissible(
                  key: ValueKey(e.id),
                  direction: DismissDirection.endToStart,
                  onDismissed: (_) => _delete(e.id),
                  background: ColoredBox(
                    color: colors.errorContainer,
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: Padding(
                        padding: const EdgeInsets.only(
                          right: AppTokens.pagePadding,
                        ),
                        child: Icon(
                          LucideIcons.trash2,
                          size: 20,
                          color: colors.error,
                          semanticLabel: l10n.historyDelete,
                        ),
                      ),
                    ),
                  ),
                  child: ColoredBox(
                    color: colors.surface,
                    child: HistoryCard(entry: e),
                  ),
                ),
            ],
          ),
        );
      }
    }

    return Scaffold(
      body: SafeArea(
        child: AppHeaderColumn(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppHeader(
              title: l10n.historyTitle,
              count: entries.isEmpty ? null : entries.length,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppIconButton(
                    icon: saving ? LucideIcons.pause : LucideIcons.play,
                    tooltip: saving
                        ? l10n.historyPauseSave
                        : l10n.historyResumeSave,
                    plain: true,
                    size: 44,
                    iconSize: 20,
                    onPressed: () => ref
                        .read(saveHistoryViewModelProvider.notifier)
                        .setEnabled(!saving),
                  ),
                  AppIconButton(
                    icon: LucideIcons.trash2,
                    tooltip: l10n.historyClearAll,
                    plain: true,
                    size: 44,
                    iconSize: 20,
                    onPressed: entries.isEmpty ? null : _clear,
                  ),
                ],
              ),
            ),
            Expanded(
              child: entries.isEmpty
                  ? AppCentered(
                      child: state == null
                          ? const SizedBox.shrink()
                          : AppEmptyState(
                              icon: Symbols.history_rounded,
                              title: l10n.homeRecentEmpty,
                            ),
                    )
                  : ListView(
                      padding: const EdgeInsets.only(bottom: AppTokens.space24),
                      children: sections,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
