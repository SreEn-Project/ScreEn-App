import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:translation_poc_app/app/router.dart';
import 'package:translation_poc_app/app/theme/app_theme.dart';
import 'package:translation_poc_app/features/vocabulary/domain/entities/vocabulary.dart';
import 'package:translation_poc_app/l10n/app_localizations.dart';

import '../../fakes.dart';

final _book = Wordbook(
  id: 1,
  name: '여행 회화',
  wordCount: 0,
  memorizedCount: 0,
  createdAt: DateTime(2026, 10, 1),
);

VocabularyWord _word(int id, String word, String meaning) => VocabularyWord(
  id: id,
  wordbookId: 1,
  word: word,
  meaning: meaning,
  sourceLanguage: 'en',
  targetLanguage: 'ko',
  memorized: false,
  savedAt: DateTime(2026, 10, 6),
  wordbookIds: const [1],
);

void main() {
  testWidgets('검색 결과를 단어장 · 단어 묶음으로 보여 주고 최근 검색을 남기고 지운다', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: fakeNativeOverrides(
          vocabulary: FakeVocabularyRepository(
            books: [_book],
            words: [_word(1, 'travel', '여행하다'), _word(2, 'apple', '사과')],
          ),
        ),
        child: MaterialApp.router(
          theme: AppTheme.light,
          locale: const Locale('ko'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: createRouter(initialLocation: AppRoutes.wordSearch),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('최근 검색어가 없어요'), findsOneWidget);
    expect(find.text('전체'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'tra');
    await tester.pumpAndSettle();
    expect(find.text('단어 1'), findsOneWidget);
    expect(find.text('travel', findRichText: true), findsOneWidget);
    expect(find.text('apple', findRichText: true), findsNothing);

    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();
    expect(find.text('tra'), findsOneWidget);

    await tester.tap(find.text('전체 삭제'));
    await tester.pumpAndSettle();
    expect(find.text('최근 검색어가 없어요'), findsOneWidget);
  });
}
