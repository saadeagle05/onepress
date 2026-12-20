import 'dart:convert';

import 'package:flutter/material.dart';

import '../../../data/models/garment.dart';
import '../../../data/models/outfit.dart';
import '../../../data/models/product.dart';
import 'model3d_view_stub.dart'
    if (dart.library.js_interop) 'model3d_view_web.dart'
    as impl;

/// The realistic 3D model (three.js, web only) for the Outfit Builder and
/// the home hero.
///
/// The models are built in Blender from MakeHuman (MPFB2, CC0) by
/// `tool/model3d/` and live in `assets/models/` (`woman.glb`, `man.glb`,
/// skin-tone textures). The viewer script is `web/model3d/viewer.js`
/// (source in `tool/model3d/viewer/`); it is only downloaded when a 3D
/// model first shows.
///
/// When WebGL isn't available, the model fails to load, or the look needs
/// something only the drawn model has (a hijab, sunglasses, jewellery), the
/// 2D model shows instead ([Model3DView.fallback]).
abstract final class Model3D {
  /// Turns the 3D model on or off for the whole app (off in tests, and
  /// with `--dart-define=MODEL_3D=false`).
  static bool enabled = const bool.fromEnvironment(
    'MODEL_3D',
    defaultValue: true,
  );

  /// Whether this platform can show it at all (web with WebGL).
  static bool get supported => enabled && impl.webglSupported();

  /// Set once a 3D model has loaded; the builder then lists pieces without
  /// a 3D template as "Preview coming soon".
  static final ValueNotifier<bool> active = ValueNotifier(false);

  /// The 3D template [type] uses on [figure], or null if there isn't one
  /// yet ("Preview coming soon"). Templates are made once per body and
  /// recoloured per product.
  static String? template(GarmentType type, ModelFigure figure) {
    final woman = figure == ModelFigure.woman;
    return switch (type) {
      GarmentType.tshirt || GarmentType.polo || GarmentType.tankTop => 'tshirt',
      GarmentType.shirt || GarmentType.blouse => 'shirt',
      GarmentType.hoodie || GarmentType.sweater => 'hoodie',
      GarmentType.blazer => 'blazer',
      GarmentType.denimJacket ||
      GarmentType.leatherJacket ||
      GarmentType.overshirt ||
      GarmentType.trackJacket ||
      GarmentType.coat => 'jacket',
      GarmentType.miniDress ||
      GarmentType.midiDress ||
      GarmentType.shirtDress => woman ? 'dress' : null,
      GarmentType.maxiDress => woman ? 'maxi_dress' : null,
      // Abayas, kaftans, jalabiyas; kanzus and thobes on the man.
      GarmentType.robe => 'robe',
      GarmentType.straightJeans => 'jeans_straight',
      GarmentType.skinnyJeans || GarmentType.leggings => 'jeans_skinny',
      GarmentType.wideLegJeans ||
      GarmentType.trousers ||
      GarmentType.joggers => 'trousers',
      GarmentType.miniSkirt || GarmentType.pleatedSkirt => woman ? 'skirt' : null,
      GarmentType.midiSkirt => woman ? 'maxi_skirt' : null,
      GarmentType.shorts => 'shorts',
      GarmentType.sneakers || GarmentType.loafers => 'sneakers',
      GarmentType.heels => woman ? 'heels' : null,
      GarmentType.boots => 'boots',
      GarmentType.sandals => 'sandals',
      GarmentType.heeledSandals => woman ? 'heeled_sandals' : 'sandals',
      // No 3D template yet: the 2D model shows these.
      GarmentType.bag ||
      GarmentType.watch ||
      GarmentType.sunglasses ||
      GarmentType.cap => null,
    };
  }

  /// Whether the 3D model shows [piece] on [figure].
  static bool shows(Product piece, ModelFigure figure) {
    final type = piece.garmentType;
    return type != null && template(type, figure) != null;
  }

  /// Whether the 3D model can show this styling. It has no hijab,
  /// sunglasses or jewellery yet, so those looks stay on the 2D model.
  static bool handles(ModelStyling styling, ModelFigure figure) =>
      !styling.hijabOn(figure) && !styling.sunglasses && !styling.jewellery;

  static String _hex(Color c) =>
      '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

  static String toneSlug(SkinTone tone) => switch (tone) {
    SkinTone.light => 'light',
    SkinTone.lightMedium => 'light_medium',
    SkinTone.medium => 'medium',
    SkinTone.mediumDeep => 'medium_deep',
    SkinTone.deep => 'deep',
  };

  static String hairSlug(ModelFigure figure, HairStyle style) =>
      switch ((figure, style)) {
        (ModelFigure.woman, HairStyle.signature) => 'long',
        (ModelFigure.woman, HairStyle.alternate) => 'bob',
        (ModelFigure.woman, HairStyle.third) => 'ponytail',
        (ModelFigure.woman, HairStyle.fourth) => 'braid',
        (ModelFigure.man, HairStyle.signature) => 'short',
        (ModelFigure.man, HairStyle.alternate) => 'textured',
        (ModelFigure.man, HairStyle.third) => 'swept',
        (ModelFigure.man, HairStyle.fourth) => 'afro',
      };

  /// The look as the viewer reads it.
  static String lookJson({
    required Outfit outfit,
    required ModelFigure figure,
    required SkinTone tone,
    required ModelStyling styling,
  }) {
    final garments = <Map<String, String>>[];
    for (final piece in outfit.pieces) {
      final spec = piece.garment;
      if (spec == null || !piece.wearableBy(figure)) continue;
      final t = template(spec.type, figure);
      if (t == null) continue;
      garments.add({
        'template': t,
        'color': _hex(spec.colour.color),
        'pattern': spec.pattern.name,
      });
    }
    return jsonEncode({
      'gender': figure.name,
      'skinTone': toneSlug(tone),
      'hair': hairSlug(figure, styling.hairStyle),
      'hairColor': _hex(styling.hairColour.color),
      'heightCm': styling.heightOf(figure),
      'weightKg': styling.weightOf(figure),
      'garments': garments,
    });
  }
}

/// Shows the 3D model, with [fallback] (the 2D model) until it is ready, and
/// instead of it whenever 3D can't be shown.
class Model3DView extends StatelessWidget {
  const Model3DView({
    super.key,
    required this.outfit,
    required this.figure,
    required this.skinTone,
    required this.styling,
    required this.fallback,
    this.bounce,
    this.aspectRatio = 0.5,
  });

  final Outfit outfit;
  final ModelFigure figure;
  final SkinTone skinTone;
  final ModelStyling styling;

  /// The 2D model, shown while loading and whenever 3D can't show the look.
  final Widget fallback;

  /// Changing it plays a small turn ("Shuffle").
  final Object? bounce;

  /// Width over height of the space the model gets.
  final double aspectRatio;

  @override
  Widget build(BuildContext context) {
    if (!Model3D.supported || !Model3D.handles(styling, figure)) {
      return fallback;
    }
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return impl.Model3DCanvas(
      look: Model3D.lookJson(
        outfit: outfit,
        figure: figure,
        tone: skinTone,
        styling: styling,
      ),
      bounce: bounce,
      reduceMotion: reduceMotion,
      aspectRatio: aspectRatio,
      fallback: fallback,
    );
  }
}
