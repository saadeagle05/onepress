/// The drawn fashion model and every garment template, in code.
///
/// Everything is drawn on one fixed canvas, [FigureCanvas.size]
/// (300 × 800 units), in the same front-facing standing pose, so any garment
/// lines up with any other. Each figure (woman, man) has its own body
/// landmarks ([Anatomy]); garments are built from those landmarks, so one
/// template fits both figures.
///
/// Layers, bottom to top (see `FashionModel`):
/// hair behind the body → body and face → eyelids (blinking) → bottoms →
/// shoes → top or dress → outerwear → accessory → hair in front, or hijab →
/// sunglasses and jewellery.
library;

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import '../../../data/models/garment.dart';

part 'kit.dart';
part 'anatomy.dart';
part 'body.dart';
part 'head.dart';
part 'cloth.dart';
part 'tops.dart';
part 'lower.dart';
part 'accessories.dart';

/// The shared drawing space.
abstract final class FigureCanvas {
  static const size = Size(300, 800);
  static const centreX = 150.0;
}
