import 'dart:async';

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

  /// 빌드에 보낼 곳이 없는 것이 기본이다.
  OnlineSendResult online = OnlineSendResult.unavailable;
  Inquiry? uploaded;
  Completer<void>? hold;

  @override
  Future<bool> canSendOnline() async => online != OnlineSendResult.unavailable;

  @override
  Future<OnlineSendResult> sendOnline(Inquiry inquiry) async {
    uploaded = inquiry;
    await hold?.future;
    return online;
  }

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
    await tester.enterText(
      find.byType(TextField).first,
      '  단어장 공유가 있으면 좋겠어요  ',
    );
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
    await tester.ensureVisible(find.bySemanticsLabel('추가'));
    await tester.pumpAndSettle();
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

    await tester.ensureVisible(find.bySemanticsLabel('스크린샷 빼기').first);
    await tester.pumpAndSettle();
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

    await tester.enterText(find.byType(TextField).first, '안 돼요');
    await tester.pumpAndSettle();
    await tester.tap(find.text('메일로 보내기'));
    await tester.pump();
    expect(find.text('메일 앱을 찾지 못했어요.'), findsOneWidget);
    await tester.tap(find.text('주소 복사'));
    await tester.pump();
    expect(copied, contactEmail);
    await tester.pump(const Duration(seconds: 5));
  });

  Future<void> write(
    WidgetTester tester,
    String message, [
    String? reply,
  ]) async {
    await tester.enterText(find.byType(TextField).first, message);
    if (reply != null) {
      await tester.enterText(find.byType(TextField).last, reply);
    }
    await tester.pumpAndSettle();
  }

  testWidgets('보낼 곳이 있으면 앱에서 바로 보내고 설정으로 돌아간다', (tester) async {
    final contact = _FakeContact()..online = OnlineSendResult.sent;
    await open(tester, contact);
    expect(find.textContaining('Google Apps Script'), findsOneWidget);

    await write(tester, '  잘 안 돼요  ', ' me@example.com ');
    await tester.tap(find.text('보내기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(contact.uploaded!.message, '잘 안 돼요');
    expect(contact.uploaded!.replyTo, 'me@example.com');
    expect(contact.uploaded!.subject, '[ScreEn] 오류 신고');
    expect(contact.sent, isNull);
    expect(find.text('문의를 보냈어요.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text('보내기'), findsNothing);
  });

  testWidgets('바로 보내지 못하면 메일 앱으로 넘기고 답장 이메일은 본문에 적는다', (tester) async {
    final contact = _FakeContact()..online = OnlineSendResult.failed;
    await open(tester, contact);

    await write(tester, '안 돼요', 'me@example.com');
    await tester.tap(find.text('보내기'));
    await tester.pump();

    expect(contact.sent!.recipient, contactEmail);
    expect(contact.sent!.body, '안 돼요\n\n답장 받을 이메일: me@example.com');
    expect(find.text('전송에 실패해 메일 앱을 열었어요.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('하루 횟수를 넘으면 알리고, 고르면 메일 앱을 연다', (tester) async {
    final contact = _FakeContact()..online = OnlineSendResult.limited;
    await open(tester, contact);

    await write(tester, '또 보내요');
    await tester.tap(find.text('보내기'));
    await tester.pump();
    expect(find.text('오늘 보낼 수 있는 횟수를 넘었어요.'), findsOneWidget);
    expect(contact.sent, isNull);

    await tester.tap(find.text('메일 앱'));
    await tester.pump();
    expect(contact.sent!.body, '또 보내요');
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('답장 이메일이 잘못되면 보내지 않는다', (tester) async {
    final contact = _FakeContact()..online = OnlineSendResult.sent;
    await open(tester, contact);

    await write(tester, '안녕하세요', 'me@');
    expect(find.text('메일 주소를 확인해 주세요.'), findsOneWidget);
    await tester.tap(find.text('보내기'));
    await tester.pumpAndSettle();
    expect(contact.uploaded, isNull);
  });

  testWidgets('보내기가 1초를 넘으면 로딩을 보이고 다시 누를 수 없다', (tester) async {
    final contact = _FakeContact()
      ..online = OnlineSendResult.sent
      ..hold = Completer<void>();
    await open(tester, contact);

    await write(tester, '느려요');
    await tester.tap(find.text('보내기'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('보내는 중…'), findsNothing);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('보내는 중…'), findsOneWidget);
    final first = contact.uploaded;
    await tester.tap(find.text('보내기'), warnIfMissed: false);
    await tester.pump();
    expect(contact.uploaded, same(first));

    contact.hold!.complete();
    await tester.pump();
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });
}
