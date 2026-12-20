import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../app/tokens.dart';
import '../../l10n/l10n.dart';
import '../../ui/components/components.dart';
import '../core/admin_session.dart';
import '../core/format.dart';

/// Admin sign-in: email + password or Google, then the 6-digit code for
/// accounts with two-step verification. Five wrong passwords lock the
/// account for 15 minutes (checked on the server).
class AdminLoginPage extends ConsumerStatefulWidget {
  const AdminLoginPage({super.key, this.session, this.needsMfaAgain = false});

  /// Signed in but not allowed in (no role, or locked); null when signed out.
  final AdminSession? session;
  final bool needsMfaAgain;

  @override
  ConsumerState<AdminLoginPage> createState() => _AdminLoginPageState();
}

class _AdminLoginPageState extends ConsumerState<AdminLoginPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _code = TextEditingController();
  final _confirm = TextEditingController();
  MfaChallenge? _challenge;
  String? _error;

  /// A message that isn't an error ("we've emailed you a link").
  String? _notice;

  /// Showing the form that creates a login, not the one that signs in.
  bool _creating = false;
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _code.dispose();
    _confirm.dispose();
    super.dispose();
  }

  String _message(AdminSignInException e) {
    final l = context.l10n;
    return switch (e.error) {
      AdminSignInError.wrongPassword => l.admLoginWrong,
      AdminSignInError.locked =>
        e.lockedUntil == null
            ? l.admLoginTooMany
            : l.admLoginLockedUntil(
                AdminFormat.of(context).time(e.lockedUntil),
              ),
      AdminSignInError.notAdmin => l.admLoginNotAdmin,
      AdminSignInError.emailInUse => l.admLoginEmailInUse,
      AdminSignInError.weakPassword => l.admLoginPasswordShort,
      AdminSignInError.invalidEmail => l.admLoginEmailInvalid,
      AdminSignInError.mfaCode => l.admLoginBadCode,
      AdminSignInError.network => l.admLoginNetwork,
      AdminSignInError.cancelled => '',
      AdminSignInError.unknown => l.admLoginUnknown,
    };
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
    });
    try {
      await action();
    } on MfaChallenge catch (c) {
      setState(() => _challenge = c);
    } on AdminSignInException catch (e) {
      final m = _message(e);
      setState(() => _error = m.isEmpty ? null : m);
    } catch (_) {
      setState(() => _error = context.l10n.admLoginUnknown);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _forgotPassword() async {
    final l = context.l10n;
    final email = _email.text.trim();
    if (!email.contains('@')) {
      setState(() {
        _notice = null;
        _error = l.admLoginResetNeedEmail;
      });
      return;
    }
    await _run(() async {
      await ref.read(adminAuthProvider).sendPasswordReset(email);
      if (mounted) setState(() => _notice = l.admLoginResetSent(email));
    });
  }

  void _showCreate(bool creating) => setState(() {
    _creating = creating;
    _error = null;
    _notice = null;
    _password.clear();
    _confirm.clear();
  });

  Future<void> _createAccount() async {
    final l = context.l10n;
    final email = _email.text.trim();
    final problem = !email.contains('@')
        ? l.admLoginEmailInvalid
        : _password.text.length < 8
        ? l.admLoginPasswordShort
        : _password.text != _confirm.text
        ? l.admLoginPasswordMismatch
        : null;
    if (problem != null) {
      setState(() {
        _notice = null;
        _error = problem;
      });
      return;
    }
    // On success the new account is signed in, and this page shows that it
    // has no admin access yet.
    await _run(
      () => ref.read(adminAuthProvider).createAccount(email, _password.text),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final op = context.op;
    final auth = ref.read(adminAuthProvider);
    final s = widget.session;

    Widget content;
    if (s != null && (!s.isAdmin || s.locked)) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            s.locked
                ? l.admLoginLockedUntil(
                    AdminFormat.of(context).time(s.lockedUntil),
                  )
                : l.admLoginNotAdmin,
            style: context.text.bodyLarge,
          ),
          const SizedBox(height: OPSpace.sm),
          Text(
            s.email,
            style: context.text.bodySmall!.copyWith(color: op.muted),
          ),
          if (!s.locked) ...[
            const SizedBox(height: OPSpace.md),
            Text(l.admLoginNotAdminHint, style: context.text.bodySmall),
          ],
          const SizedBox(height: OPSpace.xl),
          OPButton(label: l.admSignOut, expand: true, onPressed: auth.signOut),
        ],
      );
    } else if (_challenge != null) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.admMfaEnterCode, style: context.text.bodyLarge),
          const SizedBox(height: OPSpace.lg),
          OPTextField(
            label: l.admMfaCode,
            controller: _code,
            keyboardType: TextInputType.number,
            autofocus: true,
            autofillHints: const [AutofillHints.oneTimeCode],
            prefixIcon: OPIcons.lock,
            onSubmitted: (_) =>
                _run(() => auth.resolveMfa(_challenge!, _code.text)),
          ),
          const SizedBox(height: OPSpace.lg),
          OPButton(
            label: l.admVerify,
            expand: true,
            state: _busy ? OPButtonState.loading : OPButtonState.idle,
            onPressed: _busy
                ? null
                : () => _run(() => auth.resolveMfa(_challenge!, _code.text)),
          ),
          if (_challenge!.totp == null) ...[
            const SizedBox(height: OPSpace.md),
            Text(l.admMfaNoApp, style: context.text.bodySmall),
          ],
        ],
      );
    } else if (_creating) {
      content = AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.admLoginCreateIntro, style: context.text.bodyMedium),
            const SizedBox(height: OPSpace.lg),
            OPTextField(
              label: l.admEmail,
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              prefixIcon: OPIcons.mail,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: OPSpace.lg),
            OPTextField(
              label: l.admPassword,
              controller: _password,
              password: true,
              autofillHints: const [AutofillHints.newPassword],
              prefixIcon: OPIcons.lock,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: OPSpace.lg),
            OPTextField(
              label: l.admLoginConfirmPassword,
              controller: _confirm,
              password: true,
              autofillHints: const [AutofillHints.newPassword],
              prefixIcon: OPIcons.lock,
              onSubmitted: (_) => _createAccount(),
            ),
            const SizedBox(height: OPSpace.xl),
            OPButton(
              label: l.admLoginCreateButton,
              expand: true,
              state: _busy ? OPButtonState.loading : OPButtonState.idle,
              onPressed: _busy ? null : _createAccount,
            ),
            const SizedBox(height: OPSpace.sm),
            OPButton(
              label: l.admLoginBackToSignIn,
              variant: OPButtonVariant.ghost,
              expand: true,
              onPressed: _busy ? null : () => _showCreate(false),
            ),
          ],
        ),
      );
    } else {
      content = AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.needsMfaAgain) ...[
              Text(l.admLoginNeedMfa, style: context.text.bodyMedium),
              const SizedBox(height: OPSpace.lg),
            ],
            OPTextField(
              label: l.admEmail,
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              prefixIcon: OPIcons.mail,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: OPSpace.lg),
            OPTextField(
              label: l.admPassword,
              controller: _password,
              password: true,
              autofillHints: const [AutofillHints.password],
              prefixIcon: OPIcons.lock,
              onSubmitted: (_) => _run(
                () => auth.signInWithPassword(_email.text, _password.text),
              ),
            ),
            const SizedBox(height: OPSpace.xl),
            OPButton(
              label: l.admSignIn,
              expand: true,
              state: _busy ? OPButtonState.loading : OPButtonState.idle,
              onPressed: _busy
                  ? null
                  : () => _run(
                      () =>
                          auth.signInWithPassword(_email.text, _password.text),
                    ),
            ),
            const SizedBox(height: OPSpace.sm),
            // Email and password only: the admin has no Google sign-in.
            // This is also how an account made with Google gets a password.
            OPButton(
              label: l.loginForgotPassword,
              variant: OPButtonVariant.ghost,
              expand: true,
              onPressed: _busy ? null : _forgotPassword,
            ),
            OPButton(
              label: l.admLoginCreate,
              variant: OPButtonVariant.ghost,
              expand: true,
              onPressed: _busy ? null : () => _showCreate(true),
            ),
            // Local preview only (see adminSkipSignInProvider).
            if (ref.watch(adminSkipSignInProvider) case final skip?) ...[
              const SizedBox(height: OPSpace.xl),
              OPButton(
                label: l.admSkipSignIn,
                variant: OPButtonVariant.secondary,
                expand: true,
                onPressed: _busy ? null : skip,
              ),
              const SizedBox(height: OPSpace.sm),
              Text(
                l.admSkipSignInNote,
                textAlign: TextAlign.center,
                style: context.text.bodySmall!.copyWith(color: op.muted),
              ),
            ],
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: op.background,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(OPSpace.xl),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: OPCard(
              padding: const EdgeInsets.all(OPSpace.xxl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(child: OPLogo(size: 30)),
                  const SizedBox(height: OPSpace.xl),
                  Semantics(
                    header: true,
                    child: Text(
                      l.admLoginTitle,
                      textAlign: TextAlign.center,
                      style: context.text.headlineSmall,
                    ),
                  ),
                  const SizedBox(height: OPSpace.xs),
                  Text(
                    l.admLoginSubtitle,
                    textAlign: TextAlign.center,
                    style: context.text.bodySmall!.copyWith(color: op.muted),
                  ),
                  const SizedBox(height: OPSpace.xl),
                  if (_error != null) ...[
                    Semantics(
                      liveRegion: true,
                      child: Container(
                        padding: const EdgeInsets.all(OPSpace.md),
                        decoration: BoxDecoration(
                          color: op.tint,
                          borderRadius: OPRadius.mediumAll,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.error_outline_rounded,
                              color: op.primary,
                              size: 18,
                            ),
                            const SizedBox(width: OPSpace.sm),
                            Expanded(
                              child: Text(
                                _error!,
                                style: context.text.bodySmall,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: OPSpace.lg),
                  ],
                  if (_notice != null) ...[
                    Semantics(
                      liveRegion: true,
                      child: Container(
                        padding: const EdgeInsets.all(OPSpace.md),
                        decoration: BoxDecoration(
                          color: op.background,
                          borderRadius: OPRadius.mediumAll,
                          border: Border.all(color: op.border),
                        ),
                        child: Row(
                          children: [
                            Icon(OPIcons.mail, color: op.ink, size: 18),
                            const SizedBox(width: OPSpace.sm),
                            Expanded(
                              child: Text(
                                _notice!,
                                style: context.text.bodySmall,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: OPSpace.lg),
                  ],
                  content,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
