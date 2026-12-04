import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:translation_poc_app/app/router.dart';
import 'package:translation_poc_app/app/theme/app_theme.dart';
import 'package:translation_poc_app/features/vocabulary/domain/entities/vocabulary.dart';
import 'package:translation_poc_app/features/vocabulary/domain/usecases/vocabulary_usecases.dart';
import 'package:translation_poc_app/l10n/app_localizations.dart';

import '../../fakes.dart';

VocabularyWord _word(int id, String word, String meaning) => VocabularyWord(
  id: id,
  wordbookId: 1,
  word: word,
  meaning: meaning,
  sourceLanguage: 'en',
  targetLanguage: 'ko',
  memorized: false,
  savedAt: DateTime(2026, 10, 1),
);

Wordbook _book() => Wordbook(
  id: 1,
  name: '영어',
  wordCount: 0,
  memorizedCount: 0,
  createdAt: DateTime(2026, 10, 1),
);

FakeVocabularyRepository _repo(List<VocabularyWord> words) =>
    FakeVocabularyRepository(books: [_book()], words: words);

void main() {
  final day = DateTime(2026, 10, 7);

  test('같은 날에는 같은 단어 3개, skip을 올리면 다음 단어들', () async {
    final useCase = GetWordsOfTheDay(
      _repo([for (var i = 1; i <= 6; i++) _word(i, 'w$i', 'm$i')]),
    );
    List<int> ids(List<VocabularyWord> words) => [for (final w in words) w.id];

    final first = await useCase(GetWordsOfTheDayParams(day));
    final again = await useCase(GetWordsOfTheDayParams(day));
    final next = await useCase(GetWordsOfTheDayParams(day, skip: 1));

    expect(first, hasLength(3));
    expect(ids(again), ids(first));
    expect(ids(next).toSet().intersection(ids(first).toSet()), isEmpty);
  });

  test('단어가 없으면 비고, 하나면 하나만', () async {
    expect(
      await GetWordsOfTheDay(_repo([]))(GetWordsOfTheDayParams(day)),
      isEmpty,
    );
    expect(
      await GetWordsOfTheDay(_repo([_word(1, 'a', 'A')]))(
        GetWordsOfTheDayParams(day),
      ),
      hasLength(1),
    );
  });

  Future<void> pumpHome(
    WidgetTester tester,
    FakeVocabularyRepository repo, {
    FakeSpeechRepository? speech,
  }) async {
    tester.view.physicalSize = const Size(1080, 4800);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: fakeNativeOverrides(vocabulary: repo, speech: speech),
        child: MaterialApp.router(
          theme: AppTheme.light,
          locale: const Locale('ko'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: createRouter(initialLocation: AppRoutes.home),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('홈의 오늘의 단어는 옆으로 넘기고 발음 버튼이 그 단어를 읽는다', (tester) async {
    final speech = FakeSpeechRepository();
    await pumpHome(
      tester,
      _repo([_word(1, 'apple', '사과'), _word(2, 'pear', '배')]),
      speech: speech,
    );
    expect(find.text('오늘의 단어'), findsOneWidget);
    expect(find.byTooltip('다른 단어'), findsOneWidget);

    await tester.tap(find.byTooltip('발음 듣기'));
    await tester.drag(find.byType(PageView).last, const Offset(-400, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('발음 듣기'));
    await tester.pumpAndSettle();

    expect(speech.spoken, hasLength(2));
    expect(speech.spoken[0].$1, isNot(speech.spoken[1].$1));
  });

  testWidgets('저장한 단어가 없으면 카드가 없다', (tester) async {
    await pumpHome(tester, _repo([]));
    expect(find.text('오늘의 단어'), findsNothing);
  });
}
