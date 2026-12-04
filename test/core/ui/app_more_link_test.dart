import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:translation_poc_app/app/theme/app_theme.dart';
import 'package:translation_poc_app/core/ui/ui.dart';

void main() {
  Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(body: child),
    ),
  );

  testWidgets('구역 링크는 14 크기의 › 아이콘을 붙이고 누를 수 있다', (tester) async {
    var tapped = 0;
    await pump(
      tester,
      SectionLabel('기본 제공', actionLabel: '전체 보기', onAction: () => tapped++),
    );

    expect(tester.widget<Icon>(find.byIcon(LucideIcons.chevronRight)).size, 14);
    await tester.tap(find.text('전체 보기'));
    await tester.pumpAndSettle();
    expect(tapped, 1);
  });

  testWidgets('이동이 아닌 동작은 › 없이 쓴다', (tester) async {
    await pump(
      tester,
      const SectionLabel('최근 검색', actionLabel: '전체 삭제', chevron: false),
    );

    expect(find.byIcon(LucideIcons.chevronRight), findsNothing);
  });
}
