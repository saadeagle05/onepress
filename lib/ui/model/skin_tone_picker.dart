import 'package:flutter/material.dart';

import '../../app/motion.dart';
import '../../app/theme.dart';
import '../../data/models/garment.dart';
import '../../l10n/l10n.dart';
import '../../l10n/labels.dart';

/// Five round swatches. The selected one gets a coral ring.
class SkinTonePicker extends StatelessWidget {
  const SkinTonePicker({
    super.key,
    required this.selected,
    required this.onChanged,
    this.direction = Axis.horizontal,
    this.swatchSize = 28,
    this.floating = false,
  });

  final SkinTone selected;
  final ValueChanged<SkinTone> onChanged;
  final Axis direction;
  final double swatchSize;

  /// Puts the swatches on a white pill with a shadow, for floating over the
  /// model on mobile.
  final bool floating;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    final swatches = Flex(
      direction: direction,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final tone in SkinTone.values)
          _Swatch(
            tone: tone,
            selected: tone == selected,
            size: swatchSize,
            onTap: () => onChanged(tone),
          ),
      ],
    );

    return Semantics(
      container: true,
      label: context.l10n.modelSkinTone,
      child: floating
          ? DecoratedBox(
              decoration: ShapeDecoration(
                color: op.card,
                shape: StadiumBorder(side: BorderSide(color: op.border)),
                shadows: const [
                  BoxShadow(
                    color: Color(0x141E1E1E),
                    blurRadius: 18,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: Padding(padding: const EdgeInsets.all(2), child: swatches),
            )
          : swatches,
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.tone,
    required this.selected,
    required this.size,
    required this.onTap,
  });

  final SkinTone tone;
  final bool selected;
  final double size;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    final label = tone.labelOf(context);
    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        selected: selected,
        inMutuallyExclusiveGroup: true,
        label: context.l10n.modelSkinToneOption(label),
        excludeSemantics: true,
        child: InkResponse(
          onTap: onTap,
          radius: 22,
          // 44px tap target around a smaller swatch.
          child: SizedBox.square(
            dimension: 44,
            child: Center(
              child: AnimatedContainer(
                duration: OPMotion.medium,
                curve: OPMotion.enter,
                width: size + 8,
                height: size + 8,
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? op.primary : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: tone.color,
                    shape: BoxShape.circle,
                    border: Border.all(color: op.ink.withValues(alpha: 0.08)),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
