import 'package:flutter/material.dart';

import '../../app/motion.dart';
import '../../app/theme.dart';
import '../../app/tokens.dart';

/// White card with a hairline border and 16px corners.
///
/// When tappable it lifts on hover and scales on press. When [selected] the
/// border turns coral (drawn on top, so the layout never shifts).
class OPCard extends StatelessWidget {
  const OPCard({
    super.key,
    required this.child,
    this.onTap,
    this.selected = false,
    this.padding = const EdgeInsets.all(OPSpace.lg),
    this.radius = OPRadius.card,
    this.color,
    this.hoverLift = true,
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onTap;
  final bool selected;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color? color;
  final bool hoverLift;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    final shape = BorderRadius.circular(radius);

    Widget card = AnimatedContainer(
      duration: OPMotion.medium,
      curve: OPMotion.enter,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: color ?? op.card, borderRadius: shape),
      foregroundDecoration: BoxDecoration(
        borderRadius: shape,
        border: Border.all(
          color: selected ? op.primary : op.border,
          width: selected ? 2 : 1,
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: shape,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );

    if (onTap != null) {
      card = PressScale(scale: 0.985, child: card);
      if (hoverLift) {
        card = HoverLift(borderRadius: shape, child: card);
      }
    }

    return Semantics(
      button: onTap != null,
      selected: onTap != null ? selected : null,
      label: semanticLabel,
      child: card,
    );
  }
}
