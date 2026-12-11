import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onepress/app/router.dart';
import 'package:onepress/app/theme.dart';
import 'package:onepress/data/auth.dart';
import 'package:onepress/main.dart';

void main() {
  // No network in tests: use the default test font instead of Google Fonts.
  OPTheme.useGoogleFonts = false;

  for (final width in [360.0, 768.0, 1440.0]) {
    testWidgets('account works at ${width.toInt()}px', (tester) async {
      tester.view.physicalSize = Size(width, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final container = ProviderContainer();
      addTearDown(container.dispose);
      container.read(authProvider.notifier).state = const AppUser(
        name: 'Layla Haddad',
        email: 'layla@example.com',
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const OnePressApp(),
        ),
      );
      container.read(routerProvider).go(Routes.account);
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 500));
      }
      expect(find.text('Layla Haddad'), findsWidgets);

      // Dark mode switch re-themes the app.
      final darkRow = find.text('Dark mode');
      await tester.scrollUntilVisible(
        darkRow,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(darkRow);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(darkRow);
      await tester.pump(const Duration(milliseconds: 600));
      expect(container.read(themeModeProvider), ThemeMode.dark);

      // A settings panel opens and closes.
      final storesRow = find.text('Preferred stores');
      await tester.scrollUntilVisible(
        storesRow,
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(storesRow);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(storesRow);
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Trendyol'), findsWidgets);
      // Tap the dimmed area above the panel to close it.
      await tester.tapAt(const Offset(8, 8));
      await tester.pump(const Duration(milliseconds: 600));

      // Log out returns to the login screen.
      final logOut = find.text('Log out');
      await tester.scrollUntilVisible(
        logOut,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(logOut);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(logOut);
      await tester.pump(const Duration(milliseconds: 600));
      expect(container.read(authProvider), isNull);
      expect(container.read(routerProvider).state.uri.path, Routes.login);
      // Let the Login page's code finish loading (it loads on demand).
      await tester.pump(const Duration(milliseconds: 300));

      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
