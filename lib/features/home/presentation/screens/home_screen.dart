import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../../app/router.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/l10n/labels.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../history/domain/entities/history_entry.dart';
import '../../../history/presentation/view_models/history_view_model.dart';
import '../../../history/presentation/widgets/history_card.dart';
import '../../../history/presentation/widgets/history_detail_sheet.dart';
import '../../../models/presentation/view_models/language_models_view_model.dart';
import '../../../permission/presentation/view_models/permission_view_model.dart';
import '../../../settings/presentation/view_models/capture_settings_view_model.dart';
import '../../../study_goal/presentation/view_models/study_record_view_model.dart';
import '../../../study_log/domain/entities/study_streak.dart';
import '../../../study_log/presentation/view_models/study_streak_view_model.dart';
import '../../../vocabulary/domain/entities/vocabulary.dart';
import '../../../vocabulary/presentation/view_models/wordbooks_view_model.dart';
import '../../../vocabulary/presentation/view_models/wrong_words_view_model.dart';
import '../../../vocabulary/presentation/widgets/word_of_the_day_card.dart';
import '../../../../app/theme/app_type.dart';

/// 홈 (S-03, 새 시안 "홈").
/// 맨 위 학습 기록(연속 일수 · 외운 비율 링 · 주간 칸) → 오늘의 단어 → 파스텔 바로가기 4칸 → 최근 기록.
/// 번역 시작/중지는 하단 탭바 가운데 "번역" 버튼에서 한다 (AppShell).
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  // 설정 앱에서 권한을 끄고 돌아오는 경우까지 맞추려고 앞으로 올 때마다 다시 확인한다.
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () => ref.read(permissionViewModelProvider.notifier).refresh(),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // 학습하면 단어장 통계가 바뀌므로, 그때 연속 일수도 다시 읽는다.
    ref.listen(
      wordbooksViewModelProvider,
      (_, _) => ref.read(studyStreakViewModelProvider.notifier).refresh(),
    );
    final models =
        ref.watch(languageModelsViewModelProvider).value ??
        const LanguageModelsState();
    final capture =
        ref.watch(captureSettingsViewModelProvider).value ??
        const CaptureSettings();

    final books = ref.watch(wordbooksViewModelProvider).value;
    final bookCount = books?.length ?? 0;
    final wordCount = books?.fold<int>(0, (sum, b) => sum + b.wordCount) ?? 0;
    final memorizedCount =
        books?.fold<int>(0, (sum, b) => sum + b.memorizedCount) ?? 0;
    final top = books == null || books.isEmpty
        ? null
        : (books.toList()
                ..sort((a, b) => b.memorizedCount.compareTo(a.memorizedCount)))
              .first;

    const side = EdgeInsets.symmetric(horizontal: AppTokens.pagePadding);
    final goals = ref.watch(todayGoalsProvider).value;
    final wrong = ref.watch(recentWrongWordsProvider).value ?? const [];

    return AppPage(
      title: l10n.navHome,
      withBottomNav: true,
      padding: EdgeInsets.zero,
      children: [
        _StudyRecord(
          streak:
              ref.watch(studyStreakViewModelProvider).value ??
              StudyStreak.empty,
          words: wordCount,
          memorized: memorizedCount,
          topBook: top != null && top.memorizedCount > 0 ? top : null,
          empty: bookCount == 0,
          onOpen: () => context.go(AppRoutes.vocabulary),
        ),
        const SizedBox(height: AppTokens.space16),
        const Padding(padding: side, child: WordOfTheDayCard()),
        Padding(
          padding: side,
          child: _ShortcutGrid(
            tiles: [
              _Shortcut(
                pastel: AppPastel.peach,
                title: l10n.homeStudyStart,
                subtitle: l10n.homeLearnModes,
                onTap: () => context.push(AppRoutes.learning),
              ),
              _Shortcut(
                pastel: AppPastel.butter,
                title: l10n.goalSettingsTitle,
                subtitle: goals == null || goals.items.isEmpty
                    ? l10n.homeGoalNone
                    : l10n.homeGoalToday(goals.doneCount, goals.items.length),
                progress: goals?.ratio,
                onTap: () async {
                  await context.push(
                    goals == null || goals.items.isEmpty
                        ? AppRoutes.goals
                        : AppRoutes.history,
                  );
                  ref.invalidate(todayGoalsProvider);
                },
              ),
              _Shortcut(
                pastel: AppPastel.mint,
                title: l10n.homeCaptureMode,
                subtitle: l10n.captureModeName(capture.mode),
                onTap: () => context.go(AppRoutes.settings),
              ),
              _Shortcut(
                pastel: AppPastel.lilac,
                title: l10n.homeLanguagesTile,
                subtitle: l10n.homeModelsReady(models.installed.length),
                onTap: () => context.push(AppRoutes.languages),
              ),
            ],
          ),
        ),
        if (wrong.isNotEmpty) ...[
          const SizedBox(height: AppTokens.space24),
          Padding(
            padding: side,
            child: SectionTitle(
              l10n.homeWrongWords,
              action: AppButton.text(
                label: '${l10n.homeReview} ›',
                onPressed: () => context.push(AppRoutes.learning),
              ),
            ),
          ),
          _WrongWords(words: wrong),
        ],
        const SizedBox(height: AppTokens.space24),
        Padding(
          padding: side,
          child: SectionTitle(
            l10n.homeRecent,
            action: AppButton.text(
              label: l10n.homeRecentSeeAll,
              onPressed: () => context.push(AppRoutes.translations),
            ),
          ),
        ),
        const SizedBox(height: AppTokens.space8),
        const _RecentSection(),
      ],
    );
  }
}

