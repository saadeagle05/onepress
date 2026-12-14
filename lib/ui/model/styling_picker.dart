import 'package:flutter/material.dart';

import '../../app/motion.dart';
import '../../app/theme.dart';
import '../../app/tokens.dart';
import '../../data/models/garment.dart';
import '../../l10n/l10n.dart';
import '../../l10n/labels.dart';
import '../components/chips.dart';
import 'model3d/model3d.dart';

/// Hair cut, hair colour, hijab, sunglasses and jewellery, and (on the 3D
/// model) height and weight. With the hijab on, its colours replace the hair
/// controls.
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
          // Four cuts: 132px squeezed them to "S… M… S…".
          width: 300,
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
        // Height and weight: only the 3D model can change its body.
        ValueListenableBuilder<bool>(
          valueListenable: Model3D.active,
          builder: (context, active, _) =>
              active && Model3D.supported && Model3D.handles(styling, figure)
              ? _BodyControls(
                  figure: figure,
                  styling: styling,
                  onChanged: onChanged,
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

/// Height and weight sliders for the 3D model.
class _BodyControls extends StatelessWidget {
  const _BodyControls({
    required this.figure,
    required this.styling,
    required this.onChanged,
  });

  final ModelFigure figure;
  final ModelStyling styling;
  final ValueChanged<ModelStyling> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final height = styling.heightOf(figure);
    final weight = styling.weightOf(figure);
    return Padding(
      padding: const EdgeInsets.only(top: OPSpace.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Fixed height: "Reset" appearing mid-drag mustn't move the sliders.
          SizedBox(
            height: 36,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l.modelBody.toUpperCase(),
                    style: context.text.labelSmall?.copyWith(
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                if (styling.customBody)
                  TextButton(
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: () => onChanged(styling.withBody()),
                    child: Text(l.modelBodyReset),
                  ),
              ],
            ),
          ),
          _BodySlider(
            label: l.modelHeight,
            valueLabel: l.modelHeightValue(height),
            value: height,
            min: ModelStyling.minHeightCm,
            max: ModelStyling.maxHeightCm,
            onChanged: (v) => onChanged(
              styling.withBody(heightCm: v, weightKg: styling.weightKg),
            ),
          ),
          _BodySlider(
            label: l.modelWeight,
            valueLabel: l.modelWeightValue(weight),
            value: weight,
            min: ModelStyling.minWeightKg,
            max: ModelStyling.maxWeightKg,
            onChanged: (v) => onChanged(
              styling.withBody(heightCm: styling.heightCm, weightKg: v),
            ),
          ),
        ],
      ),
    );
  }
}

class _BodySlider extends StatelessWidget {
  const _BodySlider({
    required this.label,
    required this.valueLabel,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final String valueLabel;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    return Row(
      children: [
        SizedBox(width: 64, child: Text(label, style: context.text.bodySmall)),
        Expanded(
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 3,
              activeTrackColor: op.primary,
              thumbColor: op.primary,
              inactiveTrackColor: op.ink.withValues(alpha: 0.12),
              overlayColor: op.primary.withValues(alpha: 0.12),
            ),
            child: Slider(
              value: value.clamp(min, max).toDouble(),
              min: min.toDouble(),
              max: max.toDouble(),
              divisions: max - min,
              semanticFormatterCallback: (_) => valueLabel,
              onChanged: (v) => onChanged(v.round()),
            ),
          ),
        ),
        SizedBox(
          width: 64,
          child: Text(
            valueLabel,
            textAlign: TextAlign.end,
            style: context.text.bodySmall?.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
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
