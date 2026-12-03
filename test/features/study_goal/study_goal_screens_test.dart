import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:translation_poc_app/app/router.dart';
import 'package:translation_poc_app/app/theme/app_theme.dart';
import 'package:translation_poc_app/core/ui/ui.dart';
import 'package:translation_poc_app/features/study_goal/domain/entities/study_goal.dart';
import 'package:translation_poc_app/l10n/app_localizations.dart';

import '../../fakes.dart';

void main() {
  Future<FakeStudyGoalRepository> pump(
    WidgetTester tester,
    String location, {
    FakeStudyGoalRepository? study,
  }) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    final repository = study ?? FakeStudyGoalRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: fakeNativeOverrides(study: repository),
        child: MaterialApp.router(
          theme: AppTheme.light,
          locale: const Locale('ko'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: createRouter(initialLocation: location),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return repository;
  }

  testWidgets('목표 설정에서 학습 횟수를 켜고 매일 목표를 더한다', (tester) async {
    final repo = await pump(tester, AppRoutes.goals);

    // 학습 횟수 스위치 (세 번째 자동 목표).
    await tester.ensureVisible(find.byType(AppSwitch).at(2));
    await tester.tap(find.byType(AppSwitch).at(2));
    await tester.pumpAndSettle();
    expect(
      repo.goals.where((g) => g.kind == GoalKind.sessions && g.enabled),
      hasLength(1),
    );

    await tester.scrollUntilVisible(
      find.text('매일 목표 추가'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('매일 목표 추가'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '예문 5개 읽기');
    await tester.tap(find.text('추가'));
    await tester.pumpAndSettle();
    expect(find.text('예문 5개 읽기'), findsOneWidget);
  });

  testWidgets('기록 탭: 오늘 목표를 체크하면 달성 수가 오른다', (tester) async {
    final study = FakeStudyGoalRepository();
    await study.addCustomGoal('단어 10개 복습');
    await pump(tester, AppRoutes.history, study: study);

    expect(find.textContaining('0/1 달성'), findsOneWidget);
    await tester.tap(find.text('단어 10개 복습'));
    await tester.pumpAndSettle();
    expect(find.textContaining('1/1 달성'), findsOneWidget);
    expect(find.text('오늘 목표 100% 달성'), findsOneWidget);
  });
}
