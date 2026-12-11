import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'models/garment.dart';
import 'models/outfit.dart';
import 'models/product.dart';

/// The illustrated model: pictures that replace the drawn 2D model once they
/// exist.
///
/// Every picture is the same size ([canvas], 2:3), with the same pose and
/// camera, so the layers line up when stacked. Pictures are found by name
/// under `assets/model/` (`.webp` or `.png`):
///
/// ```text
/// assets/model/<figure>/body/<tone>-<hair>-<hair colour>.webp
///     woman/body/medium-long-black.webp, man/body/deep-short-brunette.webp
/// assets/model/woman/body/<tone>-hijab-<hijab colour>.webp
/// assets/model/woman/body/<tone>-hijab.webp      (any hijab colour)
/// assets/model/<figure>/pieces/<product id>.webp  (transparent cut-out)
/// assets/model/<figure>/extras/sunglasses.webp
/// assets/model/<figure>/extras/jewellery.webp
/// ```
///
/// `<figure>` is `woman` or `man`; `<tone>` is `light`, `light-medium`,
/// `medium`, `medium-deep` or `deep`; `<hair>` is `long` or `bob` for her,
/// `short` or `medium` for him; colours are the lower-case names in the
/// pickers (`black`, `brunette`, `blonde`, `auburn`, `platinum`).
///
/// A product can also name its picture itself with `Product.layerImage`
/// (a path relative to [root], per figure); otherwise the path above is used.
///
/// A look is shown as pictures whenever the body for that skin tone and hair
/// has one. Pieces worn without a picture yet are left off the model and
/// listed in "Your look" with "Preview coming soon" ([ModelLayers.missing]).
/// Without a body picture, the drawn model shows the whole look, so drawn
/// and illustrated parts are never mixed.
///
/// Build with `--dart-define=MODEL_ROOT=assets/model_placeholder` to try the
/// placeholder set (one body, three pieces).
class ModelArt {
  const ModelArt(this._paths);

  /// No pictures yet: the drawn model is used everywhere.
  static const none = ModelArt({});

  /// The size every picture is made at.
  static const canvas = Size(1024, 1536);

  /// Where the pictures live. `assets/model` unless the build says
  /// otherwise (see the class notes).
  static const root = String.fromEnvironment(
    'MODEL_ROOT',
    defaultValue: 'assets/model',
  );
  static const _extensions = ['webp', 'png'];

  /// Every model picture in the app's assets.
  final Set<String> _paths;

  /// Reads the asset list the build wrote, keeping only model pictures.
  static Future<ModelArt> load(AssetBundle bundle) async {
    final manifest = await AssetManifest.loadFromAssetBundle(bundle);
    return ModelArt({
      for (final path in manifest.listAssets())
        if (path.startsWith('$root/') &&
            _extensions.any((ext) => path.endsWith('.$ext')))
          path,
    });
  }

  bool get isEmpty => _paths.isEmpty;

  /// Whether [figure] has any pictures. When it does, the Outfit Builder
  /// lists the pieces that have pictures rather than the drawn ones.
  bool hasFigure(ModelFigure figure) =>
      _paths.any((p) => p.startsWith('$root/${figure.name}/body/'));

  /// The first of [names] (without extension) that exists, in [folder].
  String? _find(ModelFigure figure, String folder, List<String> names) {
    for (final name in names) {
      for (final ext in _extensions) {
        final path = '$root/${figure.name}/$folder/$name.$ext';
        if (_paths.contains(path)) return path;
      }
    }
    return null;
  }

  /// The body picture for this skin tone, hair or hijab. A hijab body is
  /// either drawn in the hijab's colour (`<tone>-hijab-<colour>`), or plain
  /// (`<tone>-hijab`) with the colour as an extra layer on top
  /// (`extras/hijab-<colour>`, see [layers]).
  String? body(ModelFigure figure, SkinTone tone, ModelStyling styling) {
    final t = toneSlug(tone);
    if (styling.hijabOn(figure)) {
      return _find(figure, 'body', [
        '$t-hijab-${styling.hijabColour.name}',
        '$t-hijab',
      ]);
    }
    final hair = hairSlug(figure, styling.hairStyle);
    return _find(figure, 'body', ['$t-$hair-${styling.hairColour.name}']);
  }

  /// The cut-out of [piece] on [figure]: the product's own
  /// `layerImage` if it names one that exists, else
  /// `<figure>/pieces/<id>`.
  String? piece(ModelFigure figure, Product piece) {
    final named = piece.layerImage[figure];
    if (named != null && _paths.contains('$root/$named')) return '$root/$named';
    return _find(figure, 'pieces', [piece.id]);
  }

  /// Whether the Outfit Builder offers [piece] on [figure]: anything with a
  /// model layer that [figure] may wear (the man never gets women's
  /// pieces). Pieces without a garment template (or, on the pictured model,
  /// without a picture) are worn but listed as "Preview coming soon".
  bool offers(ModelFigure figure, Product piece) => piece.wearableBy(figure);

  /// Whether [figure] can wear [piece] in the builder. Same as [offers].
  bool showsOn(ModelFigure figure, Product piece) => offers(figure, piece);

