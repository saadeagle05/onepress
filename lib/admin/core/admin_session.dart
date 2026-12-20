import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/local_store.dart';
import '../../data/preferences.dart';
import 'roles.dart';

/// Who is signed in to the admin panel, read from their ID token.
@immutable
class AdminSession {
  const AdminSession({
    required this.uid,
    required this.email,
    required this.name,
    required this.role,
    required this.mfaEnrolled,
    required this.signedInWithMfa,
    required this.mfaGraceUntil,
    required this.lockedUntil,
  });

  final String uid;
  final String email;
  final String name;

  /// Null when the account has no admin role.
  final AdminRole? role;

  /// The account has a second step set up (an authenticator app).
  final bool mfaEnrolled;

  /// This sign-in used the second step.
  final bool signedInWithMfa;

  /// Set by tool/admin/make_owner.mjs so a new owner can get in once to set
  /// up MFA. After this time the rules refuse owners/managers without MFA.
  final DateTime? mfaGraceUntil;

  /// Too many failed sign-ins: locked until this time.
  final DateTime? lockedUntil;

  bool get isAdmin => role != null;

  bool get locked =>
      lockedUntil != null && lockedUntil!.isAfter(DateTime.now());

  bool get inMfaGrace =>
      mfaGraceUntil != null && mfaGraceUntil!.isAfter(DateTime.now());

  /// Owners and managers must have used MFA (or be in their grace period);
  /// the security rules check the same thing.
  bool get mfaSatisfied =>
      role == null || !role!.needsMfa || signedInWithMfa || inMfaGrace;

  /// Shown the MFA set-up page before anything else.
  bool get mustEnrollMfa =>
      role != null && role!.needsMfa && !mfaEnrolled && !inMfaGrace;

  bool canRead(AdminArea a) => role?.canRead(a) ?? false;
  bool canWrite(AdminArea a) => role?.canWrite(a) ?? false;
}

DateTime? _millis(Object? v) =>
    v is num ? DateTime.fromMillisecondsSinceEpoch(v.toInt()) : null;

Future<AdminSession> sessionFor(fb.User user, {bool refresh = false}) async {
  final token = await user.getIdTokenResult(refresh);
  final claims = token.claims ?? const {};
  final firebase = claims['firebase'];
  final enrolled = await user.multiFactor.getEnrolledFactors();
  return AdminSession(
    uid: user.uid,
    email: user.email ?? '',
    name: user.displayName ?? (user.email ?? '').split('@').first,
    role: AdminRole.parse(claims['role']),
    mfaEnrolled: enrolled.isNotEmpty,
    signedInWithMfa:
        firebase is Map && firebase['sign_in_second_factor'] != null,
    mfaGraceUntil: _millis(claims['mfaGraceUntil']),
    lockedUntil: _millis(claims['lockedUntil']),
  );
}

/// A "Skip sign-in" action for the sign-in page. Only the local admin
/// preview (tool/admin_preview.dart, sample data, never deployed) sets it;
/// on the website it stays null, so the website has no way past sign-in.
final adminSkipSignInProvider = Provider<void Function()?>((ref) => null);

/// The signed-in admin, or null when nobody is signed in. Follows token
/// refreshes, so a role change shows after the next refresh.
final adminSessionProvider = StreamProvider<AdminSession?>((ref) {
  return fb.FirebaseAuth.instance.idTokenChanges().asyncMap(
    (u) => u == null ? null : sessionFor(u),
  );
});

/// Callable Cloud Functions in europe-west1 (functions/src/admin).
final functionsProvider = Provider<FirebaseFunctions>(
  (ref) => FirebaseFunctions.instanceFor(region: 'europe-west1'),
);

final firestoreProvider = Provider<FirebaseFirestore>(
  (ref) => FirebaseFirestore.instance,
);

/// "phone", "tablet" or "computer", from the screen size.
String deviceKind(BuildContext context) {
  final w = MediaQuery.sizeOf(context).shortestSide;
  if (w < 600) return 'phone';
  if (w < 900) return 'tablet';
  return 'computer';
}

// ── Per-admin preferences: theme and language ─────────────────────────────

@immutable
class AdminPrefs {
  const AdminPrefs({this.theme = ThemeMode.light, this.language});
  final ThemeMode theme;

  /// Null: follow the shop's language.
  final AppLanguage? language;

  Map<String, Object?> toJson() => {
    'theme': theme.name,
    'language': language?.name,
  };

  static AdminPrefs fromJson(Object? json) {
    final m = jsonAs<Map<String, dynamic>>(json) ?? const {};
    return AdminPrefs(
      theme: enumByName(ThemeMode.values, m['theme']) ?? ThemeMode.light,
      language: enumByName(AppLanguage.values, m['language']),
    );
  }
}

