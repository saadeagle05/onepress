import 'package:flutter/material.dart';

import '../../data/models/garment.dart';
import '../../l10n/l10n.dart';
import '../../l10n/labels.dart';
import '../components/chips.dart';

/// Woman / Man switch for the 2D model.
class FigurePicker extends StatelessWidget {
  const FigurePicker({
    super.key,
    required this.selected,
    required this.onChanged,
    this.width = 168,
    this.height = 36,
  });

  final ModelFigure selected;
  final ValueChanged<ModelFigure> onChanged;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.modelLabel,
      container: true,
      child: SlidingToggle(
        options: [for (final f in ModelFigure.values) f.labelOf(context)],
        selectedIndex: selected.index,
        onChanged: (i) => onChanged(ModelFigure.values[i]),
        width: width,
        height: height,
      ),
    );
  }
}
