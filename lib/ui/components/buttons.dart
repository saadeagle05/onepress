import 'package:flutter/material.dart';

import '../../app/motion.dart';
import '../../app/theme.dart';
import '../../app/tokens.dart';
import '../../l10n/l10n.dart';
import 'op_icons.dart';

enum OPButtonVariant {
  /// Coral, for the main action on a screen.
  primary,

  /// Outlined, for secondary actions.
  secondary,

  /// Text only, coral ink.
  ghost,

  /// Charcoal fill, for actions on light surfaces that shouldn't compete
  /// with coral (e.g. "Compare now").
  dark,

  /// Outlined in light ink, for use on charcoal panels.
  secondaryOnDark,
}

enum OPButtonState { idle, loading, success }

/// The OnePress button. Pill shaped, 52px tall (44px when [compact]),
/// with a press-scale, and loading / success states that morph in place.
class OPButton extends StatelessWidget {
  const OPButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = OPButtonVariant.primary,
    this.icon,
    this.leading,
    this.trailingIcon,
    this.expand = false,
    this.compact = false,
    this.state = OPButtonState.idle,
    this.semanticLabel,
  });

  final String label;

  /// Null disables the button.
  final VoidCallback? onPressed;
  final OPButtonVariant variant;
  final IconData? icon;

  /// A drawn mark before the label (such as Google's "G"), for when an
  /// [icon] glyph won't do. Ignored when [icon] is set.
  final Widget? leading;
  final IconData? trailingIcon;

  /// Fill the available width.
  final bool expand;

  /// 44px tall instead of 52px.
  final bool compact;
  final OPButtonState state;

  /// Overrides the label for screen readers.
  final String? semanticLabel;

  Color _foreground(OPPalette op) => switch (variant) {
    OPButtonVariant.primary => op.onPrimary,
    OPButtonVariant.secondary => op.ink,
    OPButtonVariant.ghost => op.primary,
    OPButtonVariant.dark => op.onCharcoal,
    OPButtonVariant.secondaryOnDark => op.onCharcoal,
  };

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    final fg = _foreground(op);
    final busy = state != OPButtonState.idle;
    final iconSize = compact ? OPSize.iconSmall : 20.0;

    final Widget content = switch (state) {
      OPButtonState.loading => SizedBox.square(
        key: const ValueKey('loading'),
        dimension: 20,
        child: CircularProgressIndicator(strokeWidth: 2, color: fg),
      ),
      OPButtonState.success => Icon(
        OPIcons.check,
        key: const ValueKey('success'),
        size: 22,
        color: fg,
      ),
      OPButtonState.idle => Row(
        key: const ValueKey('idle'),
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: iconSize),
            const SizedBox(width: OPSpace.sm),
          ] else if (leading != null) ...[
            SizedBox.square(dimension: iconSize, child: leading),
            const SizedBox(width: OPSpace.sm),
          ],
          Flexible(
            child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
          if (trailingIcon != null) ...[
            const SizedBox(width: OPSpace.sm),
            Icon(trailingIcon, size: iconSize),
          ],
        ],
      ),
    };

    final child = AnimatedSize(
      duration: OPMotion.medium,
      curve: OPMotion.enter,
      child: AnimatedSwitcher(
        duration: OPMotion.medium,
        switchInCurve: OPMotion.enter,
        switchOutCurve: OPMotion.exit,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.8, end: 1).animate(animation),
            child: child,
          ),
        ),
        child: content,
      ),
    );

    // While busy the button keeps its enabled colours but ignores taps.
    final VoidCallback? tap = onPressed == null
        ? null
        : (busy ? () {} : onPressed);

    ButtonStyle? style = compact
        ? const ButtonStyle(
            minimumSize: WidgetStatePropertyAll(Size(44, OPSize.buttonMin)),
            padding: WidgetStatePropertyAll(
              EdgeInsets.symmetric(horizontal: 18),
            ),
          )
        : null;

    Widget button;
    switch (variant) {
      case OPButtonVariant.primary:
        button = FilledButton(onPressed: tap, style: style, child: child);
      case OPButtonVariant.secondary:
        button = OutlinedButton(onPressed: tap, style: style, child: child);
      case OPButtonVariant.ghost:
        button = TextButton(onPressed: tap, style: style, child: child);
      case OPButtonVariant.dark:
        final dark = ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) return op.border;
            if (states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.pressed)) {
              return Color.lerp(op.charcoal, op.onCharcoal, 0.14);
            }
            return op.charcoal;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) return op.muted;
            return op.onCharcoal;
          }),
        );
        button = FilledButton(
          onPressed: tap,
          style: style?.merge(dark) ?? dark,
          child: child,
        );
      case OPButtonVariant.secondaryOnDark:
        final onDark = ButtonStyle(
          foregroundColor: WidgetStatePropertyAll(op.onCharcoal),
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.pressed)) {
              return op.onCharcoal.withValues(alpha: 0.08);
            }
            return Colors.transparent;
          }),
          side: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.focused)) {
              return BorderSide(color: op.primary, width: 1.5);
            }
            return BorderSide(color: op.onCharcoal.withValues(alpha: 0.3));
          }),
        );
        button = OutlinedButton(
          onPressed: tap,
          style: style?.merge(onDark) ?? onDark,
          child: child,
        );
    }

    if (expand) button = SizedBox(width: double.infinity, child: button);

    final String? announced = switch (state) {
      OPButtonState.loading => context.l10n.commonButtonLoading(
        semanticLabel ?? label,
      ),
      OPButtonState.success => context.l10n.commonButtonDone(
        semanticLabel ?? label,
      ),
      OPButtonState.idle => semanticLabel,
    };

    return Semantics(
      label: announced,
      excludeSemantics: announced != null,
      button: true,
      enabled: onPressed != null,
      onTap: announced != null && !busy ? onPressed : null,
      child: PressScale(enabled: onPressed != null && !busy, child: button),
    );
  }
}

