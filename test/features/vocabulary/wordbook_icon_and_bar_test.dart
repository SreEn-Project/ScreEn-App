import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:translation_poc_app/app/router.dart';
import 'package:translation_poc_app/app/theme/app_theme.dart';
import 'package:translation_poc_app/core/ui/ui.dart';
import 'package:translation_poc_app/features/vocabulary/domain/entities/vocabulary.dart';
import 'package:translation_poc_app/l10n/app_localizations.dart';

import '../../fakes.dart';

Wordbook _book({String? icon}) => Wordbook(
  id: 1,
  name: '영어',
  wordCount: 0,
  memorizedCount: 0,
  createdAt: DateTime(2026, 10, 1),
  icon: icon,
);

void main() {
  Future<FakeVocabularyRepository> pump(
    WidgetTester tester,
    String location, {
    List<Wordbook> books = const [],
  }) async {
    tester.view.physicalSize = const Size(412, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repository = FakeVocabularyRepository(books: [...books]);
    await tester.pumpWidget(
      ProviderScope(
        overrides: fakeNativeOverrides(vocabulary: repository),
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

  Finder iconCell(String key) => find.bySemanticsLabel(key);

  Future<void> tapCell(WidgetTester tester, String key) async {
    await tester.ensureVisible(iconCell(key));
    await tester.tap(iconCell(key));
    await tester.pumpAndSettle();
  }

  testWidgets('새 단어장은 아이콘을 고르지 않고 만들 수 있다', (tester) async {
    final repository = await pump(tester, AppRoutes.wordbookNew);

    await tester.enterText(find.byType(TextField).first, '독일어');
    await tester.pumpAndSettle();
    await tester.tap(find.text('만들기'));
    await tester.pumpAndSettle();

    expect(repository.books.single.name, '독일어');
    expect(repository.books.single.icon, isNull);
  });

  testWidgets('고른 아이콘을 다시 누르면 해제되어 비어 있게 저장된다', (tester) async {
    final repository = await pump(
      tester,
      AppRoutes.wordbookEditPath(1),
      books: [_book(icon: 'travel')],
    );

    await tapCell(tester, 'travel');
    await tester.tap(find.text('저장'));
    await tester.pumpAndSettle();

    expect(repository.books.single.icon, isNull);
  });

  testWidgets('저장된 아이콘은 손대지 않으면 그대로다', (tester) async {
    final repository = await pump(
      tester,
      AppRoutes.wordbookEditPath(1),
      books: [_book(icon: 'travel')],
    );

    await tester.tap(find.text('저장'));
    await tester.pumpAndSettle();

    expect(repository.books.single.icon, 'travel');
  });

  testWidgets('단어장 상세의 두 단추는 하단 고정 바에 20 여백으로 있다', (tester) async {
    await pump(tester, AppRoutes.wordbookPath(1), books: [_book()]);

    final bar = find.byType(AppBottomBar);
    expect(bar, findsOneWidget);
    final buttons = find.descendant(of: bar, matching: find.byType(AppButton));
    expect(buttons, findsNWidgets(2));
    expect(tester.getTopLeft(buttons.first).dx, 20);
    expect(tester.getTopRight(buttons.last).dx, 412 - 20);
    expect(tester.getBottomLeft(bar).dy, 900);
    // 단어가 없으면 테스트 보기는 눌리지 않는다.
    expect(tester.widget<AppButton>(buttons.last).onPressed, isNull);
  });
}