/// 학습 기록 구역 (화면 끝까지 닿고 아래 구분선): 연속 일수 + 외운 비율 링 + 주간 칸.
/// 순위는 다른 사람과의 비교가 아니라(서버 없음, D-072) 내 단어장끼리 외운 단어 수 비교.
class _StudyRecord extends StatelessWidget {
  const _StudyRecord({
    required this.streak,
    required this.words,
    required this.memorized,
    required this.topBook,
    required this.empty,
    required this.onOpen,
  });

  final StudyStreak streak;
  final int words;
  final int memorized;
  final Wordbook? topBook;
  final bool empty;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final ratio = words == 0 ? 0.0 : memorized / words;

    final streakHint = streak.studiedToday
        ? l10n.homeStreakDone
        : streak.current > 0
        ? l10n.homeStreakKeep
        : l10n.homeStreakStart;

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.outlineVariant)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppTokens.pagePadding,
          AppTokens.space8,
          AppTokens.pagePadding,
          AppTokens.space16,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.homeStudyRecord,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                AppButton.text(
                  label: '${l10n.vocabTitle} ›',
                  onPressed: onOpen,
                ),
              ],
            ),
            if (empty)
              Padding(
                padding: const EdgeInsets.only(top: AppTokens.space8),
                child: Text(
                  l10n.homeStudyEmpty,
                  style: theme.textTheme.bodySmall,
                ),
              )
            else ...[
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: '${streak.current}',
                                style: theme.textTheme.displaySmall?.copyWith(
                                  fontSize: AppType.hero,
                                  height: 1,
                                  fontWeight: FontWeight.w700,
                                  color: colors.onPrimaryContainer,
                                ),
                              ),
                              TextSpan(
                                text: ' ${l10n.homeStreakUnit}',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppTokens.space4),
                        Text(streakHint, style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ),
                  AppProgressRing(
                    value: ratio,
                    label: '${(ratio * 100).round()}%',
                  ),
                ],
              ),
              const SizedBox(height: AppTokens.space12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.homeMemorizedRatio(memorized, words),
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                  if (topBook != null)
                    Flexible(
                      child: Text(
                        l10n.homeTopBook(topBook!.name),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppTokens.space12),
              _WeekCells(streak: streak),
            ],
          ],
        ),
      ),
    );
  }
}

/// 주간 칸: 한 번에 한 주(7칸), 옆으로 넘기면 이전 주(8주 전까지). 칸이 반쯤 잘리지 않게 주 단위로 멈춘다.
/// 공부한 날은 민트 면, 오늘은 경고색 테두리 + 불꽃 + "오늘".
class _WeekCells extends StatelessWidget {
  const _WeekCells({required this.streak});

  final StudyStreak streak;

  static const double _height = 58;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final tokens = context.tokens;
    final mint = tokens.pastel(AppPastel.mint);
    final locale = Localizations.localeOf(context).languageCode;
    final now = DateTime.now();

    Widget cell(int back) {
      final date = DateTime(now.year, now.month, now.day - back);
      final done = streak.studiedBack(back);
      final isToday = back == 0;
      final fg = isToday
          ? tokens.warn
          : done
          ? mint.text
          : colors.onSurfaceVariant;
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3),
          child: Container(
            height: _height,
            decoration: BoxDecoration(
              gradient: done && !isToday ? mint.surface : null,
              color: isToday
                  ? (done ? tokens.warnBg : colors.surface)
                  : done
                  ? null
                  : colors.surface,
              borderRadius: BorderRadius.circular(AppTokens.radiusButton),
              border: Border.all(
                width: 1.5,
                color: isToday
                    ? tokens.warn
                    : done
                    ? mint.text.withValues(alpha: 0.55)
                    : colors.primary.withValues(alpha: 0.25),
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  DateFormat.E(locale).format(date),
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontSize: AppType.micro,
                    color: fg,
                  ),
                ),
                if (isToday) ...[
                  Icon(
                    Symbols.local_fire_department_rounded,
                    size: 18,
                    fill: done ? 1 : 0,
                    color: fg,
                  ),
                  Text(
                    l10n.homeToday,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontSize: AppType.micro,
                      height: 1,
                      fontWeight: FontWeight.w700,
                      color: fg,
                    ),
                  ),
                ] else
                  Text(
                    '${date.day}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontSize: AppType.title,
                      fontWeight: FontWeight.w700,
                      color: fg,
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    }

