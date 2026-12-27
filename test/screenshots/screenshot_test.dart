// 화면 스크린샷 생성 (UI 검증용). 기본 테스트에서는 건너뛴다.
// 실행: flutter test --run-skipped -t screenshot test/screenshots
// 결과: build/screenshots/*.png (Windows 한글 글꼴 · 아이콘 글꼴을 불러와 실제에 가깝게 그린다)
@Tags(['screenshot'])
library;

import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:translation_poc_app/app/router.dart';
import 'package:translation_poc_app/features/settings/domain/entities/translator_settings.dart';
import 'package:translation_poc_app/features/service/domain/entities/service_status.dart';
import 'package:translation_poc_app/app/theme/app_theme.dart';
import 'package:translation_poc_app/core/ui/ui.dart';
import 'package:translation_poc_app/l10n/app_localizations.dart';

import 'package:translation_poc_app/features/vocabulary/domain/entities/built_in_wordbook.dart';
import 'package:translation_poc_app/features/vocabulary/domain/entities/vocabulary.dart';

import 'package:translation_poc_app/features/study_goal/domain/entities/study_goal.dart';
import 'package:translation_poc_app/features/study_log/di.dart';
import 'package:translation_poc_app/features/study_log/domain/entities/study_streak.dart';
import 'package:translation_poc_app/features/study_log/domain/usecases/study_log_usecases.dart';

import 'package:translation_poc_app/features/history/domain/entities/history_entry.dart';

import '../fakes.dart';

const _outDir = 'build/screenshots';
const _phone = Size(412, 915);

Future<void> _loadFont(String family, List<String> paths) async {
  final loader = FontLoader(family);
  for (final path in paths) {
    final file = File(path);
    if (!file.existsSync()) continue;
    final bytes = file.readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}

String _pubCacheIconFont() {
  final cache = Directory(
    '${Platform.environment['LOCALAPPDATA']}/Pub/Cache/hosted/pub.dev',
  );
  final dir =
      cache
          .listSync()
          .whereType<Directory>()
          .where((d) => d.path.contains('material_symbols_icons-'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));
  return '${dir.last.path}/lib/fonts/MaterialSymbolsRounded.ttf';
}

String _pubCacheFont(String packagePrefix, String file) {
  final cache = Directory(
    '${Platform.environment['LOCALAPPDATA']}/Pub/Cache/hosted/pub.dev',
  );
  final dir =
      cache
          .listSync()
          .whereType<Directory>()
          .where((d) => d.path.contains(packagePrefix))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));
  return '${dir.last.path}/$file';
}

FakeVocabularyRepository _studyRepository() => FakeVocabularyRepository(
  books: [
    for (final (i, name) in ['영어 회화', '일본어 기초'].indexed)
      Wordbook(
        id: i + 1,
        name: name,
        wordCount: i == 0 ? 8 : 4,
        memorizedCount: i == 0 ? 5 : 2,
        createdAt: DateTime(2026, 10, 1),
      ),
  ],
  words: [
    for (final (i, w) in [
      ('borrow', '빌리다'),
      ('lend', '빌려주다'),
      ('return', '돌려주다'),
      ('purchase', '구매하다'),
      ('reluctant', '꺼리는'),
      ('sustain', '유지하다'),
      ('agenda', '안건'),
      ('invoice', '청구서'),
    ].indexed)
      VocabularyWord(
        id: i + 1,
        wordbookId: i < 6 ? 1 : 2,
        word: w.$1,
        meaning: w.$2,
        pronunciation: 'ˈbɒrəʊ',
        partOfSpeech: '동사',
        sentence: 'Can I borrow your pen?',
        contextMeaning: '펜 좀 빌려도 될까요?',
        sourceLanguage: 'en',
        targetLanguage: 'ko',
        memorized: i.isEven,
        savedAt: DateTime(2026, 10, 6, 9, 30 + i),
      ),
  ],
);

