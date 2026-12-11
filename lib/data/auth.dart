import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../l10n/l10n.dart';
import 'local_store.dart';
import 'site_content.dart';

/// The signed-in shopper. Guests have no email.
///
/// [name] is stored data: the guest's 'Guest' and an empty name (when one
/// couldn't be read from the email) are shown with [displayName] instead.
class AppUser {
  const AppUser({required this.name, this.email, this.uid});

  const AppUser.guest() : name = 'Guest', email = null, uid = null;

  final String name;
  final String? email;

  /// The account's id in Firebase. Their data is kept in `users/<uid>`.
  /// Null for guests.
  final String? uid;

  bool get isGuest => email == null;

  /// The name to show: translated 'Guest' for guests, 'Shopper' when there
  /// is no name.
  String displayName(AppLocalizations l) {
    if (isGuest) return l.accountGuestName;
    return name.trim().isEmpty ? l.accountShopperName : name;
  }

  Map<String, Object?> toJson() => {'name': name, 'email': email, 'uid': uid};
}

/// Why a log in, sign up or password reset didn't go through.
enum AuthError {
  /// The email and password don't match an account.
  wrongCredentials,

  /// Sign up with an email that already has an account.
  emailInUse,

  /// The password is too easy to guess.
  weakPassword,

  /// The email address was refused as badly formed.
  invalidEmail,

  /// Too many tries in a row; wait a moment.
  tooManyRequests,

  /// No connection.
  network,

  /// The account was turned off.
  disabled,

  /// The shopper closed the Google window. Not an error to show.
  cancelled,

  /// Google sign-in isn't set up for this build (see docs/google-sign-in.md).
  googleUnavailable,

  /// Anything else.
  unknown;

  /// The message shown to the shopper, in their language.
  String message(AppLocalizations l) => switch (this) {
    wrongCredentials => l.authErrorWrongCredentials,
    emailInUse => l.authErrorEmailInUse,
    weakPassword => l.authErrorWeakPassword,
    invalidEmail => l.loginErrorEmailInvalid,
    tooManyRequests => l.authErrorTooManyRequests,
    network => l.authErrorNetwork,
    disabled => l.authErrorDisabled,
    cancelled => l.authErrorUnknown,
    googleUnavailable => l.authErrorGoogleUnavailable,
    unknown => l.authErrorUnknown,
  };
}

/// Thrown when a log in, sign up or reset can't go through.
class AuthException implements Exception {
  const AuthException(this.error);
  final AuthError error;

  /// The message for the shopper, in their language.
  String message(AppLocalizations l) => error.message(l);

  @override
  String toString() => 'AuthException(${error.name})';
}

/// Where accounts live. The app uses [FirebaseAuthBackend]; tests and the
/// default provider use [MockAuthBackend], which accepts anything.
abstract interface class AuthBackend {
  /// The signed-in account, or null when nobody is signed in. Fires once
  /// the saved session has been checked, then on every change.
  Stream<AppUser?> userChanges();

  Future<AppUser> logIn({required String email, required String password});

  Future<AppUser> signUp({
    required String name,
    required String email,
    required String password,
  });

  /// Signs in with a Google account, creating the OnePress account on the
  /// first time. Throws [AuthError.cancelled] when the shopper closes it.
  Future<AppUser> signInWithGoogle();

  Future<void> sendPasswordReset(String email);

  Future<void> logOut();
}

/// Accepts any well-formed details after [latency], so loading states can
/// be seen. Nothing leaves the device.
class MockAuthBackend implements AuthBackend {
  MockAuthBackend({this.latency = const Duration(milliseconds: 700)});

  final Duration latency;

  @override
  Stream<AppUser?> userChanges() => const Stream.empty();

  @override
  Future<AppUser> logIn({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(latency);
    return AppUser(
      name: nameFromEmail(email),
      email: email.trim(),
      uid: 'mock-${email.trim().toLowerCase()}',
    );
  }

  @override
  Future<AppUser> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(latency);
    return AppUser(
      name: name.trim(),
      email: email.trim(),
      uid: 'mock-${email.trim().toLowerCase()}',
    );
  }

  @override
  Future<AppUser> signInWithGoogle() async {
    await Future<void>.delayed(latency);
    return const AppUser(
      name: 'Google Shopper',
      email: 'shopper@gmail.com',
      uid: 'mock-google',
    );
  }

  @override
  Future<void> sendPasswordReset(String email) => Future<void>.delayed(latency);

  @override
  Future<void> logOut() async {}
}

