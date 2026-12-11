import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/motion.dart';
import '../../app/theme.dart';
import '../../app/tokens.dart';
import '../../l10n/l10n.dart';

/// HH:MM:SS countdown whose digits roll upwards as they change.
class RollingCountdown extends StatefulWidget {
  const RollingCountdown({
    super.key,
    required this.endsAt,
    this.onDark = false,
    this.onFinished,
  });

  final DateTime endsAt;

  /// Translucent light boxes, for charcoal backgrounds.
  final bool onDark;
  final VoidCallback? onFinished;

  @override
  State<RollingCountdown> createState() => _RollingCountdownState();
}

class _RollingCountdownState extends State<RollingCountdown> {
  Timer? _timer;
  late Duration _left = _remaining();

  Duration _remaining() {
    final d = widget.endsAt.difference(DateTime.now());
    return d.isNegative ? Duration.zero : d;
  }

  void _start() {
    _timer?.cancel();
    _left = _remaining();
    if (_left == Duration.zero) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final left = _remaining();
      if (!mounted) return;
      setState(() => _left = left);
      if (left == Duration.zero) {
        timer.cancel();
        widget.onFinished?.call();
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void didUpdateWidget(covariant RollingCountdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.endsAt != widget.endsAt) _start();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final h = _left.inHours;
    final m = _left.inMinutes % 60;
    final s = _left.inSeconds % 60;
    String two(int n) => n.toString().padLeft(2, '0');

    final op = context.op;
    final colon = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        ':',
        style: context.text.titleSmall!.copyWith(
          color: widget.onDark ? op.onCharcoal : op.ink,
        ),
      ),
    );

    return Semantics(
      label: context.l10n.commonEndsIn(h, m),
      excludeSemantics: true,
      // A clock reads HH:MM:SS left to right in every language.
      child: Row(
        textDirection: TextDirection.ltr,
        mainAxisSize: MainAxisSize.min,
        children: [
          _Pair(value: two(h), onDark: widget.onDark),
          colon,
          _Pair(value: two(m), onDark: widget.onDark),
          colon,
          _Pair(value: two(s), onDark: widget.onDark),
        ],
      ),
    );
  }
}

class _Pair extends StatelessWidget {
  const _Pair({required this.value, required this.onDark});

  final String value;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
      decoration: BoxDecoration(
        color: onDark ? op.onCharcoal.withValues(alpha: 0.1) : op.charcoal,
        borderRadius: OPRadius.smallAll,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [for (final d in value.split('')) _RollingDigit(digit: d)],
      ),
    );
  }
}

class _RollingDigit extends StatelessWidget {
  const _RollingDigit({required this.digit});

  final String digit;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    final style = context.text.titleSmall!.copyWith(
      color: op.onCharcoal,
      fontFeatures: const [FontFeature.tabularFigures()],
      height: 1.2,
    );
    final reduced = OPMotion.reduced(context);
    final key = ValueKey(digit);

    return ClipRect(
      child: SizedBox(
        height: style.fontSize! * 1.25,
        child: AnimatedSwitcher(
          duration: OPMotion.slow,
          switchInCurve: OPMotion.enter,
          switchOutCurve: OPMotion.exit,
          transitionBuilder: (child, animation) {
            if (reduced) {
              return FadeTransition(opacity: animation, child: child);
            }
            // New digit rises from below; the old one leaves upwards.
            final entering = child.key == key;
            final begin = entering ? const Offset(0, 1) : const Offset(0, -1);
            return SlideTransition(
              position: Tween(
                begin: begin,
                end: Offset.zero,
              ).animate(animation),
              child: child,
            );
          },
          child: Text(digit, key: key, style: style),
        ),
      ),
    );
  }
}
