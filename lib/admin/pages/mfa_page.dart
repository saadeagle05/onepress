import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../app/theme.dart';
import '../../app/tokens.dart';
import '../../l10n/l10n.dart';
import '../../ui/components/components.dart';
import '../core/admin_session.dart';
import '../ui/widgets.dart';

/// Sets up two-step verification with an authenticator app (Google
/// Authenticator, Microsoft Authenticator, 1Password…). Required for owners
/// and managers; anyone else may turn it on too.
class MfaSetupPage extends ConsumerStatefulWidget {
  const MfaSetupPage({super.key, this.inShell = false});

  /// Opened from the profile menu (inside the panel) rather than forced.
  final bool inShell;

  @override
  ConsumerState<MfaSetupPage> createState() => _MfaSetupPageState();
}

class _MfaSetupPageState extends ConsumerState<MfaSetupPage> {
  fb.TotpSecret? _secret;
  String? _qr;
  final _code = TextEditingController();
  String? _error;
  bool _busy = false;
  bool _done = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final secret = await ref.read(adminAuthProvider).startTotpEnrollment();
      final user = fb.FirebaseAuth.instance.currentUser!;
      final qr = await secret.generateQrCodeUrl(
        accountName: user.email,
        issuer: 'OnePress Admin',
      );
      setState(() {
        _secret = secret;
        _qr = qr;
      });
    } on fb.FirebaseAuthException catch (e) {
      setState(
        () => _error = e.code == 'requires-recent-login'
            ? context.l10n.admMfaRecentLogin
            : e.code == 'operation-not-allowed'
            ? context.l10n.admMfaNotEnabled
            : context.l10n.admErrorWithDetail(e.code),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _finish() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(adminAuthProvider)
          .finishTotpEnrollment(_secret!, _code.text);
      setState(() => _done = true);
    } on fb.FirebaseAuthException catch (_) {
      setState(() => _error = context.l10n.admLoginBadCode);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final op = context.op;
    final auth = ref.read(adminAuthProvider);

    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.admMfaIntro, style: context.text.bodyMedium),
        const SizedBox(height: OPSpace.xl),
        if (_error != null) ...[
          Text(
            _error!,
            style: context.text.bodyMedium!.copyWith(color: op.primary),
          ),
          const SizedBox(height: OPSpace.lg),
        ],
        if (_done) ...[
          StatusPill(l.admMfaDone, tone: Tone.good),
          const SizedBox(height: OPSpace.md),
          Text(l.admMfaSignInAgain, style: context.text.bodyMedium),
          const SizedBox(height: OPSpace.xl),
          OPButton(label: l.admSignOut, onPressed: auth.signOut),
        ] else if (_secret == null) ...[
          OPButton(
            label: l.admMfaStart,
            icon: Icons.qr_code_2_rounded,
            state: _busy ? OPButtonState.loading : OPButtonState.idle,
            onPressed: _busy ? null : _start,
          ),
          if (!widget.inShell) ...[
            const SizedBox(height: OPSpace.md),
            OPButton(
              label: l.admSignOut,
              variant: OPButtonVariant.ghost,
              onPressed: auth.signOut,
            ),
          ],
        ] else ...[
          Text(l.admMfaScan, style: context.text.bodyMedium),
          const SizedBox(height: OPSpace.lg),
          Center(
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.all(OPSpace.md),
              child: QrImageView(data: _qr!, size: 200),
            ),
          ),
          const SizedBox(height: OPSpace.lg),
          Text(l.admMfaKeyInstead, style: context.text.bodySmall),
          const SizedBox(height: OPSpace.xs),
          Row(
            children: [
              Expanded(
                child: SelectableText(
                  _secret!.secretKey,
                  textDirection: TextDirection.ltr,
                  style: context.text.titleSmall!.copyWith(letterSpacing: 1.5),
                ),
              ),
              OPIconButton(
                icon: Icons.copy_rounded,
                tooltip: l.admCopy,
                onPressed: () =>
                    Clipboard.setData(ClipboardData(text: _secret!.secretKey)),
              ),
            ],
          ),
          const SizedBox(height: OPSpace.xl),
          OPTextField(
            label: l.admMfaCode,
            controller: _code,
            keyboardType: TextInputType.number,
            onSubmitted: (_) => _finish(),
          ),
          const SizedBox(height: OPSpace.lg),
          OPButton(
            label: l.admVerify,
            state: _busy ? OPButtonState.loading : OPButtonState.idle,
            onPressed: _busy ? null : _finish,
          ),
        ],
      ],
    );

    if (widget.inShell) {
      return AdminPage(
        title: l.admTwoStep,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: AdminCard(child: body),
        ),
      );
    }
    return Scaffold(
      backgroundColor: op.background,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(OPSpace.xl),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: OPCard(
              padding: const EdgeInsets.all(OPSpace.xxl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(child: OPLogo(size: 26)),
                  const SizedBox(height: OPSpace.xl),
                  Text(
                    l.admMfaRequiredTitle,
                    style: context.text.headlineSmall,
                  ),
                  const SizedBox(height: OPSpace.lg),
                  body,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
