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
import '../widgets/week_strip.dart';
import '../../../../app/theme/app_type.dart';

/// 홈 (S-03, 새 시안 "홈").
/// 빈 상단 바 → 학습 기록(연속 일수 · 외운 비율 링 · 주간 칸) → 광고 자리 → 오늘의 단어 → 파스텔 바로가기
/// 4칸 → 광고 자리 → 모르는 단어 → 최근 기록.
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
    final wordCount = books?.fold<int>(0, (sum, b) => sum + b.wordCount) ?? 0;
    final memorizedCount =
        books?.fold<int>(0, (sum, b) => sum + b.memorizedCount) ?? 0;
    final top = books == null || books.isEmpty
        ? null
        : (books.toList()
                ..sort((a, b) => b.memorizedCount.compareTo(a.memorizedCount)))
              .first;

    const side = EdgeInsets.symmetric(horizontal: AppTokens.pagePadding);
    const gap = SizedBox(height: AppTokens.space16);
    final goals = ref.watch(todayGoalsProvider).value;
    final wrong = ref.watch(recentWrongWordsProvider).value ?? const [];

    Future<void> openThenRefresh(String path) async {
      await context.push(path);
      ref.invalidate(todayGoalsProvider);
      ref.invalidate(recentGoalRatiosProvider);
    }

    return AppPage(
      header: const AppHeader.blank(),
      withBottomNav: true,
      padding: EdgeInsets.zero,
      topPadding: 28,
      children: [
        _StudyRecord(
          streak:
              ref.watch(studyStreakViewModelProvider).value ??
              StudyStreak.empty,
          ratios:
              ref.watch(recentGoalRatiosProvider(homeWeeks)).value ?? const {},
          words: wordCount,
          memorized: memorizedCount,
          topBook: top != null && top.memorizedCount > 0 ? top : null,
          onOpen: () => context.go(AppRoutes.vocabulary),
        ),
        gap,
        const Padding(padding: side, child: AppAdSlot()),
        gap,
        const Padding(padding: side, child: WordOfTheDayCard()),
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.space12),
          child: _ShortcutGrid(
            tiles: [
              _Shortcut(
                pastel: AppPastel.peach,
                title: l10n.homeStudyStart,
                subtitle: l10n.homeLearnModes,
                onTap: () => openThenRefresh(AppRoutes.learning),
              ),
              _Shortcut(
                pastel: AppPastel.butter,
                title: l10n.goalSettingsTitle,
                subtitle: goals == null || goals.items.isEmpty
                    ? l10n.homeGoalNone
                    : l10n.homeGoalToday(goals.doneCount, goals.items.length),
                emphasis: goals == null || goals.items.isEmpty
                    ? null
                    : '${goals.doneCount} / ${goals.items.length}',
                segments: [for (final g in goals?.items ?? const []) g.ratio],
                onTap: () => openThenRefresh(
                  goals == null || goals.items.isEmpty
                      ? AppRoutes.goals
                      : AppRoutes.history,
                ),
              ),
              _Shortcut(
                pastel: AppPastel.mint,
                title: l10n.homeCaptureMode,
                subtitle: l10n.captureModeName(capture.mode),
                onTap: () => context.push(AppRoutes.translateSettings),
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
        gap,
        const Padding(padding: side, child: AppAdSlot()),
        const SizedBox(height: AppTokens.space24),
        Padding(
          padding: side,
          child: SectionLabel(
            l10n.homeWrongWords,
            actionLabel: '${l10n.homeReview} ›',
            onAction: () => openThenRefresh(
              wrong.isEmpty
                  ? AppRoutes.learning
                  : '${AppRoutes.learning}?book=${WordbookSelection.wrongBookId}',
            ),
          ),
        ),
        if (wrong.isEmpty)
          AppEmptyState(
            icon: Symbols.task_alt_rounded,
            title: l10n.homeWrongEmpty,
          )
        else
          _WrongWords(words: wrong),
        Padding(
          padding: side,
          child: SectionLabel(
            l10n.homeRecent,
            actionLabel: l10n.homeRecentSeeAll,
            onAction: () => context.push(AppRoutes.translations),
          ),
        ),
        const SizedBox(height: AppTokens.space4),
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
    required this.ratios,
    required this.words,
    required this.memorized,
    required this.topBook,
    required this.onOpen,
  });

  final StudyStreak streak;
  final Map<DateTime, double?> ratios;
  final int words;
  final int memorized;
  final Wordbook? topBook;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final ratio = words == 0 ? 0.0 : memorized / words;
    const side = EdgeInsets.symmetric(horizontal: AppTokens.pagePadding);
    const gap = SizedBox(height: AppTokens.space12);
    final sub = theme.textTheme.bodySmall?.copyWith(fontSize: AppType.caption);

    final streakHint = streak.studiedToday
        ? l10n.homeStreakDone
        : streak.current > 0
        ? l10n.homeStreakKeep
        : l10n.homeStreakStart;

    // "외운 단어 128 / 460"에서 외운 수만 진하게.
    final summary = l10n.homeMemorizedRatio(memorized, words);
    final at = summary.indexOf('$memorized');

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.outlineVariant)),
      ),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: side,
              child: SectionLabel(
                l10n.homeStudyRecord,
                actionLabel: '${l10n.vocabTitle} ›',
                onAction: onOpen,
              ),
            ),
            const SizedBox(height: AppTokens.space8),
            Padding(
              padding: side,
              child: Row(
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
                                  height: 1.1,
                                  fontWeight: FontWeight.w700,
                                  color: colors.onPrimaryContainer,
                                ),
                              ),
                              TextSpan(
                                text: ' ${l10n.homeStreakUnit}',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontSize: AppType.titleL,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(streakHint, style: sub),
                      ],
                    ),
                  ),
                  AppProgressRing(
                    value: ratio,
                    label: '${(ratio * 100).round()}%',
                  ),
                ],
              ),
            ),
            gap,
            Padding(
              padding: side,
              child: Row(
                children: [
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        children: [
                          if (at < 0)
                            TextSpan(text: summary)
                          else ...[
                            TextSpan(text: summary.substring(0, at)),
                            TextSpan(
                              text: '$memorized',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: colors.onSurface,
                              ),
                            ),
                            TextSpan(
                              text: summary.substring(at + '$memorized'.length),
                            ),
                          ],
                        ],
                      ),
                      style: sub,
                    ),
                  ),
                  if (topBook != null)
                    Flexible(
                      child: Text(
                        l10n.homeTopBook(topBook!.name),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: sub,
                      ),
                    ),
                ],
              ),
            ),
            gap,
            WeekStrip(streak: streak, ratios: ratios),
          ],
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
    this.emphasis,
    this.segments = const [],
  });

  final AppPastel pastel;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  /// [subtitle] 안에서 진하게 보일 부분 (학습 목표 "1 / 2").
  final String? emphasis;

  /// 목표별 달성률. 있으면 타일 아래에 칸을 나눈 막대를 그린다.
  final List<double> segments;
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
    final scale = MediaQuery.textScalerOf(context).scale(1);
    return SizedBox(
      height: 128 * (scale > 1 ? scale : 1) + 32,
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
                        fontSize: AppType.tiny,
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
                      fontSize: AppType.tile,
                      height: 1.25,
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
                      fontSize: AppType.bodyL,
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

/// 파스텔 바로가기 2×2 (시안: 모서리 20 · 높이 96 · 제목 위 18 · 보조 글자 12 회색).
class _ShortcutGrid extends StatelessWidget {
  const _ShortcutGrid({required this.tiles});

  final List<_Shortcut> tiles;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final scale = MediaQuery.textScalerOf(context).scale(1);
    Widget tile(_Shortcut s) {
      final style = context.tokens.pastel(s.pastel);
      final at = s.emphasis == null ? -1 : s.subtitle.indexOf(s.emphasis!);
      return Expanded(
        child: AppPastelCard(
          pastel: s.pastel,
          radius: AppTokens.radiusL,
          onTap: s.onTap,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          child: SizedBox(
            height: 64 * (scale > 1 ? scale : 1),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontSize: AppType.tile,
                    height: 1.3,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppTokens.space4),
                Text.rich(
                  TextSpan(
                    children: [
                      if (at < 0)
                        TextSpan(text: s.subtitle)
                      else ...[
                        TextSpan(text: s.subtitle.substring(0, at)),
                        TextSpan(
                          text: s.emphasis,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: colors.onSurface,
                          ),
                        ),
                        TextSpan(
                          text: s.subtitle.substring(at + s.emphasis!.length),
                        ),
                      ],
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontSize: AppType.caption,
                    color: style.sub,
                  ),
                ),
                if (s.segments.isNotEmpty) ...[
                  const Spacer(),
                  _Segments(ratios: s.segments),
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

/// 목표마다 한 칸 (시안 `.gseg`): 달성률만큼 초록으로 채운다.
class _Segments extends StatelessWidget {
  const _Segments({required this.ratios});

  final List<double> ratios;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      children: [
        for (var i = 0; i < ratios.length; i++) ...[
          if (i > 0) const SizedBox(width: AppTokens.space4),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: ColoredBox(
                color: colors.surface.withValues(alpha: 0.85),
                child: SizedBox(
                  height: 6,
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: ratios[i].clamp(0, 1),
                    child: ColoredBox(
                      color: colors.primary.withValues(alpha: 0.6),
                    ),
                  ),
                ),
              ),
            ),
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
                            fontSize: AppType.bodyL,
                            fontWeight: FontWeight.w600,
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
