import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:translation_poc_app/app/router.dart';
import 'package:translation_poc_app/app/theme/app_theme.dart';
import 'package:translation_poc_app/core/ui/ui.dart';
import 'package:translation_poc_app/features/vocabulary/domain/entities/vocabulary.dart';
import 'package:translation_poc_app/features/vocabulary/presentation/screens/learning_start_screen.dart';
import 'package:translation_poc_app/features/vocabulary/presentation/view_models/word_view_mode.dart';
import 'package:translation_poc_app/l10n/app_localizations.dart';

import '../../fakes.dart';

void main() {
  testWidgets('단어장 상세: 정렬 · 보기 방식은 목록 위 칩에서 바꾸고 ⋮ 메뉴에는 편집 · 삭제만 있다', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: fakeNativeOverrides(
          vocabulary: FakeVocabularyRepository(
            books: [
              Wordbook(
                id: 1,
                name: '영어',
                wordCount: 1,
                memorizedCount: 0,
                createdAt: DateTime(2026, 10, 1),
              ),
            ],
            words: [
              VocabularyWord(
                id: 1,
                wordbookId: 1,
                word: 'apple',
                meaning: '사과',
                sourceLanguage: 'en',
                targetLanguage: 'ko',
                memorized: false,
                savedAt: DateTime(2026, 10, 1),
              ),
            ],
          ),
        ),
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
    final container = ProviderScope.containerOf(
      tester.element(find.byType(AppSectionBand).first),
    );

    // 칩은 "단어 N" 띠보다 위에 있다.
    expect(
      tester.getBottomLeft(find.text('최신순')).dy,
      lessThan(tester.getTopLeft(find.byType(AppSectionBand).first).dy),
    );

    await tester.tap(find.text('최신순'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('이름순').last);
    await tester.pumpAndSettle();
    expect(container.read(wordSortProvider), WordSort.alphabetical);
    expect(find.text('이름순'), findsOneWidget);

    await tester.tap(find.text('단어 + 뜻'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('단어만').last);
    await tester.pumpAndSettle();
    expect(container.read(wordViewModeProvider), WordViewMode.wordOnly);

    await tester.tap(find.byTooltip('단어장 메뉴').first);
    await tester.pumpAndSettle();
    expect(find.text('단어장 삭제'), findsOneWidget);
    expect(find.text('단어 정렬'), findsNothing);
    expect(find.text('보기 방식'), findsNothing);
  });

  testWidgets('단어장 상세의 테스트 보기는 이 단어장을 골라 둔 학습 시작을 연다', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: fakeNativeOverrides(
          vocabulary: FakeVocabularyRepository(
            books: [
              Wordbook(
                id: 2,
                name: '다른 단어장',
                wordCount: 0,
                memorizedCount: 0,
                createdAt: DateTime(2026, 10, 2),
              ),
              Wordbook(
                id: 1,
                name: '영어',
                wordCount: 1,
                memorizedCount: 0,
                createdAt: DateTime(2026, 10, 1),
              ),
            ],
            words: [
              VocabularyWord(
                id: 1,
                wordbookId: 1,
                word: 'apple',
                meaning: '사과',
                sourceLanguage: 'en',
                targetLanguage: 'ko',
                memorized: false,
                savedAt: DateTime(2026, 10, 1),
              ),
            ],
          ),
        ),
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

    await tester.tap(find.text('테스트 보기'));
    await tester.pumpAndSettle();

    final screen = tester.widget<LearningStartScreen>(
      find.byType(LearningStartScreen),
    );
    expect(screen.initialWordbookId, 1);
    expect(find.text('영어'), findsWidgets);
    expect(find.text('다른 단어장'), findsNothing);
  });
}