    return SizedBox(
      height: _height,
      child: PageView.builder(
        reverse: true,
        itemCount: 8,
        itemBuilder: (_, week) => Row(
          children: [for (var i = 0; i < 7; i++) cell(week * 7 + (6 - i))],
        ),
      ),
    );
  }
}

class _Shortcut {
  const _Shortcut({
    required this.pastel,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.progress,
  });

  final AppPastel pastel;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  /// 있으면 아래에 가는 진행 막대 (학습 목표 타일).
  final double? progress;
}

/// 최근 틀린 단어 가로 카드 (새 시안 "모르는 단어"): 장미 배지 "n번 틀림" + 단어 · 발음 · 뜻.
class _WrongWords extends StatelessWidget {
  const _WrongWords({required this.words});

  final List<WrongWord> words;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return SizedBox(
      height: 160,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(
          AppTokens.pagePadding,
          AppTokens.space12,
          AppTokens.pagePadding,
          20,
        ),
        itemCount: words.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppTokens.space12),
        itemBuilder: (context, i) {
          final w = words[i];
          return SizedBox(
            width: 216,
            child: AppCard.elevated(
              onTap: () => context.push(AppRoutes.wordPath(w.id)),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: colors.errorContainer,
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: Text(
                      l10n.homeWrongCount(w.wrongCount),
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontSize: AppType.micro,
                        fontWeight: FontWeight.w700,
                        color: colors.onErrorContainer,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    w.word,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (w.pronunciation != null)
                    Text(
                      w.pronunciation!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: AppType.micro,
                      ),
                    ),
                  const Spacer(),
                  Text(
                    w.meaning ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// 파스텔 바로가기 2×2 (모서리 16, 높이 96, 제목 위 · 보조 글자 아래).
class _ShortcutGrid extends StatelessWidget {
  const _ShortcutGrid({required this.tiles});

  final List<_Shortcut> tiles;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget tile(_Shortcut s) {
      final style = context.tokens.pastel(s.pastel);
      return Expanded(
        child: AppPastelCard(
          pastel: s.pastel,
          onTap: s.onTap,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          child: SizedBox(
            height: 62,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppTokens.space4),
                Text(
                  s.subtitle,
                  maxLines: s.progress == null ? 2 : 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(color: style.text),
                ),
                if (s.progress != null) ...[
                  const Spacer(),
                  AppProgressBar(value: s.progress, height: 5),
                ],
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        for (var r = 0; r < tiles.length; r += 2) ...[
          if (r > 0) const SizedBox(height: AppTokens.space12),
          Row(
            children: [
              tile(tiles[r]),
              const SizedBox(width: AppTokens.space12),
              if (r + 1 < tiles.length) tile(tiles[r + 1]) else const Spacer(),
            ],
          ),
        ],
      ],
    );
  }
}

/// 최근 기록: 화면 끝까지 닿는 흰 묶음, 행마다 번역문 한 줄 + 언어 방향 + 시간.
class _RecentSection extends ConsumerStatefulWidget {
  const _RecentSection();

  @override
  ConsumerState<_RecentSection> createState() => _RecentSectionState();
}

class _RecentSectionState extends ConsumerState<_RecentSection>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // 번역은 다른 앱 위에서 이루어지므로, 앱으로 돌아올 때 새 기록을 다시 읽는다.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.invalidate(recentHistoryProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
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

    String when(DateTime t) {
      final now = DateTime.now();
      final sameDay =
          t.year == now.year && t.month == now.month && t.day == now.day;
      return sameDay
          ? DateFormat.Hm(locale.toString()).format(t)
          : DateFormat.MMMd(locale.toString()).format(t);
    }

    return AppTileGroup(
      children: [
        for (final entry in entries.take(3))
          Pressable(
            onTap: () => HistoryDetailSheet.show(context, entry),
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
                          entry.translated,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontSize: AppType.title,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${historyLanguageName(entry.sourceLanguage, locale.languageCode)} → '
                          '${historyLanguageName(entry.targetLanguage, locale.languageCode)}',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppTokens.space12),
                  Text(
                    when(entry.translatedAt),
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