Future<FakeStudyGoalRepository> _goalRepository() async {
  final repo = FakeStudyGoalRepository();
  await repo.setAutoGoal(GoalKind.memorized, 40, true);
  await repo.setAutoGoal(GoalKind.minutes, 20, true);
  await repo.setAutoGoal(GoalKind.sessions, 3, true);
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final daily = await repo.addCustomGoal('예문 5개 읽기');
  await repo.addCustomGoal('어제 틀린 단어 복습', date: today);
  repo.checks[today] = {daily!};
  repo.dayData[today] = StudyDay(
    date: today,
    memorized: 38,
    seconds: 18 * 60,
    sessions: 3,
  );
  for (final (back, words) in [(1, 40), (2, 24), (4, 40), (5, 10), (8, 30)]) {
    final d = DateTime(now.year, now.month, now.day - back);
    repo.dayData[d] = StudyDay(
      date: d,
      memorized: words,
      seconds: words * 30,
      sessions: words ~/ 12,
    );
  }
  return repo;
}

/// 실제 라우터(하단 탭 포함)로 [location] 화면을 연다.
Widget _route(
  String location, {
  ThemeMode mode = ThemeMode.light,
  ServiceStatus service = ServiceStatus.stopped,
  FakeSettingsRepository? settings,
  FakeVocabularyRepository? vocabulary,
  FakeBuiltInWordbookRepository? builtIn,
  StudyStreak? streak,
  FakeHistoryRepository? history,
  FakeStudyGoalRepository? study,
}) => ProviderScope(
  overrides: [
    ...fakeNativeOverrides(
      study: study,
      service: service,
      settings: settings,
      vocabulary: vocabulary,
      builtIn: builtIn,
      history: history,
      permissionsGranted: location != AppRoutes.permission,
    ),
    if (streak != null)
      getStudyStreakProvider.overrideWithValue(_FakeStreak(streak)),
  ],
  child: MaterialApp.router(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    darkTheme: AppTheme.dark,
    themeMode: mode,
    locale: const Locale('ko'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    routerConfig: createRouter(initialLocation: location),
  ),
);

class _FakeStreak implements GetStudyStreak {
  _FakeStreak(this.value);
  final StudyStreak value;
  @override
  Future<StudyStreak> call() async => value;
}

Future<void> _shoot(
  WidgetTester tester,
  String name, {
  String dir = _outDir,
  bool settle = true,
}) async {
  // 게임처럼 끝없이 움직이는 화면은 settle: false.
  if (settle) await tester.pumpAndSettle(const Duration(milliseconds: 100));
  final boundary = tester.renderObject(
    find.byType(RepaintBoundary).first,
  ) as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 2);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File('$dir/$name.png')..createSync(recursive: true);
    file.writeAsBytesSync(data!.buffer.asUint8List());
  });
}

/// 화면을 스크롤 전 / 스크롤 후(맨 아래) 두 장으로 찍는다. 스크롤할 게 없으면 한 장.
Future<void> _pair(WidgetTester tester, String name) async {
  const dir = '$_outDir/pairs';
  await tester.pumpAndSettle(const Duration(milliseconds: 100));
  await _shoot(tester, '${name}_a_top', dir: dir);
  final scrollable = find.byType(Scrollable).first;
  final state = tester.state<ScrollableState>(scrollable);
  if (state.position.maxScrollExtent > 0) {
    state.position.jumpTo(state.position.maxScrollExtent);
    await _shoot(tester, '${name}_b_scrolled', dir: dir);
  }
}

