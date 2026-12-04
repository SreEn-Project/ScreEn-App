import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:translation_poc_app/app/theme/app_theme.dart';
import 'package:translation_poc_app/features/study_goal/presentation/widgets/goal_widgets.dart';
import 'package:translation_poc_app/l10n/app_localizations.dart';

void main() {
  final now = DateTime.now();
  final thisMonth = DateTime(now.year, now.month);

  Future<List<int>> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(412, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final moved = <int>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('ko'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: GoalCalendar(
            month: thisMonth,
            selected: thisMonth,
            ratios: const {},
            dayGoalDates: const {},
            onSelect: (_) {},
            onMoveMonth: moved.add,
            recordedMonths: (_) async => {1},
          ),
        ),
      ),
    );
    await tester.tap(find.text('${now.year}년 ${now.month}월'));
    await tester.pumpAndSettle();
    return moved;
  }

  testWidgets('제목을 누르면 연·월 창이 열리고, 지난해의 달을 골라 확인하면 그만큼 옮긴다', (tester) async {
    final moved = await pump(tester);
    expect(find.text('연 · 월 고르기'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('이전 해'));
    await tester.pumpAndSettle();
    expect(find.text('${now.year - 1}년'), findsOneWidget);
    await tester.tap(find.text('3월'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('확인'));
    await tester.pumpAndSettle();

    expect(moved, [-12 + 3 - now.month]);
    expect(find.text('연 · 월 고르기'), findsNothing);
  });

  testWidgets('취소하면 옮기지 않는다', (tester) async {
    final moved = await pump(tester);

    await tester.tap(find.text('1월'));
    await tester.tap(find.text('취소'));
    await tester.pumpAndSettle();

    expect(moved, isEmpty);
  });

  testWidgets('미래 달과 다음 해는 고를 수 없다', (tester) async {
    final moved = await pump(tester);

    if (now.month < 12) {
      await tester.tap(find.text('12월'));
    }
    await tester.tap(find.bySemanticsLabel('다음 해'));
    await tester.pumpAndSettle();
    expect(find.text('${now.year}년'), findsOneWidget);
    await tester.tap(find.text('확인'));
    await tester.pumpAndSettle();

    expect(moved, isEmpty);
  });
}
