import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:translation_poc_app/app/app.dart';
import 'package:translation_poc_app/features/home/presentation/screens/home_screen.dart';
import 'package:translation_poc_app/features/onboarding/presentation/screens/onboarding_goal_screen.dart';
import 'package:translation_poc_app/features/permission/presentation/screens/permission_screen.dart';

import 'fakes.dart';

void main() {
  testWidgets('첫 실행: 온보딩 → 권한 안내 → 홈', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(overrides: fakeNativeOverrides(), child: const App()),
    );
    await tester.pumpAndSettle();

    // 온보딩: 건너뛰기 → 언어 선택 페이지 → 다음
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.byType(PermissionScreen), findsOneWidget);

    // 다른 앱 위에 표시 · 알림을 차례로 허용하고 다음으로.
    await tester.tap(find.text('Allow').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Allow'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    // 학습 목표 단계: 추천 값으로 시작한다.
    expect(find.byType(OnboardingGoalScreen), findsOneWidget);
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
  });
}