Future<void> _setSize(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({
      'recent_searches': ['borrow', '冒険', '여행 회화'],
    });
    const fonts = 'C:/Windows/Fonts';
    const korean = ['$fonts/malgun.ttf', '$fonts/malgunbd.ttf'];
    await _loadFont('Roboto', korean);
    // 글꼴을 지정하지 않은 스타일(버튼 · 칩)은 테스트 기본 글꼴로 그려지므로 같이 덮는다.
    await _loadFont('FlutterTest', korean);
    await _loadFont('packages/material_symbols_icons/MaterialSymbolsRounded', [
      _pubCacheIconFont(),
    ]);
    await _loadFont('packages/lucide_icons_flutter/Lucide', [
      _pubCacheFont('lucide_icons_flutter-', 'assets/lucide.ttf'),
    ]);
  });

  tearDown(() {});

  // 기본 제공 단어장 (AD-24): 실제 파일(dist/wordbooks)의 단어로 그린다.
  // 실행: flutter test --run-skipped -t screenshot test/screenshots --plain-name built_in
  testWidgets('built_in', (tester) async {
    addTearDown(tester.view.reset);
    debugDisableShadows = false;
    const sizes = {
      'daily': 2796,
      'spoken': 719,
      'toeic': 1231,
      'business': 1732,
      'academic': 950,
    };
    final toeic =
        (jsonDecode(
              File('dist/wordbooks/app/en-ko/toeic.json').readAsStringSync(),
            ) as Map<String, dynamic>)['words']
            as List<dynamic>;
    final n3 =
        (jsonDecode(File('dist/wordbooks/app/ja-ko/n3.json').readAsStringSync())
                as Map<String, dynamic>)['words']
            as List<dynamic>;
    final vocabulary = FakeVocabularyRepository(
      books: [
        Wordbook(
          id: 7,
          name: '토익 영어',
          wordCount: 0,
          memorizedCount: 0,
          createdAt: DateTime(2026, 12, 24),
          builtInId: 'en-toeic',
        ),
        Wordbook(
          id: 8,
          name: 'JLPT N3',
          wordCount: 0,
          memorizedCount: 0,
          createdAt: DateTime(2026, 12, 24),
          builtInId: 'ja-n3',
        ),
      ],
      words: [
        for (final (i, w) in n3.cast<Map<String, dynamic>>().indexed)
          VocabularyWord(
            id: 10001 + i,
            wordbookId: 8,
            word: w['w'] as String,
            meaning: w['m'] as String,
            pronunciation: w['i'] as String?,
            partOfSpeech: w['p'] as String?,
            sentence: w['x'] as String?,
            sourceLanguage: 'ja',
            targetLanguage: 'ko',
            memorized: false,
            savedAt: DateTime(2026, 12, 24).subtract(Duration(seconds: i)),
          ),
        for (final (i, w) in toeic.cast<Map<String, dynamic>>().indexed)
          VocabularyWord(
            id: i + 1,
            wordbookId: 7,
            word: w['w'] as String,
            meaning: w['m'] as String,
            pronunciation: w['i'] as String?,
            partOfSpeech: w['p'] as String?,
            sentence: w['x'] as String?,
            sourceLanguage: 'en',
            targetLanguage: 'ko',
            memorized: i < 180,
            savedAt: DateTime(2026, 12, 24).subtract(Duration(seconds: i)),
          ),
      ],
    );
    final builtIn = FakeBuiltInWordbookRepository(
      books: [
        for (final MapEntry(:key, :value) in sizes.entries)
          BuiltInWordbook(
            id: 'en-$key',
            language: 'en',
            wordCount: value,
            sizeBytes: 100000,
          ),
        for (final (id, count) in const [
          ('ja-daily', 1500),
          ('ja-n5n4', 1299),
          ('ja-n3', 2072),
          ('ja-n2', 1603),
          ('ja-n1', 2616),
        ])
          BuiltInWordbook(
            id: id,
            language: 'ja',
            wordCount: count,
            sizeBytes: 100000,
          ),
        for (final (id, count) in const [
          ('zh-daily', 2001),
          ('zh-news', 371),
          ('zh-business', 306),
          ('es-daily', 970),
          ('fr-daily', 684),
        ])
          BuiltInWordbook(
            id: id,
            language: id.split('-').first,
            wordCount: count,
            sizeBytes: 100000,
          ),
      ],
    );
    await _setSize(tester, _phone);
    for (final (name, path) in [
      ('80_builtin_tab', AppRoutes.vocabulary),
      ('81_builtin_all', AppRoutes.builtInWordbooks),
      ('82_builtin_detail', AppRoutes.wordbookPath(7)),
      ('83_builtin_word', AppRoutes.wordPath(9)),
      ('84_builtin_ja_detail', AppRoutes.wordbookPath(8)),
      ('85_builtin_ja_word', AppRoutes.wordPath(10040)),
    ]) {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        _route(path, vocabulary: vocabulary, builtIn: builtIn),
      );
      await _shoot(tester, name);
    }
    debugDisableShadows = true;
  });

  testWidgets('screenshots', (tester) async {
    addTearDown(tester.view.reset);
    // flutter_test는 그림자를 흐림 없이 그린다. 실제 모양대로 보이게 잠시 끈다.
    debugDisableShadows = false;

    await _setSize(tester, _phone);
    await tester.pumpWidget(_route(AppRoutes.onboarding));
    await _shoot(tester, '01_onboarding_intro');
    for (var i = 2; i <= 4; i++) {
      await tester.tap(find.text('다음'));
      await _shoot(tester, '01_onboarding_intro$i');
    }

    await tester.tap(find.text('건너뛰기'));
    await _shoot(tester, '02_onboarding_language');

    await tester.pumpWidget(_route(AppRoutes.permission));
    await tester.pumpAndSettle();
    await tester.tap(find.text('허용').first);
    await _shoot(tester, '03_permission');

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(_route(AppRoutes.onboardingGoal));
    await _shoot(tester, '03_onboarding_goal');

    await _setSize(tester, const Size(412, 1100));
    await tester.pumpWidget(_route(AppRoutes.home));
    await _shoot(tester, '04_home');

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      _route(AppRoutes.home, service: ServiceStatus.running),
    );
    await _shoot(tester, '05_home_running');

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(_route(AppRoutes.home, mode: ThemeMode.dark));
    await _shoot(tester, '06_home_dark');

    await _setSize(tester, const Size(412, 1500));
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(_route(AppRoutes.settings));
    await _shoot(tester, '07_settings');

    await _setSize(tester, const Size(412, 1300));
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(_route(AppRoutes.languages));
    await _shoot(tester, '08_languages');
    // 가짜 다운로드 타이머 정리
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));

    await _setSize(tester, _phone);
    await tester.pumpWidget(_route(AppRoutes.targetLanguage));
    await _shoot(tester, '09_target_language');

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(_route(AppRoutes.about));
    await _shoot(tester, '10_about');

    // 단어장 (AD-04 ~ AD-06)
    final vocabulary = FakeVocabularyRepository(
      books: [
        Wordbook(
          id: 1,
          name: '영어 기초',
          wordCount: 0,
          memorizedCount: 0,
          createdAt: DateTime(2026, 10, 1),
        ),
        Wordbook(
          id: 2,
          name: '게임 용어',
          wordCount: 0,
          memorizedCount: 0,
          createdAt: DateTime(2026, 10, 2),
        ),
      ],
      words: [
        for (final (i, w) in [
          ('apple', '사과'),
          ('journey', '여정'),
          ('reluctant', '꺼리는'),
        ].indexed)
          VocabularyWord(
            id: i + 1,
            wordbookId: 1,
            word: w.$1,
            meaning: w.$2,
            pronunciation: '/ˈæp.əl/',
            partOfSpeech: '명사',
            contextMeaning: '(과일) 사과',
            sentence: 'An apple a day keeps the doctor away.',
            sourceApp: 'Chrome',
            sourceLanguage: 'en',
            targetLanguage: 'ko',
            memorized: i == 1,
            savedAt: DateTime(2026, 10, 6, 9, 30 + i),
          ),
      ],
    );
    await _setSize(tester, _phone);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      _route(AppRoutes.vocabulary, vocabulary: vocabulary),
    );
    await _shoot(tester, '13_wordbooks');

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      _route(AppRoutes.wordbookPath(1), vocabulary: vocabulary),
    );
    await _shoot(tester, '14_wordbook_detail');

    await _setSize(tester, const Size(412, 1000));
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      _route(AppRoutes.wordPath(1), vocabulary: vocabulary),
    );
    await _shoot(tester, '15_word_detail');

    await _setSize(tester, _phone);
    for (final (name, path) in [
      ('22_all_words', AppRoutes.allWords),
      ('23_my_wordbooks', AppRoutes.myWordbooks),
      ('24_search', AppRoutes.wordSearch),
    ]) {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(_route(path, vocabulary: vocabulary));
      await _shoot(tester, name);
    }
    await tester.enterText(find.byType(TextField), 'a');
    await _shoot(tester, '25_search_results');

    // 홈 학습 기록 달력 칸 (오늘 학습 전 / 후)
    await _setSize(tester, const Size(412, 2000));
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      _route(
        AppRoutes.home,
        vocabulary: vocabulary,
        streak: StudyStreak(
          current: 3,
          best: 7,
          week: const [false, true, true, false, true, true, true],
          studiedToday: true,
          days: {
            for (final back in [8, 9, 10, 12, 15, 16])
              StudyStreak.formatDay(
                DateTime(
                  DateTime.now().year,
                  DateTime.now().month,
                  DateTime.now().day - back,
                ),
              ),
          },
        ),
      ),
    );
    await _shoot(tester, '16_home_study_done');
    // 달력 칸을 오른쪽으로 넘겨 이전 주를 본다(한 주씩 딱 멈춤).
    await tester.drag(find.byType(PageView).first, const Offset(300, 0));
    await _shoot(tester, '18_home_study_scrolled');

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      _route(
        AppRoutes.home,
        vocabulary: vocabulary,
        streak: const StudyStreak(
          current: 2,
          best: 7,
          week: [false, true, true, false, true, true, false],
          studiedToday: false,
        ),
      ),
    );
    await _shoot(tester, '17_home_study_todo');

    // 홈 전체(기록 있음): 맨 위 / 맨 아래까지 스크롤
    await _setSize(tester, _phone);
    await tester.pumpWidget(const SizedBox());
    final now = DateTime.now();
    await tester.pumpWidget(
      _route(
        AppRoutes.home,
        vocabulary: vocabulary,
        history: FakeHistoryRepository([
          HistoryEntry(
            id: 1,
            original: 'Please sign in to continue',
            translated: '계속하려면 로그인해 주세요',
            sourceLanguage: 'en',
            targetLanguage: 'ko',
            translatedAt: now.subtract(const Duration(minutes: 20)),
          ),
          HistoryEntry(
            id: 2,
            original: 'Order summary',
            translated: '주문 요약',
            sourceLanguage: 'en',
            targetLanguage: 'ko',
            translatedAt: now.subtract(const Duration(hours: 3)),
          ),
          HistoryEntry(
            id: 3,
            original: 'Terms of service',
            translated: '서비스 약관',
            sourceLanguage: 'en',
            targetLanguage: 'ko',
            translatedAt: now.subtract(const Duration(hours: 5)),
          ),
        ]),
        streak: StudyStreak(
          current: 3,
          best: 7,
          week: const [false, true, true, false, true, true, true],
          studiedToday: true,
        ),
      ),
    );
    await _shoot(tester, '19_home_top');
    final scrollable = find.byType(Scrollable).first;
    await tester.drag(scrollable, const Offset(0, -700));
    await _shoot(tester, '20_home_middle');
    await tester.drag(scrollable, const Offset(0, -3000));
    await _shoot(tester, '21_home_bottom');

    // 화면별 스크롤 전 / 후
    final pairNow = DateTime.now();
    final pairHistory = FakeHistoryRepository([
      for (final (i, t) in [
        ('Please sign in to continue', '계속하려면 로그인해 주세요'),
        ('Order summary', '주문 요약'),
        ('Terms of service', '서비스 약관'),
        ('Your session has expired', '세션이 만료되었어요'),
        ('Add to cart', '장바구니에 담기'),
        ('Free shipping over 50 dollars', '50달러 이상 무료 배송'),
      ].indexed)
        HistoryEntry(
          id: i + 1,
          original: t.$1,
          translated: t.$2,
          sourceLanguage: 'en',
          targetLanguage: 'ko',
          translatedAt: pairNow.subtract(Duration(hours: i * 3 + 1)),
        ),
    ]);
    final pairStreak = StudyStreak(
      current: 3,
      best: 7,
      week: const [false, true, true, false, true, true, true],
      studiedToday: true,
    );
    await _setSize(tester, _phone);
    for (final (name, route) in [
      ('01_home', AppRoutes.home),
      ('02_wordbooks', AppRoutes.vocabulary),
      ('03_history', AppRoutes.history),
      ('04_settings', AppRoutes.settings),
      ('05_languages', AppRoutes.languages),
      ('26_translate_settings', AppRoutes.translateSettings),
      ('28_cache', AppRoutes.cache),
      ('29_backup', AppRoutes.backup),
      ('30_about', AppRoutes.about),
      ('31_word_detail', AppRoutes.wordPath(1)),
      ('32_word_edit', AppRoutes.wordEditPath(1)),
      ('33_book_new', AppRoutes.wordbookNew),
      ('34_book_edit', AppRoutes.wordbookEditPath(1)),
      ('35_book_detail', AppRoutes.wordbookPath(1)),
    ]) {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        _route(
          route,
          vocabulary: vocabulary,
          history: pairHistory,
          streak: pairStreak,
        ),
      );
      await _pair(tester, name);
      if (route == AppRoutes.languages) {
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 10));
      }
    }

    // 학습: 시작 · 단어장 고르기 · 카드 · 테스트 · 게임.
    await _setSize(tester, _phone);
    Future<void> openStudy(String location) async {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        RepaintBoundary(
          child: _route(location, vocabulary: _studyRepository()),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));
    }

    final records = FakeHistoryRepository([
      for (final (i, t) in [
        ('Where is the nearest station?', '가장 가까운 역이 어디예요?'),
        ('Press any key to continue', '계속하려면 아무 키나 누르세요'),
        ('Inventory full', '인벤토리가 가득 찼습니다'),
        ('Quest completed', '퀘스트 완료'),
        ('Save before you leave', '나가기 전 저장하세요'),
        ('Welcome back', '돌아오신 것을 환영합니다'),
      ].indexed)
        HistoryEntry(
          id: i + 1,
          original: t.$1,
          translated: t.$2,
          sourceLanguage: 'en',
          targetLanguage: 'ko',
          translatedAt: DateTime.now().subtract(Duration(hours: i * 11)),
        ),
    ]);
    Future<void> openRecord(String location) async {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        RepaintBoundary(
          child: _route(
            location,
            history: records,
            study: await _goalRepository(),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    await openRecord(AppRoutes.history);
    await _shoot(tester, '57_record_top');
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -560));
    await _shoot(tester, '58_record_scroll');
    await openRecord(AppRoutes.translations);
    await _shoot(tester, '59_history_all');
    await openRecord(AppRoutes.goals);
    await _shoot(tester, '60_goals');
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -600));
    await _shoot(tester, '61_goals_scroll');
    for (final (name, label) in [
      ('62_sheet_words', '오늘 외운 단어'),
      ('63_sheet_time', '학습 시간'),
      ('64_sheet_count', '학습 횟수'),
      ('65_sheet_add', '매일 목표 추가'),
    ]) {
      await openRecord(AppRoutes.goals);
      await tester.scrollUntilVisible(
        find.text(label),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text(label));
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.pump(const Duration(seconds: 1));
      await _shoot(tester, name);
    }

    // 번역 설정의 선택 · 슬라이더 시트.
    for (final (name, label) in [
      ('66_sheet_capture', '기본 캡처 모드'),
      ('67_sheet_display', '결과 표시 방식'),
      ('68_sheet_size', '플로팅 버튼 크기'),
      ('69_sheet_opacity', '플로팅 버튼 투명도'),
      ('70_sheet_show_delay', '새 번역을 보여 줄 시점'),
      ('71_sheet_close_delay', '화면을 조작하면 결과 닫기'),
    ]) {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        RepaintBoundary(
          child: _route(
            AppRoutes.translateSettings,
            settings: FakeSettingsRepository(
              const TranslatorSettings(
                onboardingCompleted: true,
                displayMode: DisplayMode.overlay,
                captureMode: CaptureMode.fixedRegion,
                autoTranslate: true,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text(label),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text(label));
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.pump(const Duration(seconds: 1));
      await _shoot(tester, name);
    }

    await openStudy(AppRoutes.learning);
    await tester.tap(find.text('일부만'));
    await _shoot(tester, '45_learn_start');
    await tester.tap(find.text('변경'));
    await _shoot(tester, '46_learn_pick');
    await tester.pumpWidget(const SizedBox());
    await openStudy(AppRoutes.flashcardsPath([1]));
    await _shoot(tester, '47_card_front');
    await tester.tap(find.byIcon(LucideIcons.refreshCw));
    await _shoot(tester, '48_card_back');
    await openStudy(AppRoutes.wordTestPath([1]));
    await tester.tap(find.text('시작하기'));
    await _shoot(tester, '49_test_choice');
    for (var i = 0; i < 20; i++) {
      if (find.text('결과 보기').evaluate().isNotEmpty) break;
      if (find.text('다음').evaluate().isNotEmpty) {
        await tester.tap(find.text('다음'));
      } else {
        // 첫 번째 보기를 고른다.
        await tester.tapAt(const Offset(60, 400));
      }
      await tester.pumpAndSettle();
      if (i == 0) await _shoot(tester, '49b_test_revealed');
    }
    if (find.text('결과 보기').evaluate().isNotEmpty) {
      await tester.tap(find.text('결과 보기'));
      await tester.pumpAndSettle();
      await _shoot(tester, '51_result');
    }
    await openStudy(AppRoutes.wordTestPath([1]));
    await tester.tap(find.text('직접 입력'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('시작하기'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'bor');
    await _shoot(tester, '50_test_typing');
    await openStudy(AppRoutes.lineMatchPath([1]));
    await _shoot(tester, '52_match');
    await openStudy(AppRoutes.fallingPath([1]));
    await _shoot(tester, '53_falling_setup');
    await tester.tap(find.text('시작하기'));
    for (var i = 0; i < 45; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await _shoot(tester, '55_falling_play', settle: false);
    await tester.pumpWidget(const SizedBox());
    await openStudy(AppRoutes.assemblyPath([1]));
    await _shoot(tester, '54_assemble_setup');
    await tester.tap(find.text('시작하기'));
    await tester.pump(const Duration(milliseconds: 600));
    await _shoot(tester, '56_assemble_play');
    await tester.pumpWidget(const SizedBox());

    // 단어장 상세의 메뉴 · 삭제 확인.
    Future<void> openBook() async {
      await tester.pumpWidget(const SizedBox());
      // 팝업 · 확인창까지 찍도록 앱 전체를 한 겹 감싼다.
      await tester.pumpWidget(
        RepaintBoundary(
          child: _route(AppRoutes.wordbookPath(1), vocabulary: vocabulary),
        ),
      );
      await tester.pumpAndSettle();
    }

    await openBook();
    await tester.tap(find.byTooltip('단어장 메뉴').first);
    await tester.pumpAndSettle();
    await _shoot(tester, '36_book_menu');
    await tester.tap(find.text('단어장 삭제'));
    await tester.pumpAndSettle();
    await _shoot(tester, '37_book_delete');
    await openBook();
    await tester.tap(find.byTooltip('단어장 메뉴').at(2));
    await tester.pumpAndSettle();
    await _shoot(tester, '38_word_menu');
    await openBook();
    await tester.tap(find.text('단어 + 뜻'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('단어만').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('journey'));
    await tester.pumpAndSettle();
    await _shoot(tester, '39_word_only');

    await openBook();
    await tester.tap(find.text('최신순'));
    await tester.pumpAndSettle();
    await _shoot(tester, '72_book_sort_popup');
    // 다른 화면에 영향이 없게 팝업을 닫는다.
    await tester.tap(find.text('최신순').last);
    await tester.pumpAndSettle();

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(RepaintBoundary(child: _route(AppRoutes.home)));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byWidgetPredicate(
        (w) => w is Pressable && w.semanticLabel == '주 고르기',
      ),
    );
    await tester.pumpAndSettle();
    await _shoot(tester, '73_sheet_week');

    for (final (name, route) in [
      ('74_dark_record', AppRoutes.history),
      ('75_dark_settings', AppRoutes.settings),
      ('76_dark_wordbooks', AppRoutes.vocabulary),
      ('77_dark_week', AppRoutes.home),
    ]) {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        RepaintBoundary(child: _route(route, mode: ThemeMode.dark)),
      );
      await tester.pumpAndSettle();
      if (name == '77_dark_week') {
        await tester.tap(
          find.byWidgetPredicate(
            (w) => w is Pressable && w.semanticLabel == '주 고르기',
          ),
        );
        await tester.pumpAndSettle();
      }
      await _shoot(tester, name);
    }

    debugDisableShadows = true;
  });
}