/// Theme and language for the signed-in admin, kept in this browser and in
/// `admins/{uid}.prefs`, so each admin keeps their own.
class AdminPrefsController extends Notifier<AdminPrefs> {
  String? get _uid => ref.watch(adminSessionProvider).value?.uid;

  String _key(String uid) => 'admin.prefs.$uid';

  @override
  AdminPrefs build() {
    final uid = _uid;
    if (uid == null) return const AdminPrefs();
    final local = ref.read(localStoreProvider).read(_key(uid));
    if (local == null) unawaited(_loadRemote(uid));
    return AdminPrefs.fromJson(local);
  }

  Future<void> _loadRemote(String uid) async {
    try {
      final doc = await ref
          .read(firestoreProvider)
          .collection('admins')
          .doc(uid)
          .get();
      final prefs = doc.data()?['prefs'];
      if (prefs != null) state = AdminPrefs.fromJson(prefs);
    } catch (_) {
      // Offline or no admins doc yet: keep the defaults.
    }
  }

  void _save(AdminPrefs prefs) {
    state = prefs;
    final uid = _uid;
    if (uid == null) return;
    ref.read(localStoreProvider).write(_key(uid), prefs.toJson());
    unawaited(
      ref
          .read(firestoreProvider)
          .collection('admins')
          .doc(uid)
          .set({'prefs': prefs.toJson()}, SetOptions(merge: true))
          .catchError((_) {}),
    );
  }

  void setTheme(ThemeMode mode) =>
      _save(AdminPrefs(theme: mode, language: state.language));

  void setLanguage(AppLanguage language) =>
      _save(AdminPrefs(theme: state.theme, language: language));
}

final adminPrefsProvider = NotifierProvider<AdminPrefsController, AdminPrefs>(
  AdminPrefsController.new,
);

/// The language the panel shows in.
final adminLanguageProvider = Provider<AppLanguage>((ref) {
  return ref.watch(adminPrefsProvider).language ??
      ref.watch(preferencesProvider).language;
});

// ── Sign-in ───────────────────────────────────────────────────────────────

/// Why an admin sign-in didn't go through.
enum AdminSignInError {
  wrongPassword,
  locked,
  notAdmin,
  emailInUse,
  weakPassword,
  invalidEmail,
  mfaCode,
  network,
  cancelled,
  unknown,
}

class AdminSignInException implements Exception {
  const AdminSignInException(this.error, {this.lockedUntil});
  final AdminSignInError error;
  final DateTime? lockedUntil;
}

/// What the second-step screen needs after a correct password.
class MfaChallenge {
  MfaChallenge(this.resolver);
  final fb.MultiFactorResolver resolver;

  /// The authenticator-app factor, if the account has one.
  fb.MultiFactorInfo? get totp =>
      resolver.hints.where((h) => h.factorId == 'totp').firstOrNull;
}

class AdminAuth {
  AdminAuth(this._functions);

  final FirebaseFunctions _functions;
  fb.FirebaseAuth get _auth => fb.FirebaseAuth.instance;

  /// Asks the server whether [email] is locked after too many failures.
  Future<DateTime?> lockedUntil(String email) async {
    try {
      final res = await _functions.httpsCallable('adminLoginCheck').call({
        'email': email.trim().toLowerCase(),
      });
      return _millis((res.data as Map?)?['lockedUntil']);
    } catch (_) {
      // Functions not deployed yet: the claim check below still applies.
      return null;
    }
  }

  Future<void> _reportFailure(String email, String reason) async {
    try {
      await _functions.httpsCallable('adminLoginFailed').call({
        'email': email.trim().toLowerCase(),
        'reason': reason,
      });
    } catch (_) {}
  }

  /// Signs in with email and password. Throws [MfaChallenge] when the
  /// account needs its second step, or [AdminSignInException].
  Future<void> signInWithPassword(String email, String password) async {
    final until = await lockedUntil(email);
    if (until != null && until.isAfter(DateTime.now())) {
      throw AdminSignInException(AdminSignInError.locked, lockedUntil: until);
    }
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on fb.FirebaseAuthMultiFactorException catch (e) {
      throw MfaChallenge(e.resolver);
    } on fb.FirebaseAuthException catch (e) {
      throw await _failed(email, e);
    }
  }