  /// Whether the model can show [piece] at all, on either figure. Decides
  /// whether a product gets a "Try it on" button.
  bool canShow(Product piece) =>
      ModelFigure.values.any((f) => showsOn(f, piece));

  /// The figure to show [pieces] on: [current] if it shows them all,
  /// otherwise a figure that does. When none shows them all, [current],
  /// or the woman if [current] may not wear one of them.
  ModelFigure figureFor(Iterable<Product> pieces, ModelFigure current) {
    bool showsAll(ModelFigure f) => pieces.every((p) => showsOn(f, p));
    if (showsAll(current)) return current;
    for (final f in ModelFigure.values) {
      if (showsAll(f)) return f;
    }
    return pieces.every((p) => p.wearableBy(current))
        ? current
        : ModelFigure.woman;
  }

  /// Whether [piece] has a picture on [figure].
  bool hasPiece(ModelFigure figure, Product piece) =>
      this.piece(figure, piece) != null;

  String? extra(ModelFigure figure, String name) =>
      _find(figure, 'extras', [name]);

  /// The pictures for this look, bottom to top (body, bottoms, shoes, top,
  /// jacket, accessory, then extras), or null when there is no body picture
  /// for this skin tone and hair and the drawn model should be used instead.
  /// Pieces without a picture are left out and listed in
  /// [ModelLayers.missing]; extras without a picture are left out.
  ModelLayers? layers({
    required Outfit outfit,
    required ModelFigure figure,
    required SkinTone tone,
    required ModelStyling styling,
  }) {
    if (isEmpty) return null;
    final body = this.body(figure, tone, styling);
    if (body == null) return null;
    final pieces = <GarmentSlot, String>{};
    final missing = <Product>[];
    for (final slot in GarmentSlot.values) {
      final piece = outfit[slot];
      if (piece == null) continue;
      final path = this.piece(figure, piece);
      if (path == null) {
        missing.add(piece);
      } else {
        pieces[slot] = path;
      }
    }
    final extras = <String>[
      for (final (on, names) in [
        (styling.sunglasses, ['sunglasses']),
        (styling.jewellery, ['jewellery']),
        // A plain hijab body takes its colour from an extra layer.
        (
          styling.hijabOn(figure) && body.contains('-hijab.'),
          ['hijab-${styling.hijabColour.name}', 'hijab'],
        ),
      ])
        if (on) ?_find(figure, 'extras', names),
    ];
    return ModelLayers(
      body: body,
      pieces: pieces,
      extras: extras,
      missing: missing,
    );
  }

  /// The pieces of [outfit] the model can't show yet: with pictures, those
  /// without one; when drawn, those without a garment template (and a cap
  /// over a hijab). The builder lists them with "Preview coming soon".
  List<Product> notShown({
    required Outfit outfit,
    required ModelFigure figure,
    required SkinTone tone,
    required ModelStyling styling,
  }) {
    final pictured = layers(
      outfit: outfit,
      figure: figure,
      tone: tone,
      styling: styling,
    );
    if (pictured != null) return pictured.missing;
    return [
      for (final p in outfit.pieces)
        if (!p.isGarment ||
            (p.garmentType == GarmentType.cap && styling.hijabOn(figure)))
          p,
    ];
  }

  static String toneSlug(SkinTone tone) => switch (tone) {
    SkinTone.light => 'light',
    SkinTone.lightMedium => 'light-medium',
    SkinTone.medium => 'medium',
    SkinTone.mediumDeep => 'medium-deep',
    SkinTone.deep => 'deep',
  };

  static String hairSlug(ModelFigure figure, HairStyle style) =>
      switch ((figure, style)) {
        (ModelFigure.woman, HairStyle.signature) => 'long',
        (ModelFigure.woman, HairStyle.alternate) => 'bob',
        (ModelFigure.woman, HairStyle.third) => 'ponytail',
        (ModelFigure.woman, HairStyle.fourth) => 'braid',
        (ModelFigure.man, HairStyle.signature) => 'short',
        (ModelFigure.man, HairStyle.alternate) => 'medium',
        (ModelFigure.man, HairStyle.third) => 'swept',
        (ModelFigure.man, HairStyle.fourth) => 'afro',
      };
}

/// One look's pictures, ready to stack.
class ModelLayers {
  const ModelLayers({
    required this.body,
    required this.pieces,
    required this.extras,
    this.missing = const [],
  });

  final String body;

  /// Pieces worn that have no picture yet, so aren't drawn.
  final List<Product> missing;

  /// Piece pictures by slot. Stack them in [GarmentSlot] order.
  final Map<GarmentSlot, String> pieces;

  /// Sunglasses, jewellery and a hijab colour layer, on top of everything.
  final List<String> extras;
}

/// The model pictures bundled with the app. Empty until they load, and in
/// builds with none, so the drawn model shows meanwhile.
final modelArtProvider = FutureProvider<ModelArt>(
  (ref) => ModelArt.load(rootBundle),
);

/// [modelArtProvider]'s pictures, or none while they load.
final modelArtNowProvider = Provider<ModelArt>(
  (ref) => ref.watch(modelArtProvider).value ?? ModelArt.none,
);
