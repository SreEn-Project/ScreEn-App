import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../features/about/presentation/screens/about_screen.dart';
import '../features/contact/presentation/screens/contact_screen.dart';
import '../features/gemma/presentation/screens/gemma_screen.dart';
import '../features/history/presentation/screens/history_screen.dart';
import '../features/home/presentation/screens/home_screen.dart';
import '../features/language/presentation/screens/language_picker_screen.dart';
import '../features/models/presentation/screens/language_models_screen.dart';
import '../features/onboarding/presentation/screens/onboarding_goal_screen.dart';
import '../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../features/permission/presentation/screens/permission_screen.dart';
import '../features/settings/di.dart';
import '../features/settings/presentation/screens/ai_setup_screen.dart';
import '../features/settings/presentation/screens/ai_advanced_screen.dart';
import '../features/settings/presentation/screens/data_screens.dart';
import '../features/settings/presentation/screens/engine_pick_screen.dart';
import '../features/settings/presentation/screens/settings_screen.dart';
import '../features/study_goal/presentation/screens/goal_settings_screen.dart';
import '../features/study_goal/presentation/screens/study_record_screen.dart';
import '../features/vocabulary/domain/entities/vocabulary.dart';
import '../features/vocabulary/presentation/screens/all_words_screen.dart';
import '../features/vocabulary/presentation/screens/assembly_screen.dart';
import '../features/vocabulary/presentation/screens/falling_screen.dart';
import '../features/vocabulary/presentation/screens/flashcards_screen.dart';
import '../features/vocabulary/presentation/screens/learning_start_screen.dart';
import '../features/vocabulary/presentation/screens/line_match_screen.dart';
import '../features/vocabulary/presentation/screens/built_in_wordbooks_screen.dart';
import '../features/vocabulary/presentation/screens/my_wordbooks_screen.dart';
import '../features/vocabulary/presentation/screens/word_search_screen.dart';
import '../features/vocabulary/presentation/screens/word_detail_screen.dart';
import '../features/vocabulary/presentation/screens/word_edit_screen.dart';
import '../features/vocabulary/presentation/screens/word_test_screen.dart';
import '../features/vocabulary/presentation/screens/wordbook_detail_screen.dart';
import '../features/vocabulary/presentation/screens/wordbook_form_screen.dart';
import '../features/vocabulary/presentation/screens/wordbooks_screen.dart';
import 'app_shell.dart';

part 'router.g.dart';

abstract final class AppRoutes {
  static const onboarding = '/onboarding';
  static const permission = '/permission';
  static const onboardingGoal = '/onboarding/goal';

  // 하단 탭 (AppShell): 홈 · 단어장 · 기록 · 설정
  static const home = '/';
  static const vocabulary = '/vocabulary';
  static const history = '/history';

  /// 번역 기록 전체 (검색 · 삭제). 기록 탭의 "전체 보기".
  static const translations = '/translations';

  /// 학습 목표 설정 (AD-23).
  static const goals = '/goals';
  static const settings = '/settings';
  static const translateSettings = '/settings/translate';

  // 탭 위로 덮는 화면
  static const languages = '/languages';
  static const targetLanguage = '/target-language';
  static const engines = '/engines';
  static const cache = '/cache';
  static const backup = '/backup';
  static const aiSetup = '/ai-setup';
  static const aiAdvanced = '/ai-advanced';
  static const gemma = '/gemma';
  static const about = '/about';
  static const contact = '/contact';

  static const allWords = '/vocabulary/words';
  static const wordSearch = '/vocabulary/search';
  static const myWordbooks = '/vocabulary/mine';
  static const builtInWordbooks = '/vocabulary/builtin';
  static String wordbookPath(int id) => '/vocabulary/book/$id';
  static const wordbookNew = '/vocabulary/new';
  static String wordbookEditPath(int id) => '/vocabulary/book/$id/edit';
  static String wordPath(int id) => '/vocabulary/word/$id';
  static String wordEditPath(int id) => '/vocabulary/word/$id/edit';
  static const learning = '/learning';

  /// [wordbookId] 단어장을 골라 둔 학습 시작.
  static String learningWith(int wordbookId) => '/learning?book=$wordbookId';
  static String wordTestPath(List<int> ids) =>
      '/learning/test/${ids.join(',')}';
  static String flashcardsPath(List<int> ids) =>
      '/learning/cards/${ids.join(',')}';
  static String lineMatchPath(List<int> ids) =>
      '/learning/match/${ids.join(',')}';
  static String fallingPath(List<int> ids) =>
      '/learning/falling/${ids.join(',')}';
  static String assemblyPath(List<int> ids) =>
      '/learning/assembly/${ids.join(',')}';
}

/// 학습 경로의 `:id`(쉼표로 이은 단어장 id들)를 읽는다 (AD-07).
WordbookSelection _selection(GoRouterState state) => WordbookSelection(
  (state.pathParameters['id'] ?? '').split(',').map(int.tryParse).nonNulls,
  // `?n=20`: 일부만 학습 (시안 "학습 범위").
  limit: int.tryParse(state.uri.queryParameters['n'] ?? ''),
);

/// 첫 실행이면 온보딩, 이미 마쳤으면 홈에서 시작한다 (FL-01). 저장된 설정을 한 번 읽는다.
@Riverpod(keepAlive: true)
Future<String> startLocation(Ref ref) async {
  try {
    final settings = await ref.watch(getSettingsProvider)();
    return settings.onboardingCompleted ? AppRoutes.home : AppRoutes.onboarding;
  } catch (_) {
    // 설정을 못 읽으면 처음부터 안내한다 (온보딩은 다시 봐도 해가 없다).
    return AppRoutes.onboarding;
  }
}

