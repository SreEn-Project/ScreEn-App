import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/settings/di.dart';
import '../features/settings/domain/entities/app_theme_choice.dart';
import '../features/study_goal/presentation/widgets/study_time_tracker.dart';
import '../l10n/app_localizations.dart';
import 'router.dart';
import 'theme/app_theme.dart';
import 'theme/theme_mode_provider.dart';

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 플로팅 버튼 · 오버레이(네이티브)도 앱에서 고른 테마를 따른다.
    ref.listen(themeModeProvider, (_, mode) {
      final choice = switch (mode) {
        ThemeMode.system => AppThemeChoice.system,
        ThemeMode.light => AppThemeChoice.light,
        ThemeMode.dark => AppThemeChoice.dark,
      };
      // 넘기지 못해도 앱 화면에는 영향이 없다.
      ref.read(changeNativeThemeProvider)(choice).ignore();
    });
    // 저장된 설정을 읽어 시작 화면이 정해질 때까지 빈 화면을 둔다 (네이티브 응답은 곧바로 온다).
    final start = ref.watch(startLocationProvider);
    if (start.isLoading) return const ColoredBox(color: Colors.transparent);
    return StudyTimeTracker(
      child: MaterialApp.router(
        onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ref.watch(themeModeProvider),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        // 기기 언어가 한국어 · 영어가 아니면 한국어로 보인다 (기본은 알파벳순 첫 언어인 영어).
        localeResolutionCallback: (locale, supported) => supported.firstWhere(
          (s) => s.languageCode == locale?.languageCode,
          orElse: () => const Locale('ko'),
        ),
        routerConfig: ref.watch(routerProvider),
        debugShowCheckedModeBanner: false,
        // 상태 표시줄은 투명하게 두고 아이콘 색만 테마에 맞춘다 (흰 바가 위까지 이어 보이게).
        builder: (context, child) {
          final dark = Theme.of(context).brightness == Brightness.dark;
          return AnnotatedRegion<SystemUiOverlayStyle>(
            value:
                (dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
                    .copyWith(statusBarColor: Colors.transparent),
            child: child!,
          );
        },
      ),
    );
  }
}