/// Real accounts, with Firebase Authentication: email and password, and
/// Google. On the web Google opens Firebase's own popup; on Android and iOS
/// the google_sign_in plugin shows the system account picker and Firebase
/// signs in with its token.
class FirebaseAuthBackend implements AuthBackend {
  FirebaseAuthBackend([fb.FirebaseAuth? auth])
    : _auth = auth ?? fb.FirebaseAuth.instance;

  final fb.FirebaseAuth _auth;

  /// google_sign_in must be set up once, before its first use.
  Future<void>? _googleReady;

  static AppUser _toUser(fb.User user) => AppUser(
    name: user.displayName ?? nameFromEmail(user.email ?? ''),
    email: user.email ?? '',
    uid: user.uid,
  );

  @override
  Stream<AppUser?> userChanges() =>
      _auth.userChanges().map((u) => u == null ? null : _toUser(u));

  @override
  Future<AppUser> logIn({required String email, required String password}) =>
      _guard(() async {
        final cred = await _auth.signInWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );
        return _toUser(cred.user!);
      });

  @override
  Future<AppUser> signUp({
    required String name,
    required String email,
    required String password,
  }) => _guard(() async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = cred.user!;
    await user.updateDisplayName(name.trim());
    return AppUser(
      name: name.trim(),
      email: user.email ?? email.trim(),
      uid: user.uid,
    );
  });

  @override
  Future<AppUser> signInWithGoogle() => _guard(() async {
    final fb.UserCredential cred;
    if (kIsWeb) {
      cred = await _auth.signInWithPopup(
        fb.GoogleAuthProvider()
          ..setCustomParameters({'prompt': 'select_account'}),
      );
    } else {
      // iOS needs its own client id (CLIENT_ID in GoogleService-Info.plist,
      // iosClientId in firebase_options.dart); Android reads its ids from
      // google-services.json.
      final iosClientId = defaultTargetPlatform == TargetPlatform.iOS
          ? _auth.app.options.iosClientId
          : null;
      if (defaultTargetPlatform == TargetPlatform.iOS && iosClientId == null) {
        throw const AuthException(AuthError.googleUnavailable);
      }
      await (_googleReady ??= GoogleSignIn.instance.initialize(
        clientId: iosClientId,
      ));
      final account = await GoogleSignIn.instance.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null) {
        throw const AuthException(AuthError.googleUnavailable);
      }
      cred = await _auth.signInWithCredential(
        fb.GoogleAuthProvider.credential(idToken: idToken),
      );
    }
    return _toUser(cred.user!);
  });

  @override
  Future<void> sendPasswordReset(String email) => _guard(() async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on fb.FirebaseAuthException catch (e) {
      // Don't tell strangers which emails have accounts.
      if (e.code != 'user-not-found') rethrow;
    }
  });

  @override
  Future<void> logOut() async {
    await _auth.signOut();
    // So the next Google sign-in asks which account, instead of quietly
    // reusing this one.
    if (_googleReady != null) {
      try {
        await GoogleSignIn.instance.signOut();
      } catch (_) {
        // Already signed out of Google: nothing to do.
      }
    }
  }

  static Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run();
    } on fb.FirebaseAuthException catch (e) {
      if (kDebugMode) debugPrint('Auth: ${e.code} ${e.message}');
      throw AuthException(errorForCode(e.code));
    } on GoogleSignInException catch (e) {
      if (kDebugMode) debugPrint('Google sign-in: ${e.code} ${e.description}');
      throw AuthException(googleError(e.code));
    }
  }

  /// Turns a google_sign_in error into an [AuthError].
  static AuthError googleError(GoogleSignInExceptionCode code) =>
      switch (code) {
        GoogleSignInExceptionCode.canceled ||
        GoogleSignInExceptionCode.interrupted => AuthError.cancelled,
        GoogleSignInExceptionCode.clientConfigurationError ||
        GoogleSignInExceptionCode.providerConfigurationError ||
        GoogleSignInExceptionCode.uiUnavailable => AuthError.googleUnavailable,
        _ => AuthError.unknown,
      };

  /// Turns a Firebase error code into an [AuthError].
  static AuthError errorForCode(String code) => switch (code) {
    'invalid-credential' ||
    'wrong-password' ||
    'user-not-found' ||
    'INVALID_LOGIN_CREDENTIALS' => AuthError.wrongCredentials,
    'email-already-in-use' => AuthError.emailInUse,
    'weak-password' => AuthError.weakPassword,
    'invalid-email' => AuthError.invalidEmail,
    'too-many-requests' => AuthError.tooManyRequests,
    'network-request-failed' => AuthError.network,
    'user-disabled' => AuthError.disabled,
    // The shopper closed Google's popup (web).
    'popup-closed-by-user' ||
    'cancelled-popup-request' ||
    'web-context-canceled' => AuthError.cancelled,
    // Google isn't turned on in Firebase, the popup was blocked, or this web
    // address isn't an authorised domain.
    'operation-not-allowed' ||
    'popup-blocked' ||
    'unauthorized-domain' ||
    'invalid-oauth-client-id' => AuthError.googleUnavailable,
    _ => AuthError.unknown,
  };
}