/// [startLocationProvider]가 정해진 뒤에만 읽는다 (앱이 그때까지 기다린다).
@Riverpod(keepAlive: true)
GoRouter router(Ref ref) => createRouter(
  initialLocation: ref.watch(startLocationProvider).requireValue,
);

/// 앱 라우터. 테스트 · 스크린샷에서 원하는 화면부터 열 때 [initialLocation]을 준다.
GoRouter createRouter({String initialLocation = AppRoutes.onboarding}) {
  final rootKey = GlobalKey<NavigatorState>();
  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => OnboardingScreen(
          startAtLanguage: state.uri.queryParameters['step'] == 'language',
        ),
      ),
      GoRoute(
        path: AppRoutes.permission,
        builder: (context, state) => const PermissionScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboardingGoal,
        builder: (context, state) => const OnboardingGoalScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          _tab(AppRoutes.home, const HomeScreen()),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.vocabulary,
                builder: (context, state) => const WordbooksScreen(),
                routes: [
                  // 단어장 안쪽 화면은 탭바 없이 전체 화면으로 덮는다.
                  GoRoute(
                    path: 'new',
                    parentNavigatorKey: rootKey,
                    builder: (context, state) => const WordbookFormScreen(),
                  ),
                  GoRoute(
                    path: 'book/:id',
                    parentNavigatorKey: rootKey,
                    builder: (context, state) => WordbookDetailScreen(
                      wordbookId: int.parse(state.pathParameters['id']!),
                    ),
                    routes: [
                      GoRoute(
                        path: 'edit',
                        parentNavigatorKey: rootKey,
                        builder: (context, state) => WordbookFormScreen(
                          wordbookId: int.parse(state.pathParameters['id']!),
                        ),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'search',
                    parentNavigatorKey: rootKey,
                    builder: (context, state) => const WordSearchScreen(),
                  ),
                  GoRoute(
                    path: 'mine',
                    parentNavigatorKey: rootKey,
                    builder: (context, state) => const MyWordbooksScreen(),
                  ),
                  GoRoute(
                    path: 'builtin',
                    parentNavigatorKey: rootKey,
                    builder: (context, state) => const BuiltInWordbooksScreen(),
                  ),
                  GoRoute(
                    path: 'words',
                    parentNavigatorKey: rootKey,
                    builder: (context, state) => const AllWordsScreen(),
                  ),
                  GoRoute(
                    path: 'word/:id',
                    parentNavigatorKey: rootKey,
                    builder: (context, state) => WordDetailScreen(
                      wordId: int.parse(state.pathParameters['id']!),
                    ),
                    routes: [
                      GoRoute(
                        path: 'edit',
                        parentNavigatorKey: rootKey,
                        builder: (context, state) => WordEditScreen(
                          wordId: int.parse(state.pathParameters['id']!),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          _tab(AppRoutes.history, const StudyRecordScreen()),
          _tab(AppRoutes.settings, const SettingsScreen()),
        ],
      ),
      GoRoute(
        path: AppRoutes.translations,
        builder: (context, state) => const HistoryScreen(),
      ),
      GoRoute(
        path: AppRoutes.translateSettings,
        builder: (context, state) => const TranslateSettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.goals,
        builder: (context, state) => const GoalSettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.languages,
        builder: (context, state) => const LanguageModelsScreen(),
      ),
      GoRoute(
        path: AppRoutes.targetLanguage,
        builder: (context, state) => const LanguagePickerScreen(),
      ),
      GoRoute(
        path: AppRoutes.engines,
        builder: (context, state) => const EnginePickScreen(),
      ),
      GoRoute(
        path: AppRoutes.cache,
        builder: (context, state) => const CacheScreen(),
      ),
      GoRoute(
        path: AppRoutes.backup,
        builder: (context, state) => const BackupScreen(),
      ),
      GoRoute(
        path: AppRoutes.aiSetup,
        builder: (context, state) => const AiSetupScreen(),
      ),
      GoRoute(
        path: AppRoutes.aiAdvanced,
        builder: (context, state) => const AiAdvancedScreen(),
      ),
      GoRoute(
        path: AppRoutes.gemma,
        builder: (context, state) => const GemmaScreen(),
      ),
      GoRoute(
        path: AppRoutes.learning,
        builder: (context, state) => LearningStartScreen(
          initialWordbookId: int.tryParse(
            state.uri.queryParameters['book'] ?? '',
          ),
        ),
        routes: [
          GoRoute(
            path: 'cards/:id',
            builder: (context, state) =>
                FlashcardsScreen(selection: _selection(state)),
          ),
          GoRoute(
            path: 'match/:id',
            builder: (context, state) =>
                LineMatchScreen(selection: _selection(state)),
          ),
          GoRoute(
            path: 'falling/:id',
            builder: (context, state) =>
                FallingScreen(selection: _selection(state)),
          ),
          GoRoute(
            path: 'assembly/:id',
            builder: (context, state) =>
                AssemblyScreen(selection: _selection(state)),
          ),
          GoRoute(
            path: 'test/:id',
            builder: (context, state) =>
                WordTestScreen(selection: _selection(state)),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.contact,
        builder: (context, state) => const ContactScreen(),
      ),
      GoRoute(
        path: AppRoutes.about,
        builder: (context, state) => const AboutScreen(),
      ),
    ],
  );
}

StatefulShellBranch _tab(String path, Widget screen) => StatefulShellBranch(
  routes: [GoRoute(path: path, builder: (context, state) => screen)],
);
