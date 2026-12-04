import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:translation_poc_app/app/router.dart';
import 'package:translation_poc_app/app/theme/app_theme.dart';
import 'package:translation_poc_app/l10n/app_localizations.dart';

import '../../fakes.dart';

void main() {
  testWidgets('받은 언어 용량은 받은 언어 목록 바로 밑, 받을 수 있는 언어 위에 있다', (tester) async {
    tester.view.physicalSize = const Size(412, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: fakeNativeOverrides(),
        child: MaterialApp.router(
          theme: AppTheme.light,
          locale: const Locale('ko'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: createRouter(initialLocation: AppRoutes.languages),
        ),
      ),
    );
    await tester.pumpAndSettle();

    double top(Finder finder) => tester.getTopLeft(finder).dy;
    final total = find.textContaining('받은 언어 용량');
    final installed = top(
      find.textContaining('받은 언어', findRichText: true).at(0),
    );
    final available = top(
      find.textContaining('받을 수 있는 언어', findRichText: true).last,
    );
    expect(top(total), greaterThan(installed));
    expect(top(total), lessThan(available));
  });
}
