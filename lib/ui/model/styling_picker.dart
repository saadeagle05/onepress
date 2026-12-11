import 'package:flutter/material.dart';

import '../../app/motion.dart';
import '../../app/theme.dart';
import '../../app/tokens.dart';
import '../../data/models/garment.dart';
import '../../l10n/l10n.dart';
import '../../l10n/labels.dart';
import '../components/chips.dart';

/// Hair cut, hair colour, hijab, sunglasses and jewellery for the 2D model.
/// With the hijab on, its colours replace the hair controls.
class ModelStylingPicker extends StatelessWidget {
  const ModelStylingPicker({
    super.key,
    required this.figure,
    required this.styling,
    required this.onChanged,
  });

  final ModelFigure figure;
  final ModelStyling styling;
  final ValueChanged<ModelStyling> onChanged;

  @override
  Widget build(BuildContext context) {
    final hijab = styling.hijabOn(figure);
    final l = context.l10n;

    final hairControls = [
      Semantics(
        label: l.modelHaircut,
        container: true,
        child: SlidingToggle(
          options: [
            for (final h in HairStyle.values) h.labelOf(context, figure),
          ],
          selectedIndex: styling.hairStyle.index,
          onChanged: (i) =>
              onChanged(styling.copyWith(hairStyle: HairStyle.values[i])),
          width: 132,
          height: 36,
        ),
      ),
      Semantics(
        label: l.modelHairColour,
        container: true,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final c in HairColour.values)
              _Swatch(
                label: c.labelOf(context),
                semanticLabel: l.modelHairOption(c.labelOf(context)),
                colour: c.color,
                selected: c == styling.hairColour,
                onTap: () => onChanged(styling.copyWith(hairColour: c)),
              ),
          ],
        ),
      ),
    ];

    final hijabControls = [
      Semantics(
        label: l.modelHijabColour,
        container: true,
        child: Wrap(
          children: [
            for (final c in HijabColour.values)
              _Swatch(
                label: c.labelOf(context),
                semanticLabel: l.modelHijabOption(c.labelOf(context)),
                colour: c.color,
                selected: c == styling.hijabColour,
                onTap: () => onChanged(styling.copyWith(hijabColour: c)),
              ),
          ],
        ),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedSize(
          duration: OPMotion.medium,
          curve: OPMotion.enter,
          alignment: AlignmentDirectional.topStart,
          child: Wrap(
            key: ValueKey(hijab),
            spacing: OPSpace.sm,
            runSpacing: OPSpace.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: hijab ? hijabControls : hairControls,
          ),
        ),
        const SizedBox(height: OPSpace.sm),
        Wrap(
          spacing: OPSpace.sm,
          runSpacing: OPSpace.sm,
          children: [
            if (figure == ModelFigure.woman)
              OPChip(
                label: l.modelHijab,
                dense: true,
                selected: styling.hijab,
                onTap: () => onChanged(styling.copyWith(hijab: !styling.hijab)),
              ),
            OPChip(
              label: l.modelSunglasses,
              dense: true,
              selected: styling.sunglasses,
              onTap: () =>
                  onChanged(styling.copyWith(sunglasses: !styling.sunglasses)),
            ),
            OPChip(
              label: l.modelJewellery,
              dense: true,
              selected: styling.jewellery,
              onTap: () =>
                  onChanged(styling.copyWith(jewellery: !styling.jewellery)),
            ),
          ],
        ),
      ],
    );
  }
}

/// A round colour swatch: hair or hijab.
class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.label,
    required this.semanticLabel,
    required this.colour,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String semanticLabel;
  final Color colour;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        selected: selected,
        inMutuallyExclusiveGroup: true,
        label: semanticLabel,
        excludeSemantics: true,
        child: InkResponse(
          onTap: onTap,
          radius: 20,
          child: SizedBox.square(
            dimension: 40,
            child: Center(
              child: AnimatedContainer(
                duration: OPMotion.medium,
                curve: OPMotion.enter,
                width: 30,
                height: 30,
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
                    color: colour,
                    shape: BoxShape.circle,
                    border: Border.all(color: op.ink.withValues(alpha: 0.12)),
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
