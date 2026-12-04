import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:translation_poc_app/app/router.dart';
import 'package:translation_poc_app/app/theme/app_theme.dart';
import 'package:translation_poc_app/core/ui/ui.dart';
import 'package:translation_poc_app/features/vocabulary/domain/entities/vocabulary.dart';
import 'package:translation_poc_app/l10n/app_localizations.dart';

import '../../fakes.dart';

const _screen = Size(412, 915);

void main() {
  Future<void> open(
    WidgetTester tester,
    String location, {
    List<Wordbook> books = const [],
  }) async {
    tester.view.physicalSize = _screen;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: fakeNativeOverrides(
          vocabulary: FakeVocabularyRepository(books: books),
        ),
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
  }

  /// 아이콘 · 문구 덩어리의 가운데가 [top]~[bottom] 영역의 가운데에 있다.
  void expectCentered(WidgetTester tester, double top, double bottom) {
    final content = tester.getRect(
      find.descendant(
        of: find.byType(AppEmptyState),
        matching: find.byType(Column),
      ),
    );
    expect(content.center.dx, closeTo(_screen.width / 2, 1));
    expect(content.center.dy, closeTo((top + bottom) / 2, 1));
    expect(
      tester.getCenter(find.byType(IconBadge)).dx,
      closeTo(_screen.width / 2, 1),
    );
  }

  for (final (name, location) in [
    ('전체 단어', AppRoutes.allWords),
    ('기본 제공 단어장', AppRoutes.builtInWordbooks),
  ]) {
    testWidgets('$name의 빈 상태는 상단 바 아래 남은 영역의 정가운데', (tester) async {
      await open(tester, location);
      expectCentered(
        tester,
        tester.getBottomLeft(find.byType(AppHeader)).dy,
        _screen.height,
      );
    });
  }

  testWidgets('빈 단어장 상세는 "단어 0" 띠와 아래 단추 사이의 정가운데', (tester) async {
    await open(
      tester,
      AppRoutes.wordbookPath(1),
      books: [
        Wordbook(
          id: 1,
          name: '영어',
          wordCount: 0,
          memorizedCount: 0,
          createdAt: DateTime(2026, 10, 1),
        ),
      ],
    );
    expectCentered(
      tester,
      tester.getBottomLeft(find.byType(AppSectionBand)).dy,
      tester.getBottomLeft(find.byType(CustomScrollView)).dy,
    );
  });

  testWidgets('자리가 모자라면 스크롤되고 넘치지 않는다', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: SizedBox(
          height: 40,
          child: AppCentered(child: SizedBox(width: 10, height: 200)),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });
}
