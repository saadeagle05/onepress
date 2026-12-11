import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:onepress/data/auth.dart';
import 'package:onepress/data/local_store.dart';
import 'package:onepress/l10n/l10n.dart';

/// A backend the test drives: push account changes, or make calls fail.
class _FakeBackend implements AuthBackend {
  final changes = StreamController<AppUser?>.broadcast();
  AuthError? failWith;
  int logOuts = 0;

  Future<AppUser> _answer(AppUser user) async {
    if (failWith != null) throw AuthException(failWith!);
    return user;
  }

  @override
  Stream<AppUser?> userChanges() => changes.stream;

  @override
  Future<AppUser> logIn({required String email, required String password}) =>
      _answer(AppUser(name: 'Sara', email: email, uid: 'u1'));

  @override
  Future<AppUser> signUp({
    required String name,
    required String email,
    required String password,
  }) => _answer(AppUser(name: name, email: email, uid: 'u2'));

  @override
  Future<AppUser> signInWithGoogle() => _answer(
    const AppUser(name: 'Ayşe Yılmaz', email: 'ayse@gmail.com', uid: 'g1'),
  );

  @override
  Future<void> sendPasswordReset(String email) async {
    if (failWith != null) throw AuthException(failWith!);
  }

  @override
  Future<void> logOut() async => logOuts++;
}

void main() {
  late _FakeBackend backend;
  late MemoryStore store;

  ProviderContainer open() {
    final c = ProviderContainer(
      overrides: [
        authBackendProvider.overrideWithValue(backend),
        localStoreProvider.overrideWithValue(store),
      ],
    );
    addTearDown(c.dispose);
    c.read(authProvider); // start listening to the backend
    return c;
  }

  setUp(() {
    backend = _FakeBackend();
    store = MemoryStore();
  });

  test('log in keeps the account id and remembers it', () async {
    final c = open();
    await c
        .read(authProvider.notifier)
        .logIn(email: 'sara@example.com', password: 'secret12');
    expect(c.read(authProvider)?.uid, 'u1');
    expect(open().read(authProvider)?.uid, 'u1', reason: 'after a reload');
  });

  test('failures reach the screen as AuthException', () async {
    final c = open();
    backend.failWith = AuthError.wrongCredentials;
    await expectLater(
      c.read(authProvider.notifier).logIn(email: 'a@b.co', password: 'x'),
      throwsA(
        isA<AuthException>().having(
          (e) => e.error,
          'error',
          AuthError.wrongCredentials,
        ),
      ),
    );
    expect(c.read(authProvider), isNull);
  });

  test('a session that ran out signs the account out, not a guest', () async {
    final c = open();
    c.read(authProvider.notifier).continueAsGuest();
    backend.changes.add(null);
    await pumpEventQueue();
    expect(c.read(authProvider)?.isGuest, isTrue);

    await c
        .read(authProvider.notifier)
        .logIn(email: 'sara@example.com', password: 'secret12');
    backend.changes.add(null);
    await pumpEventQueue();
    expect(c.read(authProvider), isNull);
  });

  test('a new account keeps its name while Firebase catches up', () async {
    final c = open();
    await c
        .read(authProvider.notifier)
        .signUp(name: 'Layla', email: 'layla@example.com', password: 'x');
    // Firebase reports the new account before its name is saved.
    backend.changes.add(
      const AppUser(name: '', email: 'layla@example.com', uid: 'u2'),
    );
    await pumpEventQueue();
    expect(c.read(authProvider)?.name, 'Layla');
  });

  test('log out signs out of Firebase only for accounts', () async {
    final c = open();
    c.read(authProvider.notifier)
      ..continueAsGuest()
      ..logOut();
    expect(backend.logOuts, 0);
    await c
        .read(authProvider.notifier)
        .logIn(email: 'sara@example.com', password: 'secret12');
    c.read(authProvider.notifier).logOut();
    expect(c.read(authProvider), isNull);
    expect(backend.logOuts, 1);
  });

  test('Google sign-in signs in with the Google name and keeps it', () async {
    final c = open();
    await c.read(authProvider.notifier).signInWithGoogle();
    final user = c.read(authProvider)!;
    expect(user.name, 'Ayşe Yılmaz');
    expect(user.email, 'ayse@gmail.com');
    expect(user.uid, 'g1');
    expect(user.isGuest, isFalse);
    expect(store.read(StoreKeys.user), containsPair('uid', 'g1'));
  });

  test('a guest who closes the Google window stays a guest', () async {
    final c = open();
    c.read(authProvider.notifier).continueAsGuest();
    backend.failWith = AuthError.cancelled;
    await expectLater(
      c.read(authProvider.notifier).signInWithGoogle(),
      throwsA(
        isA<AuthException>().having((e) => e.error, 'error', AuthError.cancelled),
      ),
    );
    expect(c.read(authProvider)!.isGuest, isTrue);
  });

  test('Google errors map to cancelled or unavailable', () {
    expect(
      FirebaseAuthBackend.errorForCode('popup-closed-by-user'),
      AuthError.cancelled,
    );
    expect(
      FirebaseAuthBackend.errorForCode('operation-not-allowed'),
      AuthError.googleUnavailable,
    );
    expect(
      FirebaseAuthBackend.googleError(GoogleSignInExceptionCode.canceled),
      AuthError.cancelled,
    );
    expect(
      FirebaseAuthBackend.googleError(
        GoogleSignInExceptionCode.clientConfigurationError,
      ),
      AuthError.googleUnavailable,
    );
    expect(
      FirebaseAuthBackend.googleError(GoogleSignInExceptionCode.unknownError),
      AuthError.unknown,
    );
  });

  test('Firebase error codes map to messages in every language', () {
    expect(
      FirebaseAuthBackend.errorForCode('invalid-credential'),
      AuthError.wrongCredentials,
    );
    expect(
      FirebaseAuthBackend.errorForCode('email-already-in-use'),
      AuthError.emailInUse,
    );
    expect(
      FirebaseAuthBackend.errorForCode('network-request-failed'),
      AuthError.network,
    );
    expect(FirebaseAuthBackend.errorForCode('???'), AuthError.unknown);
    for (final code in ['en', 'tr', 'fa', 'ps', 'ar']) {
      final l = lookupAppLocalizations(Locale(code));
      for (final e in AuthError.values) {
        expect(e.message(l), isNotEmpty, reason: '$code ${e.name}');
      }
    }
  });
}