  /// Creates a login with [email] and [password] and signs it in. The new
  /// account has no role, so it can't enter the admin until an owner gives
  /// it one. Its address is emailed a link to confirm it: two-step
  /// verification can only be set up on a confirmed address.
  Future<void> createAccount(String email, String password) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      try {
        await cred.user?.sendEmailVerification();
      } catch (_) {}
    } on fb.FirebaseAuthException catch (e) {
      throw AdminSignInException(switch (e.code) {
        'email-already-in-use' => AdminSignInError.emailInUse,
        'weak-password' => AdminSignInError.weakPassword,
        'invalid-email' => AdminSignInError.invalidEmail,
        _ => _errorFor(e.code),
      });
    }
  }

  /// Emails [email] a link to choose a password, if it has an account. An
  /// account made with Google has no password until its owner sets one this
  /// way. Says nothing about whether the address has an account.
  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on fb.FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') return;
      throw AdminSignInException(_errorFor(e.code));
    }
  }

  /// Finishes a sign-in with the 6-digit code from the authenticator app.
  Future<void> resolveMfa(MfaChallenge challenge, String code) async {
    final factor = challenge.totp;
    if (factor == null) {
      throw const AdminSignInException(AdminSignInError.mfaCode);
    }
    try {
      final assertion = await fb.TotpMultiFactorGenerator.getAssertionForSignIn(
        factor.uid,
        code.trim(),
      );
      await challenge.resolver.resolveSignIn(assertion);
    } on fb.FirebaseAuthException catch (e) {
      if (e.code == 'invalid-verification-code' ||
          e.code == 'missing-code' ||
          e.code == 'invalid-code') {
        throw const AdminSignInException(AdminSignInError.mfaCode);
      }
      throw AdminSignInException(_errorFor(e.code));
    }
  }

  Future<AdminSignInException> _failed(
    String email,
    fb.FirebaseAuthException e,
  ) async {
    final error = _errorFor(e.code);
    if (error == AdminSignInError.wrongPassword && email.isNotEmpty) {
      await _reportFailure(email, e.code);
    }
    return AdminSignInException(error);
  }

  static AdminSignInError _errorFor(String code) => switch (code) {
    'wrong-password' ||
    'invalid-credential' ||
    'invalid-login-credentials' ||
    'user-not-found' ||
    'invalid-email' => AdminSignInError.wrongPassword,
    'too-many-requests' => AdminSignInError.locked,
    'network-request-failed' => AdminSignInError.network,
    _ => AdminSignInError.unknown,
  };

  /// Records this sign-in (login history, country, device) on the server.
  Future<void> startSession(String device) async {
    try {
      await _functions.httpsCallable('adminSessionStart').call({
        'device': device,
      });
    } catch (_) {}
  }

  Future<void> signOut() => _auth.signOut();

  // ── MFA enrolment (authenticator app, TOTP) ──

  Future<fb.TotpSecret> startTotpEnrollment() async {
    final user = _auth.currentUser!;
    final session = await user.multiFactor.getSession();
    return fb.TotpMultiFactorGenerator.generateSecret(session);
  }

  Future<void> finishTotpEnrollment(fb.TotpSecret secret, String code) async {
    final assertion =
        await fb.TotpMultiFactorGenerator.getAssertionForEnrollment(
          secret,
          code.trim(),
        );
    await _auth.currentUser!.multiFactor.enroll(
      assertion,
      displayName: 'Authenticator app',
    );
  }
}

final adminAuthProvider = Provider<AdminAuth>(
  (ref) => AdminAuth(ref.watch(functionsProvider)),
);

// ── Signing out after 30 minutes without activity ────────────────────────

/// Signs the admin out after [timeout] with no pointer or key activity.
/// The last activity time is kept in the browser too, so closing the tab
/// and coming back an hour later also asks for a new sign-in.
class AdminIdleGuard {
  AdminIdleGuard(this._store, this._onTimeout);

  static const timeout = Duration(minutes: 30);
  static const _key = 'admin.lastActivity';

  final LocalStore _store;
  final VoidCallback _onTimeout;
  Timer? _timer;
  DateTime _last = DateTime.now();

  /// True if the stored last activity is older than [timeout].
  bool get expiredSinceLastVisit {
    final stored = _store.read(_key);
    if (stored is! num) return false;
    return DateTime.now().difference(
          DateTime.fromMillisecondsSinceEpoch(stored.toInt()),
        ) >
        timeout;
  }

  void start() {
    _last = DateTime.now();
    _persist();
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (DateTime.now().difference(_last) > timeout) {
        stop();
        _onTimeout();
      }
    });
  }

  void activity() {
    final now = DateTime.now();
    // Writing on every mouse move would be wasteful: once a minute is plenty.
    if (now.difference(_last) > const Duration(minutes: 1)) {
      _last = now;
      _persist();
    } else {
      _last = now;
    }
  }

  void _persist() => _store.write(_key, _last.millisecondsSinceEpoch);

  /// Forgets the stored last activity. Called when the timeout signs the
  /// admin out, so the next sign-in starts fresh instead of being treated
  /// as "away too long" and signed straight out again.
  void clear() => _store.write(_key, null);

  void stop() {
    _timer?.cancel();
    _timer = null;
  }
}
