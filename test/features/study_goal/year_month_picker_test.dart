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

  Finder inWheel(String wheel, String label) => find.descendant(
    of: find.byKey(ValueKey(wheel)),
    matching: find.text(label),
  );

  Future<void> choose(WidgetTester tester, String wheel, String label) async {
    await tester.tap(inWheel(wheel, label));
    await tester.pumpAndSettle();
  }

  Future<void> confirm(WidgetTester tester) async {
    await tester.tap(find.text('확인'));
    await tester.pumpAndSettle();
  }

  /// 월 휠을 [steps]칸 뒤로(음수면 앞으로) 굴린다. 처음 20은 끌기 시작에 쓰인다.
  Future<void> roll(WidgetTester tester, int steps) async {
    await tester.drag(
      find.byKey(const ValueKey('monthWheel')),
      Offset(0, -(44.0 * steps + 20 * steps.sign)),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('제목을 누르면 연·월 휠이 열리고, 지난해의 달을 골라 확인하면 그만큼 옮긴다', (tester) async {
    final moved = await pump(tester);
    expect(find.text('연 · 월 고르기'), findsOneWidget);

    await choose(tester, 'yearWheel', '${now.year - 1}년');
    // 가운데에서 두 칸 안의 달만 화면에 있다.
    final month = now.month > 2 ? now.month - 2 : now.month + 2;
    await choose(tester, 'monthWheel', '$month월');
    await confirm(tester);

    expect(moved, [-12 + month - now.month]);
    expect(find.text('연 · 월 고르기'), findsNothing);
  });

  testWidgets('월 휠을 굴려 고른다', (tester) async {
    final moved = await pump(tester);
    await choose(tester, 'yearWheel', '${now.year - 1}년');

    final steps = now.month > 6 ? -3 : 3;
    await roll(tester, steps);
    await confirm(tester);

    expect(moved, [-12 + steps]);
  });

  testWidgets('취소하면 옮기지 않는다', (tester) async {
    final moved = await pump(tester);
    await choose(tester, 'yearWheel', '${now.year - 1}년');

    await tester.tap(find.text('취소'));
    await tester.pumpAndSettle();

    expect(moved, isEmpty);
  });

  testWidgets('다음 해는 휠에 없고, 미래 달에서 멈추면 이번 달로 돌아온다', (tester) async {
    final moved = await pump(tester);
    expect(inWheel('yearWheel', '${now.year + 1}년'), findsNothing);

    await roll(tester, 2);
    if (now.month < 12) {
      expect(find.text('${now.month}월'), findsWidgets);
    }
    await confirm(tester);

    expect(moved, isEmpty);
  });

  testWidgets('해를 바꿔 못 고르는 달이 되면 가까운 달로 맞춘다', (tester) async {
    final moved = await pump(tester);
    await choose(tester, 'yearWheel', '${now.year - 1}년');
    final later = now.month < 11 ? now.month + 2 : now.month;
    await choose(tester, 'monthWheel', '$later월');
    await choose(tester, 'yearWheel', '${now.year}년');
    await confirm(tester);

    expect(moved, isEmpty);
  });
}
