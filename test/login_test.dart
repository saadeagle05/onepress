import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onepress/app/router.dart';
import 'package:onepress/app/theme.dart';
import 'package:onepress/data/auth.dart';
import 'package:onepress/features/home/home_screen.dart';
import 'package:onepress/features/login/login_screen.dart';
import 'package:onepress/main.dart';

/// The model animates forever, so pump fixed frames instead of settling.
Future<void> _frames(WidgetTester tester, [int count = 4]) async {
  for (var i = 0; i < count; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
}

Future<ProviderContainer> _open(WidgetTester tester, double width) async {
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final container = ProviderContainer();
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const OnePressApp()),
  );
  // The app opens straight on Home: there is no splash delay.
  await tester.pump();
  await _frames(tester);
  expect(find.byType(HomeScreen), findsOneWidget);
  expect(
    container.read(routerProvider).routerDelegate.currentConfiguration.uri.path,
    Routes.home,
  );
  // Logging in is optional; open it the way a guest would.
  container.read(routerProvider).go(Routes.login);
  await _frames(tester);
  return container;
}

void main() {
  OPTheme.useGoogleFonts = false;

  test('validators', () {
    expect(AuthValidators.email(''), isNotNull);
    expect(AuthValidators.email('nope'), isNotNull);
    expect(AuthValidators.email('a@b.co'), isNull);
    expect(AuthValidators.password('short', creating: true), isNotNull);
    expect(AuthValidators.password('short', creating: false), isNull);
    expect(AuthValidators.name('  '), isNotNull);
  });

  for (final width in [360.0, 768.0, 1440.0]) {
    testWidgets(
      'app opens on home, then login, and lays out at ${width.toInt()}px',
      (tester) async {
        await _open(tester, width);
        expect(find.byType(LoginScreen), findsOneWidget);
        expect(find.text('Log in to OnePress.'), findsOneWidget);

        // Switch to Create account: the name field appears.
        await tester.tap(find.text('Create account').first);
        await _frames(tester, 2);
        expect(find.text('Create your account.'), findsOneWidget);
        expect(find.text('Name'), findsOneWidget);

        // Let a few look changes play through.
        await _frames(tester, 20);
      },
    );
  }

  testWidgets('login page links to the separate admin sign-in', (tester) async {
    final container = await _open(tester, 1440);
    tester.view.physicalSize = const Size(1440, 1400);
    await _frames(tester, 2);
    final link = find.text('Admin sign-in');
    expect(link, findsOneWidget);
    // Scrolling it into view starts its fade-in; tap once that is done.
    await tester.ensureVisible(link);
    await _frames(tester);
    await tester.tap(link);
    await tester.pump();
    expect(
      container
          .read(routerProvider)
          .routerDelegate
          .currentConfiguration
          .uri
          .path,
      Routes.adminLogin,
    );
  });

  testWidgets('empty submit shows errors and stays on login', (tester) async {
    await _open(tester, 1440);
    await tester.tap(find.widgetWithText(FilledButton, 'Log in'));
    await _frames(tester, 2);
    expect(find.text('Enter your email address.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('valid log in goes home', (tester) async {
    final container = await _open(tester, 1440);
    await tester.enterText(find.byType(TextField).at(0), 'sara@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'secret');
    await tester.tap(find.widgetWithText(FilledButton, 'Log in'));
    await _frames(tester, 5);
    expect(container.read(authProvider)?.email, 'sara@example.com');
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('no Skip and no guest button: an account is the only way in', (
    tester,
  ) async {
    for (final width in [360.0, 1440.0]) {
      final container = await _open(tester, width);
      expect(find.text('Skip'), findsNothing);
      expect(find.text('Skip for now'), findsNothing);
      expect(find.text('Continue as guest'), findsNothing);
      expect(container.read(authProvider), isNull);
      expect(find.byType(LoginScreen), findsOneWidget);
    }
  });

  testWidgets('continue with Google signs in and goes home', (tester) async {
    final container = await _open(tester, 360);
    await tester.ensureVisible(find.text('Continue with Google'));
    await tester.tap(find.text('Continue with Google'));
    await _frames(tester, 5);
    final user = container.read(authProvider)!;
    expect(user.isGuest, isFalse);
    expect(user.uid, 'mock-google');
    expect(find.byType(HomeScreen), findsOneWidget);
  });
}
