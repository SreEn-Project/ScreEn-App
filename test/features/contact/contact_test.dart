import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:translation_poc_app/app/router.dart';
import 'package:translation_poc_app/app/theme/app_theme.dart';
import 'package:translation_poc_app/core/ui/ui.dart';
import 'package:translation_poc_app/features/contact/di.dart';
import 'package:translation_poc_app/features/contact/domain/entities/inquiry.dart';
import 'package:translation_poc_app/features/contact/domain/repositories/contact_repository.dart';
import 'package:translation_poc_app/l10n/app_localizations.dart';

import '../../fakes.dart';

class _FakeContact implements ContactRepository {
  InquiryMail? sent;
  bool hasMailApp = true;
  List<String> picked = ['/cache/contact/screenshot1.png'];

  final asked = <int>[];

  @override
  Future<List<String>> pickScreenshots(int max) async {
    asked.add(max);
    return picked;
  }

  @override
  Future<bool> compose(InquiryMail mail) async {
    sent = mail;
    return hasMailApp;
  }
}

void main() {
  Future<void> open(WidgetTester tester, _FakeContact contact) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...fakeNativeOverrides(),
          contactRepositoryProvider.overrideWithValue(contact),
        ],
        child: MaterialApp.router(
          theme: AppTheme.light,
          locale: const Locale('ko'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: createRouter(initialLocation: AppRoutes.settings),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('문의하기'), 300);
    await tester.tap(find.text('문의하기'));
    await tester.pumpAndSettle();
  }

  testWidgets('설정에서 문의하기를 열어 종류 · 내용 · 스크린샷을 채워 메일로 넘긴다', (tester) async {
    final contact = _FakeContact();
    await open(tester, contact);

    // 내용이 비면 보내지 않는다.
    await tester.tap(find.text('메일로 보내기'));
    await tester.pumpAndSettle();
    expect(contact.sent, isNull);

    await tester.tap(find.text('기능 제안'));
    await tester.enterText(find.byType(TextField), '  단어장 공유가 있으면 좋겠어요  ');
    await tester.pumpAndSettle();
    await tester.tap(find.text('스크린샷'));
    await tester.pumpAndSettle();
    expect(find.text('1/3'), findsOneWidget);

    await tester.tap(find.text('메일로 보내기'));
    await tester.pumpAndSettle();
    expect(contactEmail, isNotEmpty);
    expect(contact.sent!.recipient, contactEmail);
    expect(contact.sent!.subject, '[ScreEn] 기능 제안');
    expect(contact.sent!.body, '단어장 공유가 있으면 좋겠어요');
    expect(contact.sent!.includeDeviceInfo, isTrue);
    expect(contact.sent!.screenshots, hasLength(1));
  });

  testWidgets('붙인 스크린샷은 타일로 보이고, 남은 자리만큼 더하고 하나씩 뺀다', (tester) async {
    final contact = _FakeContact();
    await open(tester, contact);
    expect(find.byType(AppImageStrip), findsNothing);

    await tester.tap(find.text('스크린샷'));
    await tester.pumpAndSettle();
    expect(find.byType(Image), findsOneWidget);

    contact.picked = ['/cache/contact/b.png', '/cache/contact/c.png'];
    await tester.tap(find.bySemanticsLabel('추가'));
    await tester.pumpAndSettle();
    expect(contact.asked, [3, 2]);
    expect(find.byType(Image), findsNWidgets(3));
    expect(find.text('3/3'), findsOneWidget);
    // 가득 차면 + 타일이 없고, 줄을 눌러도 더 고르지 않는다.
    expect(find.bySemanticsLabel('추가'), findsNothing);
    await tester.tap(find.text('스크린샷'));
    await tester.pumpAndSettle();
    expect(contact.asked, [3, 2]);

    await tester.tap(find.bySemanticsLabel('스크린샷 빼기').first);
    await tester.pumpAndSettle();
    expect(find.byType(Image), findsNWidgets(2));
    expect(find.text('2/3'), findsOneWidget);
  });

  testWidgets('메일 앱이 없으면 알려 주고 받는 주소를 복사할 수 있다', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    final contact = _FakeContact()..hasMailApp = false;
    await open(tester, contact);

    await tester.enterText(find.byType(TextField), '안 돼요');
    await tester.pumpAndSettle();
    await tester.tap(find.text('메일로 보내기'));
    await tester.pump();
    expect(find.text('메일 앱을 찾지 못했어요.'), findsOneWidget);
    await tester.tap(find.text('주소 복사'));
    await tester.pump();
    expect(copied, contactEmail);
    await tester.pump(const Duration(seconds: 5));
  });
}
