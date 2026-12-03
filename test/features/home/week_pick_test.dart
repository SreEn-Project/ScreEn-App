import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:translation_poc_app/app/theme/app_theme.dart';
import 'package:translation_poc_app/core/ui/ui.dart';
import 'package:translation_poc_app/features/home/presentation/widgets/week_strip.dart';
import 'package:translation_poc_app/features/study_goal/presentation/widgets/goal_widgets.dart';
import 'package:translation_poc_app/features/study_log/domain/entities/study_streak.dart';
import 'package:translation_poc_app/l10n/app_localizations.dart';

void main() {
  setUpAll(() => initializeDateFormatting('ko'));

  testWidgets('주 고르기는 기록 탭의 달력을 쓰고, 날짜를 누르면 그 주로 넘어간다', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light,
          locale: const Locale('ko'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(
            body: WeekStrip(streak: StudyStreak.empty, ratios: {}),
          ),
        ),
      ),
    );
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final monday = DateTime(
      today.year,
      today.month,
      today.day - today.weekday + 1,
    );
    final target = DateTime(today.year, today.month, today.day - 7);
    final format = DateFormat.MMMd('ko');
    String range(DateTime from) =>
        '${format.format(from)} – ${format.format(DateTime(from.year, from.month, from.day + 6))}';

    await tester.tap(find.text(range(monday)));
    await tester.pumpAndSettle();
    expect(find.byType(GoalCalendar), findsOneWidget);

    if (target.month != today.month) {
      await tester.tap(
        find.byWidgetPredicate(
          (w) => w is Pressable && w.semanticLabel == '이전 달',
        ),
      );
      await tester.pumpAndSettle();
    }
    await tester.tap(
      find.byWidgetPredicate(
        (w) => w is Pressable && w.semanticLabel == format.format(target),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(GoalCalendar), findsNothing);
    expect(
      find.text(range(DateTime(monday.year, monday.month, monday.day - 7))),
      findsOneWidget,
    );
  });
}
