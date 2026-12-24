import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:translation_poc_app/app/router.dart';
import 'package:translation_poc_app/app/theme/app_theme.dart';
import 'package:translation_poc_app/core/ui/ui.dart';
import 'package:translation_poc_app/features/vocabulary/domain/entities/built_in_wordbook.dart';
import 'package:translation_poc_app/features/vocabulary/domain/entities/vocabulary.dart';
import 'package:translation_poc_app/features/vocabulary/domain/usecases/vocabulary_usecases.dart';
import 'package:translation_poc_app/features/vocabulary/presentation/widgets/word_card.dart';
import 'package:translation_poc_app/l10n/app_localizations.dart';

import '../../fakes.dart';

const _toeic = BuiltInWordbook(
  id: 'en-toeic',
  language: 'en',
  wordCount: 1231,
  sizeBytes: 119825,
);

Wordbook _book(int id, String name, {String? builtInId}) => Wordbook(
  id: id,
  name: name,
  wordCount: 0,
  memorizedCount: 0,
  createdAt: DateTime(2026, 12, id),
  builtInId: builtInId,
);

VocabularyWord _word(int id, int bookId) => VocabularyWord(
  id: id,
  wordbookId: bookId,
  word: 'word$id',
  meaning: '뜻$id',
  sourceLanguage: 'en',
  targetLanguage: 'ko',
  memorized: false,
  savedAt: DateTime(2026, 12, 1),
);

void main() {
  Future<FakeBuiltInWordbookRepository> pump(
    WidgetTester tester, {
    List<Wordbook> books = const [],
    List<VocabularyWord> words = const [],
    String location = AppRoutes.vocabulary,
    List<BuiltInWordbook> catalog = const [_toeic],
  }) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    final vocabulary = FakeVocabularyRepository(books: books, words: words);
    final builtIn = FakeBuiltInWordbookRepository(
      books: catalog,
      vocabulary: vocabulary,
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: fakeNativeOverrides(
          vocabulary: vocabulary,
          builtIn: builtIn,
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
    return builtIn;
  }

  testWidgets('받기를 누르면 받는 중을 거쳐 외움 수가 보이고, 내 단어장에는 넣지 않는다', (tester) async {
    final builtIn = await pump(tester);
    builtIn.gate = Completer<void>();
    expect(find.text('토익 영어'), findsOneWidget);

    await tester.tap(find.text('받기'));
    await tester.pump();
    expect(find.text('받는 중'), findsOneWidget);
    // 받는 중에 다시 눌러도 한 번만 받는다.
    await tester.tap(find.text('토익 영어'));
    await tester.pump();

    builtIn.gate!.complete();
    await tester.pumpAndSettle();
    expect(builtIn.downloads, ['en-toeic']);
    expect(find.text('외움 0 / 0'), findsOneWidget);
    expect(find.text('받기'), findsNothing);
    // 내 단어장은 여전히 비어 있다.
    expect(find.text('아직 단어장이 없어요'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('전체 보기는 언어별로 묶고 이름을 보인다', (tester) async {
    await pump(
      tester,
      location: AppRoutes.builtInWordbooks,
      catalog: const [
        _toeic,
        BuiltInWordbook(
          id: 'ja-n5n4',
          language: 'ja',
          wordCount: 1299,
          sizeBytes: 1,
        ),
        BuiltInWordbook(
          id: 'es-daily',
          language: 'es',
          wordCount: 970,
          sizeBytes: 1,
        ),
      ],
    );

    expect(find.text('일상 스페인어'), findsOneWidget);
    double y(String text) => tester.getTopLeft(find.text(text)).dy;
    expect(y('영어'), lessThan(y('토익 영어')));
    expect(y('토익 영어'), lessThan(y('일본어')));
    expect(y('일본어'), lessThan(y('JLPT N5 · N4')));
  });

  testWidgets('인터넷이 안 되면 안내하고 다시 받을 수 있다', (tester) async {
    final builtIn = await pump(tester);
    builtIn.result = BuiltInDownloadResult.network;

    await tester.tap(find.text('받기'));
    await tester.pumpAndSettle();

    expect(find.textContaining('인터넷 연결을 확인해'), findsOneWidget);
    expect(find.text('받기'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('받은 단어장은 보이는 줄만 그리고 단어 추가 버튼이 없다', (tester) async {
    await pump(
      tester,
      books: [_book(7, '토익 영어', builtInId: 'en-toeic')],
      words: [for (var i = 1; i <= 2000; i++) _word(i, 7)],
      location: AppRoutes.wordbookPath(7),
    );

    expect(find.byType(WordCard).evaluate().length, lessThan(40));
    expect(find.byType(AppTileSliver), findsOneWidget);
    expect(find.text('단어 추가'), findsNothing);
    expect(find.text('외움 0 / 2000'), findsNothing);
  });

  test('전체 단어에는 직접 담은 단어만, 학습 결과용으로는 모두 나온다', () async {
    final repository = FakeVocabularyRepository(
      books: [
        _book(1, '영어'),
        _book(7, '토익 영어', builtInId: 'en-toeic'),
      ],
      words: [_word(1, 1), _word(2, 7)],
    );
    final all = GetAllWords(repository);

    expect((await all(const GetAllWordsParams())).map((w) => w.id), [1]);
    expect(
      (await all(const GetAllWordsParams(includeBuiltIn: true)))
          .map((w) => w.id)
          .toSet(),
      {1, 2},
    );
  });

  test('오늘의 단어는 직접 담은 단어를 먼저, 없으면 기본 제공에서 고른다', () async {
    final builtIn = _book(7, '토익 영어', builtInId: 'en-toeic');
    final params = GetWordsOfTheDayParams(DateTime(2026, 12, 24));

    final mixed = await GetWordsOfTheDay(
      FakeVocabularyRepository(
        books: [_book(1, '영어'), builtIn],
        words: [_word(1, 1), _word(2, 7)],
      ),
    )(params);
    expect(mixed.map((w) => w.id), [1]);

    final onlyBuiltIn = await GetWordsOfTheDay(
      FakeVocabularyRepository(books: [builtIn], words: [_word(2, 7)]),
    )(params);
    expect(onlyBuiltIn.map((w) => w.id), [2]);
  });
}
