import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/motion.dart';
import '../../app/theme.dart';
import '../../app/tokens.dart';
import '../../l10n/l10n.dart';
import 'op_icons.dart';

/// Shows a charcoal toast at the bottom of the screen.
void showOPToast(
  BuildContext context,
  String message, {
  IconData icon = OPIcons.check,
  String? actionLabel,
  VoidCallback? onAction,
}) {
  final op = context.op;
  final messenger = ScaffoldMessenger.of(context);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        width: context.isMobile ? null : 420,
        duration: const Duration(milliseconds: 2600),
        content: Row(
          children: [
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: op.primary,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 16, color: op.onPrimary),
            ),
            const SizedBox(width: OPSpace.md),
            Expanded(child: Text(message)),
          ],
        ),
        action: actionLabel == null
            ? null
            : SnackBarAction(label: actionLabel, onPressed: onAction ?? () {}),
      ),
    );
}

/// Title row, scrollable body and optional footer. Used inside both the
/// desktop dialog and the mobile bottom sheet of [showResponsiveSheet].
class SheetScaffold extends StatelessWidget {
  const SheetScaffold({
    super.key,
    required this.title,
    required this.child,
    this.footer,
    this.showClose = true,
  });

  final String title;
  final Widget child;
  final Widget? footer;
  final bool showClose;

  @override
  Widget build(BuildContext context) {
    final mobile = context.isMobile;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsetsDirectional.fromSTEB(24, mobile ? 0 : 20, 12, 8),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(title, style: context.text.headlineSmall),
                ),
              ),
              if (showClose)
                IconButton(
                  tooltip: context.l10n.commonClose,
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(OPIcons.close),
                ),
            ],
          ),
        ),
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 4, 24, 16),
            child: child,
          ),
        ),
        if (footer != null) ...[
          const Divider(),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
            child: footer,
          ),
        ],
      ],
    );
  }
}

/// A centred dialog on desktop and tablet, a bottom sheet on mobile, with the
/// same content in both.
Future<T?> showResponsiveSheet<T>(
  BuildContext context, {
  required String title,
  required WidgetBuilder builder,
  WidgetBuilder? footerBuilder,
  double maxWidth = 560,
}) {
  Widget content(BuildContext c) => SheetScaffold(
    title: title,
    footer: footerBuilder?.call(c),
    child: builder(c),
  );

  final screen = MediaQuery.sizeOf(context);

  if (context.isMobile) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      constraints: BoxConstraints(maxHeight: screen.height * 0.9),
      builder: (c) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(c).bottom),
        child: SafeArea(top: false, child: content(c)),
      ),
    );
  }

  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: context.l10n.commonClose,
    barrierColor: OPColors.charcoal.withValues(alpha: 0.45),
    transitionDuration: OPMotion.medium,
    pageBuilder: (c, _, _) => SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(OPSpace.xl),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: maxWidth,
              maxHeight: screen.height * 0.85,
            ),
            child: DecoratedBox(
              decoration: const BoxDecoration(
                borderRadius: OPRadius.panelAll,
                boxShadow: OPShadows.floating,
              ),
              child: Material(
                color: c.op.card,
                borderRadius: OPRadius.panelAll,
                clipBehavior: Clip.antiAlias,
                child: Semantics(
                  scopesRoute: true,
                  namesRoute: true,
                  explicitChildNodes: true,
                  label: title,
                  child: content(c),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
    transitionBuilder: (c, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: OPMotion.enter,
        reverseCurve: OPMotion.exit,
      );
      if (OPMotion.reduced(c)) {
        return FadeTransition(opacity: curved, child: child);
      }
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.96, end: 1).animate(curved),
          child: child,
        ),
      );
    },
  );
}

/// Shakes its child horizontally, e.g. a form with an error.
///
/// ```dart
/// final shakeKey = GlobalKey<ShakeState>();
/// Shake(key: shakeKey, child: form);
/// shakeKey.currentState?.shake();
/// ```
class Shake extends StatefulWidget {
  const Shake({super.key, required this.child, this.distance = 10});

  final Widget child;
  final double distance;

  @override
  State<Shake> createState() => ShakeState();
}

class ShakeState extends State<Shake> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );

  /// Plays the shake. With reduced motion it does nothing (the error text
  /// still appears).
  void shake() {
    if (OPMotion.reduced(context)) return;
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        final t = _controller.value;
        final dx = math.sin(t * math.pi * 6) * widget.distance * (1 - t);
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
    );
  }
}
