import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onepress/admin/core/admin_session.dart';
import 'package:onepress/admin/pages/login_page.dart';
import 'package:onepress/app/theme.dart';
import 'package:onepress/l10n/app_localizations.dart';

/// Records what the sign-in page asks for, without Firebase.
class _FakeAuth implements AdminAuth {
  final resets = <String>[];

  @override
  Future<void> sendPasswordReset(String email) async => resets.add(email);

  final created = <(String, String)>[];

  @override
  Future<void> createAccount(String email, String password) async =>
      created.add((email, password));

  @override
  Future<void> signOut() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<_FakeAuth> _open(WidgetTester tester, {AdminSession? session}) async {
  tester.view.physicalSize = const Size(900, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final auth = _FakeAuth();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [adminAuthProvider.overrideWithValue(auth)],
      child: MaterialApp(
        theme: OPTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: AdminLoginPage(session: session),
      ),
    ),
  );
  await tester.pump();
  return auth;
}

void main() {
  OPTheme.useGoogleFonts = false;

  testWidgets('the admin signs in with email and password only', (
    tester,
  ) async {
    await _open(tester);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.textContaining('Google'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('"Forgot password?" asks for the email first', (tester) async {
    final auth = await _open(tester);
    await tester.tap(find.text('Forgot password?'));
    await tester.pump();
    expect(find.textContaining('Type your email above first'), findsOneWidget);
    expect(auth.resets, isEmpty);
  });

  testWidgets('"Forgot password?" emails a link to the typed address', (
    tester,
  ) async {
    final auth = await _open(tester);
    await tester.enterText(
      find.byType(EditableText).first,
      ' owner@example.com ',
    );
    await tester.tap(find.text('Forgot password?'));
    await tester.pump();
    await tester.pump();
    expect(auth.resets, ['owner@example.com']);
    expect(
      find.textContaining('If owner@example.com has an admin account'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  group('creating an admin account', () {
    Future<_FakeAuth> openCreate(WidgetTester tester) async {
      final auth = await _open(tester);
      await tester.tap(find.text('Create an admin account'));
      await tester.pump();
      expect(
        find.textContaining('An owner must give the account access'),
        findsOneWidget,
      );
      return auth;
    }

    Future<void> fill(
      WidgetTester tester,
      String email,
      String password,
      String again,
    ) async {
      final fields = find.byType(EditableText);
      await tester.enterText(fields.at(0), email);
      await tester.enterText(fields.at(1), password);
      await tester.enterText(fields.at(2), again);
      await tester.tap(find.text('Create account'));
      await tester.pump();
      await tester.pump();
    }

    testWidgets('refuses a short password', (tester) async {
      final auth = await openCreate(tester);
      await fill(tester, 'new@example.com', 'short', 'short');
      expect(find.textContaining('at least 8 characters'), findsOneWidget);
      expect(auth.created, isEmpty);
    });

    testWidgets('refuses two different passwords', (tester) async {
      final auth = await openCreate(tester);
      await fill(tester, 'new@example.com', 'long-enough-1', 'long-enough-2');
      expect(find.textContaining('not the same'), findsOneWidget);
      expect(auth.created, isEmpty);
    });

    testWidgets('creates the login with the typed email and password', (
      tester,
    ) async {
      final auth = await openCreate(tester);
      await fill(tester, ' new@example.com ', 'long-enough-1', 'long-enough-1');
      expect(auth.created, [('new@example.com', 'long-enough-1')]);
      expect(tester.takeException(), isNull);
    });

    testWidgets('"Back to sign in" returns to the sign-in form', (
      tester,
    ) async {
      await openCreate(tester);
      await tester.tap(find.text('Back to sign in'));
      await tester.pump();
      expect(find.text('Sign in'), findsOneWidget);
      expect(find.text('Repeat password'), findsNothing);
    });
  });

  testWidgets('an account with no role is told an owner must give access', (
    tester,
  ) async {
    await _open(
      tester,
      session: const AdminSession(
        uid: 'u1',
        email: 'new@example.com',
        name: 'New',
        role: null,
        mfaEnrolled: false,
        signedInWithMfa: false,
        mfaGraceUntil: null,
        lockedUntil: null,
      ),
    );
    expect(find.text('This account has no admin access.'), findsOneWidget);
    expect(find.text('new@example.com'), findsOneWidget);
    expect(
      find.textContaining('An owner has to give this account access'),
      findsOneWidget,
    );
    expect(find.text('Sign out'), findsOneWidget);
  });
}
