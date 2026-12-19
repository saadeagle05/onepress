import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/motion.dart';
import '../../app/router.dart';
import '../../app/theme.dart';
import '../../app/tokens.dart';
import '../../data/auth.dart';
import '../../l10n/l10n.dart';
import '../../ui/art/google_mark.dart';
import '../../ui/components/components.dart';
import 'eagle_reel.dart';
import 'east_africa_reel.dart';
import 'login_model.dart';

/// Wide screens get the split layout: charcoal model panel on the start
/// side, form on the end side.
const double _splitBreakpoint = 900;

class LoginScreen extends ConsumerWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final split = context.screenWidth >= _splitBreakpoint;
    return Scaffold(
      body: SafeArea(
        child: split ? const _SplitLayout() : const _StackedLayout(),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Layouts
// ---------------------------------------------------------------------------

class _SplitLayout extends StatelessWidget {
  const _SplitLayout();

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    final text = context.text;
    final l = context.l10n;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 11,
          child: Padding(
            padding: const EdgeInsets.all(OPSpace.lg),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: op.charcoal,
                borderRadius: OPRadius.panelLargeAll,
              ),
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(40, 36, 40, 40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const OPLogo(size: 28, onDark: true),
                    const SizedBox(height: OPSpace.xl),
                    const Expanded(
                      child: FadeSlideIn(
                        delay: Duration(milliseconds: 120),
                        // East Africa: the animated map of the countries we
                        // deliver to; Türkiye: the eagle that flies out to
                        // the world's shops and brings them home.
                        child: askShopCountry ? EastAfricaReel() : EagleReel(),
                      ),
                    ),
                    const SizedBox(height: OPSpace.xxl),
                    Semantics(
                      header: true,
                      child: Text(
                        l.loginHeroTitleSplit,
                        style: text.displayMedium!.copyWith(
                          fontSize: OPFontSize.display,
                          color: op.onCharcoal,
                        ),
                      ),
                    ),
                    const SizedBox(height: OPSpace.md),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 460),
                      child: Text(
                        l.loginHeroBodySplit,
                        style: text.bodyLarge!.copyWith(
                          color: op.onCharcoalMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Expanded(
          flex: 9,
          child: Column(
            children: [
              const _TopBar(showLogo: false),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: OPSpace.gutterDesktop,
                      vertical: OPSpace.xl,
                    ),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 400),
                      child: _AuthForm(),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StackedLayout extends StatelessWidget {
  const _StackedLayout();

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    final text = context.text;
    final l = context.l10n;

    return Column(
      children: [
        const _TopBar(showLogo: true),
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsetsDirectional.fromSTEB(
              context.gutter,
              OPSpace.sm,
              context.gutter,
              OPSpace.xxl,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Türkiye: the eagle's flight, on phones too.
                    if (!askShopCountry)
                      const SizedBox(height: 300, child: EagleReel())
                    else
                      // Compact hero: headline beside a small model.
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: op.charcoal,
                          borderRadius: OPRadius.panelAll,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsetsDirectional.fromSTEB(
                                  OPSpace.xl,
                                  OPSpace.xl,
                                  0,
                                  OPSpace.xl,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Semantics(
                                      header: true,
                                      child: Text(
                                        l.loginHeroTitle,
                                        style: text.headlineSmall!.copyWith(
                                          color: op.onCharcoal,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: OPSpace.sm),
                                    Text(
                                      l.loginHeroBody,
                                      style: text.bodySmall!.copyWith(
                                        color: op.onCharcoalMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(
                              width: 120,
                              height: 200,
                              child: Padding(
                                padding: EdgeInsets.symmetric(
                                  vertical: OPSpace.md,
                                ),
                                child: LoginModel(),
                              ),
                            ),
                            const SizedBox(width: OPSpace.sm),
                          ],
                        ),
                      ),
                    const SizedBox(height: OPSpace.xxl),
                    const _AuthForm(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Logo (on small screens), dark-mode toggle and "Skip for now".
class _TopBar extends ConsumerWidget {
  const _TopBar({required this.showLogo});

  final bool showLogo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dark = ref.watch(themeModeProvider) == ThemeMode.dark;
    final l = context.l10n;
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        context.gutter,
        OPSpace.md,
        context.gutter - OPSpace.sm,
        OPSpace.sm,
      ),
      child: Row(
        children: [
          if (showLogo)
            const Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: OPLogo(size: 24),
              ),
            ),
          const Spacer(),
          OPIconButton(
            icon: dark ? OPIcons.lightMode : OPIcons.darkMode,
            tooltip: dark ? l.loginSwitchToLightMode : l.loginSwitchToDarkMode,
            onPressed: () => ref.read(themeModeProvider.notifier).toggle(),
          ),
          const SizedBox(width: OPSpace.xs),
          OPButton(
            label: context.isMobile ? l.loginSkip : l.loginSkipForNow,
            variant: OPButtonVariant.ghost,
            compact: true,
            onPressed: () => _continueAsGuest(context, ref),
          ),
        ],
      ),
    );
  }
}

void _continueAsGuest(BuildContext context, WidgetRef ref) {
  ref.read(authProvider.notifier).continueAsGuest();
  context.go(Routes.home);
}

// ---------------------------------------------------------------------------
// Form
// ---------------------------------------------------------------------------

enum _Mode { logIn, signUp }

class _AuthForm extends ConsumerStatefulWidget {
  const _AuthForm();

  @override
  ConsumerState<_AuthForm> createState() => _AuthFormState();
}

class _AuthFormState extends ConsumerState<_AuthForm> {
  final _shakeKey = GlobalKey<ShakeState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _nameFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();

  _Mode _mode = _Mode.logIn;
  OPButtonState _buttonState = OPButtonState.idle;
  OPButtonState _googleState = OPButtonState.idle;

  /// Errors only show after the first submit; from then on they update live.
  bool _submitted = false;
  String? _nameError;
  String? _emailError;
  String? _passwordError;

  bool get _creating => _mode == _Mode.signUp;
  bool get _busy =>
      _buttonState != OPButtonState.idle || _googleState != OPButtonState.idle;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _nameFocus.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  void _setMode(int index) {
    final mode = _Mode.values[index];
    if (mode == _mode || _busy) return;
    setState(() {
      _mode = mode;
      _submitted = false;
      _nameError = _emailError = _passwordError = null;
    });
  }

  /// Returns true when every field is valid.
  bool _validate() {
    setState(() {
      final l = context.l10n;
      _nameError = _creating ? AuthValidators.name(_name.text, l10n: l) : null;
      _emailError = AuthValidators.email(_email.text, l10n: l);
      _passwordError = AuthValidators.password(
        _password.text,
        creating: _creating,
        l10n: l,
      );
    });
    return _nameError == null && _emailError == null && _passwordError == null;
  }

  void _revalidate(String _) {
    if (_submitted) _validate();
  }

  Future<void> _submit() async {
    if (_busy) return;
    _submitted = true;
    if (!_validate()) {
      _shakeKey.currentState?.shake();
      if (_nameError != null) {
        _nameFocus.requestFocus();
      } else if (_emailError != null) {
        _emailFocus.requestFocus();
      } else {
        _passwordFocus.requestFocus();
      }
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _buttonState = OPButtonState.loading);
    final auth = ref.read(authProvider.notifier);
    try {
      if (_creating) {
        await auth.signUp(
          name: _name.text,
          email: _email.text,
          password: _password.text,
        );
      } else {
        await auth.logIn(email: _email.text, password: _password.text);
      }
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() => _buttonState = OPButtonState.idle);
      showOPToast(context, e.message(context.l10n), icon: OPIcons.info);
      return;
    }

    if (!mounted) return;
    setState(() => _buttonState = OPButtonState.success);
    await Future<void>.delayed(OPMotion.slow);
    if (!mounted) return;

    final l = context.l10n;
    final name = ref.read(authProvider)?.displayName(l) ?? '';
    showOPToast(
      context,
      _creating ? l.loginWelcomeNew(name) : l.loginWelcomeBack(name),
    );
    context.go(Routes.home);
  }

  Future<void> _signInWithGoogle() async {
    if (_busy) return;
    FocusScope.of(context).unfocus();
    setState(() => _googleState = OPButtonState.loading);
    try {
      await ref.read(authProvider.notifier).signInWithGoogle();
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() => _googleState = OPButtonState.idle);
      // Closing the Google window is a choice, not an error.
      if (e.error != AuthError.cancelled) {
        showOPToast(context, e.message(context.l10n), icon: OPIcons.info);
      }
      return;
    }

    if (!mounted) return;
    setState(() => _googleState = OPButtonState.success);
    await Future<void>.delayed(OPMotion.slow);
    if (!mounted) return;

    final l = context.l10n;
    final name = ref.read(authProvider)?.displayName(l) ?? '';
    showOPToast(context, l.loginWelcome(name));
    context.go(Routes.home);
  }

  Future<void> _forgotPassword() async {
    // The sheet closes with the address the link went to.
    final sentTo = await showResponsiveSheet<String>(
      context,
      title: context.l10n.loginResetTitle,
      maxWidth: 460,
      builder: (_) => _ResetPasswordForm(initialEmail: _email.text),
    );
    if (sentTo == null || !mounted) return;
    showOPToast(
      context,
      context.l10n.loginResetSent(sentTo),
      icon: OPIcons.mail,
    );
  }

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    final text = context.text;
    final l = context.l10n;

    final heading = AnimatedSwitcher(
      duration: OPMotion.medium,
      switchInCurve: OPMotion.enter,
      switchOutCurve: OPMotion.exit,
      layoutBuilder: (current, previous) => Stack(
        alignment: AlignmentDirectional.topStart,
        children: [...previous, ?current],
      ),
      child: Column(
        key: ValueKey(_mode),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Eyebrow(_creating ? l.loginEyebrowNew : l.loginEyebrowWelcomeBack),
          const SizedBox(height: OPSpace.sm),
          Semantics(
            header: true,
            child: Text(
              _creating ? l.loginTitleSignUp : l.loginTitleLogIn,
              style: context.sectionTitleStyle,
            ),
          ),
          const SizedBox(height: OPSpace.sm),
          Text(
            _creating ? l.loginIntroSignUp : l.loginIntroLogIn,
            style: text.bodyMedium!.copyWith(color: op.muted),
          ),
        ],
      ),
    );

    final fields = AutofillGroup(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AnimatedSize(
            duration: OPMotion.medium,
            curve: OPMotion.enter,
            alignment: Alignment.topCenter,
            child: _creating
                ? Padding(
                    padding: const EdgeInsetsDirectional.only(
                      bottom: OPSpace.lg,
                    ),
                    child: OPTextField(
                      label: l.loginName,
                      hint: l.loginNameHint,
                      controller: _name,
                      focusNode: _nameFocus,
                      errorText: _nameError,
                      prefixIcon: OPIcons.person,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.name],
                      onChanged: _revalidate,
                      onSubmitted: (_) => _emailFocus.requestFocus(),
                      enabled: !_busy,
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
          OPTextField(
            label: l.loginEmail,
            hint: l.loginEmailHint,
            controller: _email,
            focusNode: _emailFocus,
            errorText: _emailError,
            prefixIcon: OPIcons.mail,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.email],
            onChanged: _revalidate,
            onSubmitted: (_) => _passwordFocus.requestFocus(),
            enabled: !_busy,
          ),
          const SizedBox(height: OPSpace.lg),
          OPTextField(
            label: l.loginPassword,
            hint: _creating ? l.loginPasswordHintNew : l.loginPasswordHint,
            controller: _password,
            focusNode: _passwordFocus,
            errorText: _passwordError,
            password: true,
            prefixIcon: OPIcons.lock,
            textInputAction: TextInputAction.done,
            autofillHints: [
              _creating ? AutofillHints.newPassword : AutofillHints.password,
            ],
            onChanged: _revalidate,
            onSubmitted: (_) => _submit(),
            enabled: !_busy,
          ),
        ],
      ),
    );

    return StaggeredList(
      spacing: 0,
      children: [
        heading,
        const SizedBox(height: OPSpace.xl),
        SlidingToggle(
          options: [l.loginTabLogIn, l.loginTabSignUp],
          selectedIndex: _mode.index,
          onChanged: _setMode,
        ),
        const SizedBox(height: OPSpace.xl),
        Shake(key: _shakeKey, child: fields),
        AnimatedSize(
          duration: OPMotion.medium,
          curve: OPMotion.enter,
          alignment: Alignment.topCenter,
          child: _creating
              ? const SizedBox(width: double.infinity, height: OPSpace.xl)
              : Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: OPSpace.xs),
                    child: OPButton(
                      label: l.loginForgotPassword,
                      variant: OPButtonVariant.ghost,
                      compact: true,
                      onPressed: _busy ? null : _forgotPassword,
                    ),
                  ),
                ),
        ),
        OPButton(
          label: _creating ? l.loginSubmitSignUp : l.loginSubmitLogIn,
          expand: true,
          state: _buttonState,
          onPressed: _googleState == OPButtonState.idle ? _submit : null,
        ),
        const SizedBox(height: OPSpace.xl),
        const OrDivider(),
        const SizedBox(height: OPSpace.xl),
        OPButton(
          label: l.loginContinueWithGoogle,
          variant: OPButtonVariant.secondary,
          leading: const GoogleMark(),
          expand: true,
          state: _googleState,
          onPressed: _buttonState == OPButtonState.idle
              ? _signInWithGoogle
              : null,
        ),
        const SizedBox(height: OPSpace.md),
        OPButton(
          label: l.loginContinueAsGuest,
          variant: OPButtonVariant.secondary,
          expand: true,
          onPressed: _busy ? null : () => _continueAsGuest(context, ref),
        ),
        const SizedBox(height: OPSpace.md),
        // The team's own sign-in (two-step code, roles) is a separate page;
        // a full-size button so staff find it easily.
        OPButton(
          label: l.loginAdminLink,
          variant: OPButtonVariant.secondary,
          leading: const Icon(OPIcons.lock, size: 20),
          expand: true,
          onPressed: _busy ? null : () => context.go(Routes.adminLogin),
        ),
        const SizedBox(height: OPSpace.xl),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            // Split around the two links; each language orders the pieces
            // its own way.
            Text(l.loginLegalPrefix, style: text.bodySmall),
            _LegalLink(l.loginLegalTerms, Routes.terms),
            Text(l.loginLegalAnd, style: text.bodySmall),
            _LegalLink(l.loginLegalPrivacy, Routes.privacy),
            Text(l.loginLegalSuffix, style: text.bodySmall),
            Text(l.loginLegalStoreSite, style: text.bodySmall),
          ],
        ),
      ],
    );
  }
}

