import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:translation_poc_app/app/theme/app_theme.dart';
import 'package:translation_poc_app/core/ui/ui.dart';

void main() {
  testWidgets('입력칸은 기기 기본 키보드를 그대로 쓴다: 언어를 정하지 않고 자동 수정만 끈다', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    Future<TextField> pump({required bool obscure}) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: AppTextField(
              controller: controller,
              hint: '',
              obscure: obscure,
            ),
          ),
        ),
      );
      return tester.widget<TextField>(find.byType(TextField));
    }

    final plain = await pump(obscure: false);
    // 추천을 끄면 Android에서 "보이는 비밀번호" 키보드(영문)가 된다.
    expect(plain.enableSuggestions, isTrue);
    expect(plain.autocorrect, isFalse);
    expect(plain.keyboardType, TextInputType.text);
    expect(plain.inputFormatters, isNull);
    expect(plain.hintLocales, isNull);

    final secret = await pump(obscure: true);
    expect(secret.enableSuggestions, isFalse);
  });
}
