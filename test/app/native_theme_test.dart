import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:translation_poc_app/app/app.dart';
import 'package:translation_poc_app/app/theme/theme_mode_provider.dart';
import 'package:translation_poc_app/features/settings/domain/entities/app_theme_choice.dart';

import '../fakes.dart';

void main() {
  testWidgets('저장해 둔 테마와 바꾼 테마를 네이티브 화면에도 넘긴다', (tester) async {
    SharedPreferences.setMockInitialValues({'theme_mode': 'dark'});
    final settings = FakeSettingsRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: fakeNativeOverrides(settings: settings),
        child: const App(),
      ),
    );
    await tester.pumpAndSettle();
    expect(settings.nativeTheme, AppThemeChoice.dark);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(App)),
    );
    await container.read(themeModeProvider.notifier).set(ThemeMode.system);
    await tester.pumpAndSettle();
    expect(settings.nativeTheme, AppThemeChoice.system);
  });
}
