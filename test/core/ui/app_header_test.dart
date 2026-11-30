import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:translation_poc_app/app/theme/app_theme.dart';
import 'package:translation_poc_app/core/ui/ui.dart';

void main() {
  testWidgets('오른쪽 글자 버튼은 잘리지 않고 제목은 왼쪽 정렬, 바 높이는 64', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: AppHeader(
            title: '번역 기록',
            showBack: false,
            trailing: AppButton.text(label: '전체 삭제', onPressed: () {}),
          ),
        ),
      ),
    );

    final button = tester.getSize(find.byType(AppButton));
    expect(button.width, greaterThan(56));
    // 글자가 말줄임 없이 그려진다.
    final paragraph = tester.renderObject<RenderParagraph>(find.text('전체 삭제'));
    expect(paragraph.didExceedMaxLines, isFalse);

    // 새 시안 `.abar`: 뒤로가기가 없으면 제목은 화면 여백(20)에서 시작한다.
    expect(tester.getTopLeft(find.text('번역 기록')).dx, closeTo(20, 0.5));
    expect(tester.getSize(find.byType(AppHeader)).height, 64);
  });
}
