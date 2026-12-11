import 'package:flutter/material.dart';

import '../../app/motion.dart';
import '../../app/theme.dart';
import '../../app/tokens.dart';
import '../../l10n/l10n.dart';
import 'op_icons.dart';

/// Fully rounded chip. Coral when selected. Optionally removable.
class OPChip extends StatelessWidget {
  const OPChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onTap,
    this.icon,
    this.onRemove,
    this.dense = false,
    this.semanticLabel,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final IconData? icon;

  /// Shows a small close button that calls this.
  final VoidCallback? onRemove;

  /// 36px tall instead of 44px.
  final bool dense;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    final fg = selected ? op.onPrimary : op.ink;
    final height = dense ? 36.0 : OPSize.buttonMin;

    return Semantics(
      button: onTap != null,
      selected: onTap != null ? selected : null,
      label: semanticLabel,
      child: PressScale(
        enabled: onTap != null,
        child: AnimatedContainer(
          duration: OPMotion.medium,
          curve: OPMotion.enter,
          height: height,
          clipBehavior: Clip.antiAlias,
          decoration: ShapeDecoration(
            color: selected ? op.primary : op.card,
            shape: StadiumBorder(
              side: BorderSide(color: selected ? op.primary : op.border),
            ),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onTap,
              customBorder: const StadiumBorder(),
              child: Padding(
                padding: EdgeInsetsDirectional.only(
                  start: dense ? 12 : 16,
                  end: onRemove != null ? 4 : (dense ? 12 : 16),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: OPSize.iconSmall, color: fg),
                      const SizedBox(width: 6),
                    ],
                    Flexible(
                      child: AnimatedDefaultTextStyle(
                        duration: OPMotion.medium,
                        style: context.text.labelMedium!.copyWith(
                          color: fg,
                          fontWeight: selected
                              ? FontWeight.w600
                              : FontWeight.w500,
                        ),
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    if (onRemove != null)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(start: 2),
                        child: _RemoveButton(
                          label: label,
                          color: fg,
                          onPressed: onRemove!,
                          size: dense ? 28 : 34,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RemoveButton extends StatelessWidget {
  const _RemoveButton({
    required this.label,
    required this.color,
    required this.onPressed,
    required this.size,
  });

  final String label;
  final Color color;
  final VoidCallback onPressed;
  final double size;

  @override
  Widget build(BuildContext context) {
    final remove = context.l10n.commonRemoveItem(label);
    return Tooltip(
      message: remove,
      child: Semantics(
        button: true,
        label: remove,
        excludeSemantics: true,
        child: InkWell(
          onTap: onPressed,
          customBorder: const CircleBorder(),
          child: SizedBox.square(
            dimension: size,
            child: Icon(OPIcons.close, size: 16, color: color),
          ),
        ),
      ),
    );
  }
}

/// Segmented control with a thumb that slides between options.
/// Used for Log in / Create account and Items / Looks.
class SlidingToggle extends StatelessWidget {
  const SlidingToggle({
    super.key,
    required this.options,
    required this.selectedIndex,
    required this.onChanged,
    this.height = 48,
    this.width,
  });

  final List<String> options;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final double height;

  /// Fixed width. Defaults to the available width (or 132px per option when
  /// unbounded).
  final double? width;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    final count = options.length;
    final x = count <= 1 ? 0.0 : -1 + 2 * selectedIndex / (count - 1);

    return LayoutBuilder(
      builder: (context, constraints) {
        final w =
            width ??
            (constraints.hasBoundedWidth
                ? constraints.maxWidth
                : 132.0 * count);
        return Semantics(
          container: true,
          child: Container(
            width: w,
            height: height,
            padding: const EdgeInsets.all(4),
            decoration: ShapeDecoration(
              color: op.background,
              shape: StadiumBorder(side: BorderSide(color: op.border)),
            ),
            child: Stack(
              children: [
                AnimatedAlign(
                  alignment: AlignmentDirectional(x, 0),
                  duration: OPMotion.slow,
                  curve: OPMotion.enter,
                  child: FractionallySizedBox(
                    widthFactor: 1 / count,
                    heightFactor: 1,
                    child: DecoratedBox(
                      decoration: ShapeDecoration(
                        color: op.card,
                        shape: const StadiumBorder(),
                        shadows: OPShadows.soft,
                      ),
                    ),
                  ),
                ),
                Row(
                  children: [
                    for (var i = 0; i < count; i++)
                      Expanded(
                        child: Semantics(
                          button: true,
                          selected: i == selectedIndex,
                          inMutuallyExclusiveGroup: true,
                          child: InkWell(
                            onTap: () => onChanged(i),
                            customBorder: const StadiumBorder(),
                            child: Center(
                              child: AnimatedDefaultTextStyle(
                                duration: OPMotion.medium,
                                style: context.text.labelLarge!.copyWith(
                                  fontSize: OPFontSize.compact,
                                  color: i == selectedIndex ? op.ink : op.muted,
                                ),
                                child: Text(
                                  options[i],
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
