import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:translation_poc_app/app/router.dart';
import 'package:translation_poc_app/app/theme/app_theme.dart';
import 'package:translation_poc_app/core/ui/ui.dart';
import 'package:translation_poc_app/features/history/domain/entities/history_entry.dart';
import 'package:translation_poc_app/features/history/presentation/widgets/history_detail_sheet.dart';
import 'package:translation_poc_app/features/vocabulary/domain/entities/vocabulary.dart';
import 'package:translation_poc_app/features/vocabulary/presentation/screens/my_wordbooks_screen.dart';
import 'package:translation_poc_app/features/vocabulary/presentation/screens/word_edit_screen.dart';
import 'package:translation_poc_app/features/vocabulary/presentation/widgets/word_edit_sheet.dart';
import 'package:translation_poc_app/l10n/app_localizations.dart';

import '../../fakes.dart';

final _book = Wordbook(
  id: 1,
  name: '영어',
  wordCount: 0,
  memorizedCount: 0,
  createdAt: DateTime(2026, 10, 1),
);

void main() {
  Future<FakeVocabularyRepository> pump(
    WidgetTester tester, {
    required Widget Function() home,
    List<Wordbook> books = const [],
  }) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    final repository = FakeVocabularyRepository(books: books);
    await tester.pumpWidget(
      ProviderScope(
        overrides: fakeNativeOverrides(vocabulary: repository),
        child: MaterialApp(
          theme: AppTheme.light,
          locale: const Locale('ko'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: home(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return repository;
  }

  testWidgets('단어장 상세의 + 로 단어를 직접 추가한다', (tester) async {
    final repository = FakeVocabularyRepository(books: [_book]);
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: fakeNativeOverrides(vocabulary: repository),
        child: MaterialApp.router(
          theme: AppTheme.light,
          locale: const Locale('ko'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: createRouter(
            initialLocation: AppRoutes.wordbookPath(1),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('단어 추가'));
    await tester.pumpAndSettle();
    final fields = find.descendant(
      of: find.byType(WordEditSheet),
      matching: find.byType(TextField),
    );
    // 처음엔 단어 · 뜻만 보이고 발음 등은 + 칩을 눌러야 나타난다.
    expect(fields, findsNWidgets(2));
    expect(find.widgetWithText(AppAddChip, '발음'), findsOneWidget);
    await tester.enterText(fields.at(0), 'apple');
    await tester.enterText(fields.at(1), '사과');
    await tester.tap(find.widgetWithText(AppAddChip, '발음'));
    await tester.pumpAndSettle();
    expect(fields, findsNWidgets(3));
    // 펼친 항목은 칩에서 빠지고 입력칸 위에 이름 줄(+ ×)이 생긴다.
    expect(find.widgetWithText(AppAddChip, '발음'), findsNothing);
    expect(find.byTooltip('빼기'), findsOneWidget);
    await tester.enterText(fields.at(1), '/ˈæp.əl/');
    // 추가한 항목은 ×로 비우고 접어 추가하기 전으로 돌릴 수 있다.
    await tester.tap(find.byTooltip('빼기'));
    await tester.pumpAndSettle();
    expect(fields, findsNWidgets(2));
    expect(find.widgetWithText(AppAddChip, '발음'), findsOneWidget);
    await tester.tap(find.widgetWithText(AppAddChip, '발음'));
    await tester.pumpAndSettle();
    await tester.enterText(fields.at(1), '/ˈæp.əl/');
    await tester.pump();
    // 뜻 칸은 맨 아래 묶음에 있다.
    expect(
      tester.getTopLeft(fields.at(1)).dy,
      lessThan(tester.getTopLeft(fields.at(2)).dy),
    );
    expect(
      tester.getTopLeft(find.text('저장할 단어장')).dy,
      lessThan(tester.getTopLeft(fields.at(2)).dy),
    );
    await tester.tap(find.text('저장').last);
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('‘영어’에 저장했어요'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    final saved = repository.savedWords.single;
    expect(saved.word, 'apple');
    expect(saved.meaning, '사과');
    expect(saved.pronunciation, '/ˈæp.əl/');
    expect(saved.wordbookId, 1);
    // 목록에도 바로 나타난다.
    expect(find.text('apple'), findsOneWidget);
  });

  testWidgets('단어나 뜻이 비면 저장 버튼이 눌리지 않는다', (tester) async {
    final repository = FakeVocabularyRepository(books: [_book]);
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: fakeNativeOverrides(vocabulary: repository),
        child: MaterialApp.router(
          theme: AppTheme.light,
          locale: const Locale('ko'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: createRouter(
            initialLocation: AppRoutes.wordbookPath(1),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('단어 추가'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find
          .descendant(
            of: find.byType(WordEditSheet),
            matching: find.byType(TextField),
          )
          .first,
      'apple',
    );
    await tester.pump();
    await tester.tap(find.text('저장').last);
    await tester.pumpAndSettle();

    expect(repository.savedWords, isEmpty);
  });

  testWidgets('기록 상세에서 고른 글로 단어 편집 시트가 채워진다', (tester) async {
    final entry = HistoryEntry(
      id: 1,
      original: 'An apple a day',
      translated: '하루 한 개의 사과',
      sourceLanguage: 'en',
      targetLanguage: 'ko',
      translatedAt: DateTime(2026, 10, 6, 9, 30),
    );
    final repository = await pump(
      tester,
      books: [_book],
      home: () => Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => HistoryDetailSheet.show(context, entry),
            child: const Text('열기'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('열기'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('단어장에 추가'));
    await tester.pumpAndSettle();

    // 고른 글이 없으면 단어 · 뜻은 비어 있고 짧은 원문이 예문으로 들어간다.
    expect(find.text('기록에서 단어 추가'), findsOneWidget);
    expect(find.text('An apple a day'), findsWidgets);
    await tester.enterText(
      find
          .descendant(
            of: find.byType(WordEditSheet),
            matching: find.byType(TextField),
          )
          .first,
      'apple',
    );
    await tester.enterText(find.byType(TextField).at(1), '사과');
    await tester.pump();
    await tester.tap(find.text('저장').last);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    final saved = repository.savedWords.single;
    expect(saved.sentence, 'An apple a day');
    expect(saved.sourceLanguage, 'en');
    expect(saved.targetLanguage, 'ko');
  });

  testWidgets('저장할 단어장은 내 단어장 목록에서 골라 바꾼다', (tester) async {
    final second = Wordbook(
      id: 2,
      name: '일본어',
      wordCount: 0,
      memorizedCount: 0,
      createdAt: DateTime(2026, 10, 2),
    );
    final repository = FakeVocabularyRepository(books: [_book, second]);
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: fakeNativeOverrides(vocabulary: repository),
        child: MaterialApp.router(
          theme: AppTheme.light,
          locale: const Locale('ko'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: createRouter(
            initialLocation: AppRoutes.wordbookPath(1),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('단어 추가'));
    await tester.pumpAndSettle();
    final fields = find.descendant(
      of: find.byType(WordEditSheet),
      matching: find.byType(TextField),
    );
    await tester.enterText(fields.at(0), 'りんご');
    await tester.enterText(fields.at(1), '사과');
    await tester.pump();

    // 단어장 칸을 눌러 내 단어장 목록에서 다른 단어장을 고른다.
    await tester.tap(find.text('영어').last);
    await tester.pumpAndSettle();
    expect(find.byType(MyWordbooksScreen), findsOneWidget);
    expect(find.text('새 단어장'), findsOneWidget);
    await tester.tap(find.text('일본어').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('저장').last);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(repository.savedWords.single.wordbookId, 2);
  });

  testWidgets('단어 상세에서 수정하면 내용은 바뀌고 정답률은 유지된다', (tester) async {
    final repository = FakeVocabularyRepository(
      books: [_book],
      words: [
        VocabularyWord(
          id: 7,
          wordbookId: 1,
          word: 'aple',
          meaning: '사과',
          sourceLanguage: 'en',
          targetLanguage: 'ko',
          memorized: true,
          savedAt: DateTime(2026, 10, 1),
          correctCount: 3,
          attemptCount: 4,
        ),
        VocabularyWord(
          id: 8,
          wordbookId: 1,
          word: 'banana',
          meaning: '바나나',
          sourceLanguage: 'en',
          targetLanguage: 'ko',
          memorized: false,
          savedAt: DateTime(2026, 10, 2),
        ),
      ],
    );
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: fakeNativeOverrides(vocabulary: repository),
        child: MaterialApp.router(
          theme: AppTheme.light,
          locale: const Locale('ko'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: createRouter(initialLocation: AppRoutes.wordPath(7)),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('단어 수정'));
    await tester.pumpAndSettle();
    // 수정 화면: 단어 · 발음 · 품사 · 뜻(예문은 추가해야 나타난다), 들어 있는 단어장.
    final fields = find.descendant(
      of: find.byType(WordEditScreen),
      matching: find.byType(TextField),
    );
    expect(fields, findsNWidgets(4));
    expect(find.widgetWithText(AppAddChip, '예문 추가'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'aple'), findsOneWidget);
    expect(find.text('단어장 추가'), findsOneWidget);

    // 다른 단어와 겹치면 저장하지 못한다.
    await tester.enterText(fields.at(0), 'banana');
    await tester.pump();
    await tester.tap(find.text('저장'));
    await tester.pumpAndSettle();
    expect(find.textContaining('수정하지 못했어요'), findsOneWidget);
    expect(repository.savedWords.first.word, 'aple');

    await tester.enterText(fields.at(0), 'apple');
    await tester.enterText(fields.at(3), '사과나무 열매');
    // 뜻을 하나 더한다.
    await tester.tap(find.text('뜻 추가'));
    await tester.pumpAndSettle();
    await tester.enterText(fields.at(4), '능금');
    await tester.pump();
    await tester.tap(find.text('저장'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('단어를 수정했어요'), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();

    final edited = repository.savedWords.first;
    expect(edited.word, 'apple');
    expect(edited.meaning, '사과나무 열매');
    expect(repository.extraMeanings[7]!.map((m) => m.meaning), ['능금']);
    expect(edited.memorized, isTrue);
    expect(edited.correctCount, 3);
    expect(edited.attemptCount, 4);
    // 상세 화면(바 제목 + 큰 글자)도 새 내용으로 바뀐다.
    expect(find.text('apple'), findsNWidgets(2));
  });

  Future<(FakeVocabularyRepository, Finder)> openAddSheet(
    WidgetTester tester,
    List<VocabularyWord> words,
  ) async {
    final repository = FakeVocabularyRepository(books: [_book], words: words);
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: fakeNativeOverrides(vocabulary: repository),
        child: MaterialApp.router(
          theme: AppTheme.light,
          locale: const Locale('ko'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: createRouter(
            initialLocation: AppRoutes.wordbookPath(1),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('단어 추가'));
    await tester.pumpAndSettle();
    return (
      repository,
      find.descendant(
        of: find.byType(WordEditSheet),
        matching: find.byType(TextField),
      ),
    );
  }

  VocabularyWord saved(int id, String word, String meaning) => VocabularyWord(
    id: id,
    wordbookId: 1,
    word: word,
    meaning: meaning,
    sourceLanguage: 'und',
    targetLanguage: 'ko',
    memorized: false,
    savedAt: DateTime(2026, 10, 1),
  );

  testWidgets('같은 단어에 다른 뜻을 저장하려 하면 뜻을 추가할지 묻는다', (tester) async {
    final (repository, fields) = await openAddSheet(tester, [
      saved(1, 'bank', '은행'),
    ]);
    await tester.enterText(fields.at(0), 'bank');
    await tester.enterText(fields.at(1), '둑');
    await tester.pump();
    await tester.tap(find.text('저장').last);
    await tester.pumpAndSettle();

    expect(find.text('이미 저장된 단어예요'), findsOneWidget);
    // 취소하면 아무것도 저장되지 않고 시트가 그대로 남는다.
    await tester.tap(find.text('취소'));
    await tester.pumpAndSettle();
    expect(repository.extraMeanings, isEmpty);
    expect(find.byType(WordEditSheet), findsOneWidget);

    await tester.tap(find.text('저장').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('뜻 추가').last);
    await tester.pumpAndSettle(const Duration(seconds: 2));
    expect(repository.savedWords, hasLength(1));
    expect(repository.extraMeanings[1]!.map((m) => m.meaning), ['둑']);
  });

  testWidgets('이 단어장에 같은 단어 · 같은 뜻이 있으면 안내하고 저장하지 않는다', (tester) async {
    final (repository, fields) = await openAddSheet(tester, [
      saved(1, 'bank', '은행'),
    ]);
    await tester.enterText(fields.at(0), 'bank');
    await tester.enterText(fields.at(1), '은행');
    await tester.pump();
    await tester.tap(find.text('저장').last);
    await tester.pumpAndSettle();

    expect(find.text('이 단어장에 이미 있는 단어예요'), findsOneWidget);
    expect(repository.savedWords, hasLength(1));
    expect(repository.extraMeanings, isEmpty);
  });

  testWidgets('처음 만들 때 뜻을 여러 개 넣고 뜻마다 문맥 뜻 · 예문을 붙인다', (tester) async {
    final (repository, fields) = await openAddSheet(tester, []);
    await tester.enterText(fields.at(0), 'bank');
    await tester.enterText(fields.at(1), '은행');
    await tester.ensureVisible(find.text('뜻 추가'));
    await tester.tap(find.text('뜻 추가'));
    await tester.pumpAndSettle();
    // 새로 생긴 칸: 뜻 · 문맥 뜻. 예문은 뜻마다 "예문 추가"를 눌러야 생긴다.
    expect(fields, findsNWidgets(4));
    expect(find.widgetWithText(AppAddChip, '예문 추가'), findsNWidgets(2));
    await tester.tap(find.widgetWithText(AppAddChip, '예문 추가').last);
    await tester.pumpAndSettle();
    expect(fields, findsNWidgets(5));
    await tester.enterText(fields.at(2), '둑');
    await tester.enterText(fields.at(3), '강가');
    await tester.enterText(fields.at(4), 'We sat on the bank.');
    await tester.pump();
    await tester.tap(find.text('저장').last);
    await tester.pumpAndSettle(const Duration(seconds: 3));

    expect(repository.savedWords, hasLength(1));
    final extra = repository.extraMeanings[repository.savedWords.single.id]!;
    expect(extra.map((m) => m.meaning), ['둑']);
    expect(extra.single.contextMeaning, '강가');
    expect(extra.single.sentence, 'We sat on the bank.');
  });

  Future<FakeVocabularyRepository> openEdit(WidgetTester tester) async {
    final repository = FakeVocabularyRepository(
      books: [
        _book,
        Wordbook(
          id: 2,
          name: '여행',
          wordCount: 0,
          memorizedCount: 0,
          createdAt: DateTime(2026, 10, 2),
        ),
      ],
      words: [
        VocabularyWord(
          id: 7,
          wordbookId: 1,
          word: 'borrow',
          meaning: '빌리다',
          sentence: 'Can I borrow your pen?',
          sourceLanguage: 'en',
          targetLanguage: 'ko',
          memorized: false,
          savedAt: DateTime(2026, 10, 1),
        ),
      ],
    );
    repository.extraMeanings[7] = [
      const WordMeaning(
        id: 100,
        meaning: '꾸다',
        sentence: 'I had to borrow money.',
      ),
      const WordMeaning(id: 101, meaning: '차용하다'),
    ];
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: fakeNativeOverrides(vocabulary: repository),
        child: MaterialApp.router(
          theme: AppTheme.light,
          locale: const Locale('ko'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: createRouter(initialLocation: AppRoutes.wordPath(7)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('단어 수정'));
    await tester.pumpAndSettle();
    return repository;
  }

  Future<void> saveEdit(WidgetTester tester) async {
    await tester.tap(find.text('저장'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
  }

  Finder editFields() => find.descendant(
    of: find.byType(WordEditScreen),
    matching: find.byType(TextField),
  );

  testWidgets('첫 뜻을 지워도 남은 뜻은 자기 예문을 지킨다', (tester) async {
    final repository = await openEdit(tester);
    // 단어 · 발음 · 품사 · 뜻 3 · 예문 2, 예문 없는 뜻에는 "예문 추가".
    expect(editFields(), findsNWidgets(8));
    expect(find.widgetWithText(AppAddChip, '예문 추가'), findsOneWidget);

    await tester.tap(find.byTooltip('빼기').first);
    await tester.pumpAndSettle();
    await saveEdit(tester);

    final word = repository.savedWords.single;
    expect(word.meaning, '꾸다');
    expect(word.sentence, 'I had to borrow money.');
    expect(repository.extraMeanings[7]!.map((m) => m.meaning), ['차용하다']);
    expect(repository.extraMeanings[7]!.single.sentence, isNull);
  });

  testWidgets('예문은 뜻마다 더하고 뺄 수 있고, 없어도 저장된다', (tester) async {
    final repository = await openEdit(tester);
    await tester.tap(find.byTooltip('예문 빼기').first);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.widgetWithText(AppAddChip, '예문 추가').last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(AppAddChip, '예문 추가').last);
    await tester.pumpAndSettle();
    // 마지막 예문 칸이 세 번째 뜻의 것이다.
    await tester.enterText(editFields().last, 'He borrowed the idea.');
    await tester.pump();
    await saveEdit(tester);

    expect(repository.savedWords.single.sentence, isNull);
    expect(repository.extraMeanings[7]!.map((m) => m.sentence), [
      'I had to borrow money.',
      'He borrowed the idea.',
    ]);
  });

  testWidgets('수정 화면의 단어장 추가는 내 단어장 목록에서 고른다', (tester) async {
    await openEdit(tester);
    await tester.ensureVisible(find.text('단어장 추가'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('단어장 추가'));
    await tester.pumpAndSettle();
    // 이미 들어 있는 단어장은 목록에 없고, 여기서는 새로 만들지 않는다.
    final list = find.byType(MyWordbooksScreen);
    expect(list, findsOneWidget);
    expect(find.descendant(of: list, matching: find.text('영어')), findsNothing);
    expect(
      find.descendant(of: list, matching: find.text('새 단어장')),
      findsNothing,
    );
    await tester.tap(find.descendant(of: list, matching: find.text('여행')));
    await tester.pumpAndSettle();
    expect(list, findsNothing);
    expect(find.text('여행'), findsOneWidget);
  });
}