/// Round 44px icon button with a required tooltip (which is also its screen
/// reader label), an optional badge and an optional bordered fill.
class OPIconButton extends StatelessWidget {
  const OPIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.selected = false,
    this.selectedIcon,
    this.filled = false,
    this.onDark = false,
    this.badgeCount = 0,
    this.showDot = false,
    this.size = OPSize.buttonMin,
  });

  final IconData icon;
  final IconData? selectedIcon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool selected;

  /// Card-coloured circle with a hairline border.
  final bool filled;

  /// Light ink for charcoal backgrounds.
  final bool onDark;
  final int badgeCount;

  /// Small coral dot, e.g. unread notifications.
  final bool showDot;
  final double size;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    final color = selected ? op.primary : (onDark ? op.onCharcoal : op.ink);

    Widget glyph = AnimatedSwitcher(
      duration: OPMotion.fast,
      transitionBuilder: (child, animation) => ScaleTransition(
        scale: CurvedAnimation(parent: animation, curve: OPMotion.spring),
        child: child,
      ),
      child: Icon(
        selected ? (selectedIcon ?? icon) : icon,
        key: ValueKey(selected),
        color: color,
      ),
    );

    if (badgeCount > 0 || showDot) {
      glyph = Badge(
        isLabelVisible: true,
        smallSize: 8,
        label: badgeCount > 0
            ? Text(badgeCount > 9 ? '9+' : '$badgeCount')
            : null,
        child: glyph,
      );
    }

    return Semantics(
      selected: selected,
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        style: IconButton.styleFrom(
          fixedSize: Size.square(size),
          minimumSize: Size.square(size),
          backgroundColor: filled ? op.card : null,
          side: filled ? BorderSide(color: op.border) : null,
        ),
        icon: glyph,
      ),
    );
  }
}
