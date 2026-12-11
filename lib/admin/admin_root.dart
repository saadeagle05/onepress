import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../app/arabic_font.dart';
import '../app/theme.dart';
import '../l10n/l10n.dart';
import 'admin_pages.dart';
import 'core/admin_session.dart';
import 'pages/login_page.dart';
import 'pages/mfa_page.dart';
import 'ui/admin_shell.dart';
import 'ui/widgets.dart';

/// The whole admin panel (everything under /admin). Downloaded only when an
/// admin opens /admin (`deferred as` in lib/app/router.dart), so shoppers
/// never load it.
///
/// Gate, in order: signed in → has an admin role → not locked → MFA set up
/// (owners, managers) → signed in with MFA. Only then is a page shown.
/// The security rules check the same claims on every read and write.
class AdminRoot extends ConsumerWidget {
  const AdminRoot({super.key, required this.uri});

  final Uri uri;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(adminSessionProvider);
    final prefs = ref.watch(adminPrefsProvider);
    final language = ref.watch(adminLanguageProvider);
    if (language.isRtl) unawaited(ArabicFont.ensureLoaded());

    final Widget body = switch (session) {
      AsyncData(value: final s) when s == null || !s.isAdmin || s.locked =>
        AdminLoginPage(session: s),
      AsyncData(value: final s?) when s.mustEnrollMfa => const MfaSetupPage(),
      AsyncData(value: final s?) when !s.mfaSatisfied =>
        // Has MFA but this sign-in skipped it (e.g. an old session): sign in
        // again, which asks for the code.
        const AdminLoginPage(session: null, needsMfaAgain: true),
      // /admin/login is only the sign-in address: once in, go to the
      // dashboard.
      AsyncData() when uri.path == '/admin/login' => _GoToDashboard(),
      AsyncData(value: final s?) => AdminShell(
        session: s,
        location: uri,
        child: adminPageFor(uri, s),
      ),
      AsyncError(:final error) => Scaffold(body: ErrorBox(error: error)),
      _ => const Scaffold(body: LoadingBox()),
    };

    return AnimatedTheme(
      data: prefs.theme == ThemeMode.dark ? OPTheme.dark : OPTheme.light,
      child: Localizations.override(
        context: context,
        locale: language.locale,
        child: Builder(
          builder: (context) => Title(
            title: '${context.l10n.admPanelTitle} | OnePress',
            color: context.op.primary,
            child: body,
          ),
        ),
      ),
    );
  }
}

/// Replaces /admin/login with /admin after a successful sign-in.
class _GoToDashboard extends StatefulWidget {
  @override
  State<_GoToDashboard> createState() => _GoToDashboardState();
}

class _GoToDashboardState extends State<_GoToDashboard> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.go('/admin');
    });
  }

  @override
  Widget build(BuildContext context) => const Scaffold(body: LoadingBox());
}