/// Small underlined link to a trust page.
class _LegalLink extends StatelessWidget {
  const _LegalLink(this.label, this.path);

  final String label;
  final String path;

  @override
  Widget build(BuildContext context) {
    final style = context.text.bodySmall!.copyWith(
      color: context.op.ink,
      decoration: TextDecoration.underline,
      decorationColor: context.op.muted,
    );
    return Semantics(
      link: true,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: () => context.push(path),
        borderRadius: OPRadius.smallAll,
        child: Text(label, style: style),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Reset password
// ---------------------------------------------------------------------------

class _ResetPasswordForm extends ConsumerStatefulWidget {
  const _ResetPasswordForm({required this.initialEmail});

  final String initialEmail;

  @override
  ConsumerState<_ResetPasswordForm> createState() => _ResetPasswordFormState();
}

class _ResetPasswordFormState extends ConsumerState<_ResetPasswordForm> {
  late final _email = TextEditingController(text: widget.initialEmail.trim());
  String? _error;
  OPButtonState _state = OPButtonState.idle;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_state != OPButtonState.idle) return;
    final error = AuthValidators.email(_email.text, l10n: context.l10n);
    setState(() => _error = error);
    if (error != null) return;

    setState(() => _state = OPButtonState.loading);
    try {
      await ref.read(authProvider.notifier).sendPasswordReset(_email.text);
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _state = OPButtonState.idle;
        _error = e.message(context.l10n);
      });
      return;
    }
    if (!mounted) return;
    setState(() => _state = OPButtonState.success);
    await Future<void>.delayed(OPMotion.slow);
    if (!mounted) return;
    Navigator.of(context).pop(_email.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l.loginResetIntro,
          style: context.text.bodyMedium!.copyWith(color: context.op.muted),
        ),
        const SizedBox(height: OPSpace.xl),
        OPTextField(
          label: l.loginEmail,
          hint: l.loginEmailHint,
          controller: _email,
          errorText: _error,
          prefixIcon: OPIcons.mail,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.send,
          autofillHints: const [AutofillHints.email],
          autofocus: widget.initialEmail.isEmpty,
          onSubmitted: (_) => _send(),
        ),
        const SizedBox(height: OPSpace.xl),
        OPButton(
          label: l.loginSendResetLink,
          expand: true,
          state: _state,
          onPressed: _send,
        ),
        const SizedBox(height: OPSpace.sm),
      ],
    );
  }
}