/// Overridden in `main` with [FirebaseAuthBackend]. Tests get the mock.
final authBackendProvider = Provider<AuthBackend>((ref) => MockAuthBackend());

/// Who is using the app: an account, a guest, or nobody yet (null).
///
/// The last shopper is remembered on the device so a reload skips login
/// straight away; the backend then confirms the account is still signed in
/// and signs it out here if not.
class AuthController extends Notifier<AppUser?> {
  @override
  AppUser? build() {
    final store = ref.watch(localStoreProvider);
    final backend = ref.watch(authBackendProvider);
    listenSelf((_, user) => store.write(StoreKeys.user, user?.toJson()));

    final sub = backend.userChanges().listen(_onBackendUser);
    ref.onDispose(sub.cancel);

    final saved = jsonAs<Map<String, dynamic>>(store.read(StoreKeys.user));
    final name = jsonAs<String>(saved?['name']);
    if (name == null) return null;
    return AppUser(
      name: name,
      email: jsonAs<String>(saved?['email']),
      uid: jsonAs<String>(saved?['uid']),
    );
  }

  void _onBackendUser(AppUser? user) {
    final current = state;
    if (user == null) {
      // Signed out elsewhere, or the session ran out. Guests stay guests.
      if (current != null && !current.isGuest) state = null;
      return;
    }
    // A fresh sign up fires before its name is set: keep the name we have.
    final sameAccount = current?.uid == user.uid;
    final name = sameAccount && current!.name.isNotEmpty
        ? current.name
        : user.name;
    if (sameAccount && current!.email == user.email && current.name == name) {
      return;
    }
    state = AppUser(name: name, email: user.email, uid: user.uid);
  }

  Future<void> logIn({required String email, required String password}) async {
    state = await ref
        .read(authBackendProvider)
        .logIn(email: email, password: password);
    _logSignIn('password');
  }

  /// Sign-in history for Admin → Sign-ins (no IP; device type only).
  void _logSignIn(String method) {
    final uid = state?.uid;
    if (uid != null) ref.read(analyticsProvider).signIn(uid, method);
  }

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    state = await ref
        .read(authBackendProvider)
        .signUp(name: name, email: email, password: password);
    _logSignIn('password');
  }

  /// Throws [AuthException]; [AuthError.cancelled] when the shopper closed
  /// the Google window.
  Future<void> signInWithGoogle() async {
    state = await ref.read(authBackendProvider).signInWithGoogle();
    _logSignIn('google.com');
  }

  Future<void> sendPasswordReset(String email) =>
      ref.read(authBackendProvider).sendPasswordReset(email);

  void continueAsGuest() => state = const AppUser.guest();

  void logOut() {
    final wasAccount = state != null && !state!.isGuest;
    state = null;
    if (wasAccount) unawaited(ref.read(authBackendProvider).logOut());
  }
}

/// A name from the part of [email] before the @: "sara.k@…" → "Sara".
/// Empty when there is none (screens then show a translated 'Shopper').
String nameFromEmail(String email) {
  final local = email.trim().split('@').first.split(RegExp(r'[._-]')).first;
  if (local.isEmpty) return '';
  return local[0].toUpperCase() + local.substring(1);
}

final authProvider = NotifierProvider<AuthController, AppUser?>(
  AuthController.new,
);

/// Form checks shared by the log in, sign up and reset forms. Each returns
/// an error message in [l10n]'s language (English when left out), or null
/// when the value is fine.
abstract final class AuthValidators {
  static final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');

  static AppLocalizations _l(AppLocalizations? l10n) =>
      l10n ?? lookupAppLocalizations(const Locale('en'));

  static String? name(String value, {AppLocalizations? l10n}) =>
      value.trim().isEmpty ? _l(l10n).loginErrorNameEmpty : null;

  static String? email(String value, {AppLocalizations? l10n}) {
    if (value.trim().isEmpty) return _l(l10n).loginErrorEmailEmpty;
    if (!_email.hasMatch(value.trim())) {
      return _l(l10n).loginErrorEmailInvalid;
    }
    return null;
  }

  static String? password(
    String value, {
    required bool creating,
    AppLocalizations? l10n,
  }) {
    if (value.isEmpty) return _l(l10n).loginErrorPasswordEmpty;
    if (creating && value.length < 8) {
      return _l(l10n).loginErrorPasswordShort;
    }
    return null;
  }
}
