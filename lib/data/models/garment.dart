import 'package:flutter/painting.dart';

import '../../app/tokens.dart';

/// The layers the Outfit Builder dresses, in the order they're stacked above
/// the body: bottoms, shoes, top, outerwear, then accessories. Shoes sit
/// under the top so a long dress or abaya falls over them.
enum GarmentSlot {
  bottom('Bottoms'),
  shoes('Shoes'),
  top('Tops & dresses'),

  /// Blazers, coats, jackets and overshirts, worn over the top.
  outerwear('Jackets'),

  /// A bag, watch, sunglasses or cap.
  accessory('Accessories');

  const GarmentSlot(this.label);
  final String label;

  /// Reads a slot name from the backend. `jacket` is the old name for
  /// [outerwear].
  static GarmentSlot? parse(Object? name) => name == 'jacket'
      ? GarmentSlot.outerwear
      : GarmentSlot.values.where((s) => s.name == name).firstOrNull;
}

/// Every clothing template the drawn model can wear. Each is drawn for the
/// model's body and pose, takes any colour and [GarmentPattern], and fits
/// both figures, so one template serves many products.
///
/// To add one: add a value here, then a `case` in `paintGarment`
/// (lib/ui/model/figure/garments.dart). See docs/model-garments.md.
enum GarmentType {
  // Tops.
  tshirt(GarmentSlot.top),
  shirt(GarmentSlot.top),
  polo(GarmentSlot.top),
  blouse(GarmentSlot.top),
  hoodie(GarmentSlot.top),
  sweater(GarmentSlot.top),
  tankTop(GarmentSlot.top),

  // Outerwear, worn open over the top.
  blazer(GarmentSlot.outerwear),
  denimJacket(GarmentSlot.outerwear),
  leatherJacket(GarmentSlot.outerwear),
  overshirt(GarmentSlot.outerwear),
  coat(GarmentSlot.outerwear),
  trackJacket(GarmentSlot.outerwear),

  // Dresses replace both the top and the bottoms.
  miniDress(GarmentSlot.top, fullLength: true),
  midiDress(GarmentSlot.top, fullLength: true),
  maxiDress(GarmentSlot.top, fullLength: true),
  shirtDress(GarmentSlot.top, fullLength: true),

  /// Abayas, kaftans, kanduras and thobes.
  robe(GarmentSlot.top, fullLength: true),

  // Bottoms.
  straightJeans(GarmentSlot.bottom),
  skinnyJeans(GarmentSlot.bottom),
  wideLegJeans(GarmentSlot.bottom),
  trousers(GarmentSlot.bottom),
  joggers(GarmentSlot.bottom),
  leggings(GarmentSlot.bottom),
  miniSkirt(GarmentSlot.bottom),
  pleatedSkirt(GarmentSlot.bottom),
  midiSkirt(GarmentSlot.bottom),
  shorts(GarmentSlot.bottom),

  // Shoes.
  sneakers(GarmentSlot.shoes),
  heels(GarmentSlot.shoes),
  boots(GarmentSlot.shoes),
  loafers(GarmentSlot.shoes),
  sandals(GarmentSlot.shoes),

  /// Strappy sandals on a heel (stilettos, block heels, wedges).
  heeledSandals(GarmentSlot.shoes),

  // Accessories.
  bag(GarmentSlot.accessory),
  watch(GarmentSlot.accessory),
  sunglasses(GarmentSlot.accessory),
  cap(GarmentSlot.accessory);

  const GarmentType(this.slot, {this.fullLength = false});

  /// The layer it goes on.
  final GarmentSlot slot;

  /// Dresses, abayas, kaftans, kanduras: worn without separate bottoms.
  final bool fullLength;

  /// Old names from before the templates were split up.
  static const _aliases = {
    'tee': GarmentType.tshirt,
    't-shirt': GarmentType.tshirt,
    'knit': GarmentType.sweater,
    'dress': GarmentType.midiDress,
    'skirt': GarmentType.midiSkirt,
    'jeans': GarmentType.straightJeans,
    'tank': GarmentType.tankTop,
    'jacket': GarmentType.denimJacket,
    'heeled_sandals': GarmentType.heeledSandals,
  };

  /// Reads a type name from the backend (`midiDress`), or an old name
  /// (`dress`, `tee`, `knit`, `skirt`). Null if unknown.
  static GarmentType? parse(Object? name) {
    if (name is! String) return null;
    return GarmentType.values.where((t) => t.name == name).firstOrNull ??
        _aliases[name];
  }
}

/// The print on a garment. Each template takes any pattern.
enum GarmentPattern {
  plain,
  stripes,
  check,
  floral,

  /// Twill weave and fading, for jeans and denim jackets.
  denim;

  static GarmentPattern parse(Object? name) =>
      GarmentPattern.values.where((p) => p.name == name).firstOrNull ??
      GarmentPattern.plain;
}

/// A colour with a shopper-facing name ("Ecru").
class NamedColour {
  const NamedColour(this.name, this.color);
  final String name;
  final Color color;

  @override
  bool operator ==(Object other) =>
      other is NamedColour && other.name == name && other.color == color;

  @override
  int get hashCode => Object.hash(name, color);
}

/// Fabric and material colours for products and garments.
///
/// These describe the merchandise, not the interface: UI colours still come
/// only from the design tokens. Kept muted so the catalogue stays calm next
/// to the coral brand colour.
abstract final class Fabric {
  static const lightDenim = NamedColour('Light blue', Color(0xFF8FA6C1));
  static const heather = NamedColour('Grey', Color(0xFF6F7278));
  static const nude = NamedColour('Nude', Color(0xFFD9B59A));
  static const brown = NamedColour('Brown', Color(0xFF7A5238));
  static const ecru = NamedColour('Ecru', Color(0xFFEDE3D1));
  static const white = NamedColour('White', Color(0xFFF7F5F0));
  static const black = NamedColour('Black', Color(0xFF262626));
  static const camel = NamedColour('Camel', Color(0xFFB7895D));
  static const denim = NamedColour('Denim', Color(0xFF5E7491));
  static const stone = NamedColour('Stone', Color(0xFFCDC3B2));
  static const olive = NamedColour('Olive', Color(0xFF6D6E48));
  static const navy = NamedColour('Navy', Color(0xFF2E3B53));
  static const sand = NamedColour('Sand', Color(0xFFD8C2A3));
  static const sage = NamedColour('Sage', Color(0xFF9AA58B));
  static const rust = NamedColour('Rust', Color(0xFFB3563B));
  static const blush = NamedColour('Blush', Color(0xFFE6C0B3));
  static const cocoa = NamedColour('Cocoa', Color(0xFF6A4A3A));
  static const silver = NamedColour('Silver', Color(0xFFC8C8C4));
  static const gold = NamedColour('Gold', Color(0xFFC9A25C));
  static const amber = NamedColour('Amber', Color(0xFFC98A3D));
  static const charcoal = NamedColour('Charcoal', Color(0xFF3A3B3A));
  static const terracotta = NamedColour('Terracotta', Color(0xFFC07052));
  static const emerald = NamedColour('Emerald', Color(0xFF2F6B55));
  static const burgundy = NamedColour('Burgundy', Color(0xFF6E2A36));
  static const lilac = NamedColour('Lilac', Color(0xFFB9A7C9));
  static const ivory = NamedColour('Ivory', Color(0xFFF2EBDD));
}

/// What a product looks like on the model: its template, colour and print.
class GarmentSpec {
  const GarmentSpec(
    this.type,
    this.colour, [
    this.pattern = GarmentPattern.plain,
  ]);

  final GarmentType type;
  final NamedColour colour;
  final GarmentPattern pattern;

  GarmentSlot get slot => type.slot;

  bool get fullLength => type.fullLength;

  @override
  bool operator ==(Object other) =>
      other is GarmentSpec &&
      other.type == type &&
      other.colour == colour &&
      other.pattern == pattern;

  @override
  int get hashCode => Object.hash(type, colour, pattern);
}

/// The model's five skin tones.
enum SkinTone {
  light('Light', OPColors.skinLight),
  lightMedium('Light medium', OPColors.skinLightMedium),
  medium('Medium', OPColors.skinMedium),
  mediumDeep('Medium deep', OPColors.skinMediumDeep),
  deep('Deep', OPColors.skinDeep);

  const SkinTone(this.label, this.color);
  final String label;
  final Color color;
}

/// Which figure wears the look on the 2D model.
enum ModelFigure {
  woman('Woman'),
  man('Man');

  const ModelFigure(this.label);
  final String label;
}

/// Hair colours for the 2D model.
enum HairColour {
  black('Black', Color(0xFF1E1E1E)),
  brunette('Brunette', Color(0xFF4A2C1C)),
  blonde('Blonde', Color(0xFFC99A52)),
  auburn('Auburn', Color(0xFF8A3A1C)),
  platinum('Platinum', Color(0xFFE3D8C6));

  const HairColour(this.label, this.color);
  final String label;
  final Color color;
}

/// Hijab colours for the 2D model, matched to the catalogue's fabrics.
enum HijabColour {
  black('Black', Color(0xFF262626)),
  navy('Navy', Color(0xFF2E3B53)),
  sand('Sand', Color(0xFFD8C2A3)),
  blush('Blush', Color(0xFFE6C0B3)),
  sage('Sage', Color(0xFF9AA58B)),
  white('White', Color(0xFFF7F5F0));

  const HijabColour(this.label, this.color);
  final String label;
  final Color color;
}

/// Four haircuts per figure: long, bob, ponytail or braid for her; short,
/// medium, swept or afro for him. The 3D model has all four; the drawn 2D
/// model draws the last two like the first two ([drawn]).
enum HairStyle {
  signature,
  alternate,
  third,
  fourth;

  String label(ModelFigure figure) => switch ((figure, this)) {
    (ModelFigure.woman, HairStyle.signature) => 'Long',
    (ModelFigure.woman, HairStyle.alternate) => 'Bob',
    (ModelFigure.woman, HairStyle.third) => 'Ponytail',
    (ModelFigure.woman, HairStyle.fourth) => 'Braid',
    (ModelFigure.man, HairStyle.signature) => 'Short',
    (ModelFigure.man, HairStyle.alternate) => 'Medium',
    (ModelFigure.man, HairStyle.third) => 'Swept',
    (ModelFigure.man, HairStyle.fourth) => 'Afro',
  };

  /// The cut the drawn 2D model uses: it only draws the first two.
  HairStyle get drawn => switch (this) {
    HairStyle.third => HairStyle.signature,
    HairStyle.fourth => HairStyle.alternate,
    _ => this,
  };
}

/// How the model is styled beyond the clothes: hair, extras and body size.
class ModelStyling {
  const ModelStyling({
    this.hairColour = HairColour.black,
    this.hairStyle = HairStyle.signature,
    this.sunglasses = false,
    this.jewellery = false,
    this.hijab = false,
    this.hijabColour = HijabColour.black,
    this.heightCm,
    this.weightKg,
  });

  /// Body height and weight the shopper set for the 3D model; null keeps
  /// the figure's own (see [defaultHeightCm] and [defaultWeightKg]).
  final int? heightCm;
  final int? weightKg;

  static const minHeightCm = 145;
  static const maxHeightCm = 205;
  static const minWeightKg = 40;
  static const maxWeightKg = 140;

  /// The 3D models as built (tool/model3d, `BODY` in viewer.js).
  static int defaultHeightCm(ModelFigure figure) =>
      figure == ModelFigure.woman ? 170 : 186;
  static int defaultWeightKg(ModelFigure figure) =>
      figure == ModelFigure.woman ? 60 : 80;

  int heightOf(ModelFigure figure) => heightCm ?? defaultHeightCm(figure);
  int weightOf(ModelFigure figure) => weightKg ?? defaultWeightKg(figure);

  /// Whether the shopper changed height or weight.
  bool get customBody => heightCm != null || weightKg != null;

  /// The same styling with this body size (null = the figure's own).
  ModelStyling withBody({int? heightCm, int? weightKg}) => ModelStyling(
    hairColour: hairColour,
    hairStyle: hairStyle,
    sunglasses: sunglasses,
    jewellery: jewellery,
    hijab: hijab,
    hijabColour: hijabColour,
    heightCm: heightCm,
    weightKg: weightKg,
  );

  static const standard = ModelStyling();

  final HairColour hairColour;
  final HairStyle hairStyle;
  final bool sunglasses;
  final bool jewellery;

  /// A hijab over the hair. Only drawn on the woman.
  final bool hijab;
  final HijabColour hijabColour;

  /// Whether [figure] is wearing the hijab.
  bool hijabOn(ModelFigure figure) => hijab && figure == ModelFigure.woman;

  ModelStyling copyWith({
    HairColour? hairColour,
    HairStyle? hairStyle,
    bool? sunglasses,
    bool? jewellery,
    bool? hijab,
    HijabColour? hijabColour,
  }) => ModelStyling(
    hairColour: hairColour ?? this.hairColour,
    hairStyle: hairStyle ?? this.hairStyle,
    sunglasses: sunglasses ?? this.sunglasses,
    jewellery: jewellery ?? this.jewellery,
    hijab: hijab ?? this.hijab,
    hijabColour: hijabColour ?? this.hijabColour,
    heightCm: heightCm,
    weightKg: weightKg,
  );

  Map<String, Object> toJson() => {
    'hairColour': hairColour.name,
    'hairStyle': hairStyle.name,
    'sunglasses': sunglasses,
    'jewellery': jewellery,
    'hijab': hijab,
    'hijabColour': hijabColour.name,
    'heightCm': ?heightCm,
    'weightKg': ?weightKg,
  };

  /// Reads [toJson] output. Anything missing or unknown falls back to the
  /// standard styling.
  static ModelStyling fromJson(Object? raw) {
    if (raw is! Map) return standard;
    return ModelStyling(
      hairColour:
          HairColour.values.asNameMap()[raw['hairColour']] ?? HairColour.black,
      hairStyle:
          HairStyle.values.asNameMap()[raw['hairStyle']] ?? HairStyle.signature,
      sunglasses: raw['sunglasses'] == true,
      jewellery: raw['jewellery'] == true,
      hijab: raw['hijab'] == true,
      hijabColour:
          HijabColour.values.asNameMap()[raw['hijabColour']] ??
          HijabColour.black,
      heightCm: _intIn(raw['heightCm'], minHeightCm, maxHeightCm),
      weightKg: _intIn(raw['weightKg'], minWeightKg, maxWeightKg),
    );
  }

  static int? _intIn(Object? v, int min, int max) =>
      v is num ? v.round().clamp(min, max) : null;

  @override
  bool operator ==(Object other) =>
      other is ModelStyling &&
      other.hairColour == hairColour &&
      other.hairStyle == hairStyle &&
      other.sunglasses == sunglasses &&
      other.jewellery == jewellery &&
      other.hijab == hijab &&
      other.hijabColour == hijabColour &&
      other.heightCm == heightCm &&
      other.weightKg == weightKg;

  @override
  int get hashCode => Object.hash(
    hairColour,
    hairStyle,
    sunglasses,
    jewellery,
    hijab,
    hijabColour,
    heightCm,
    weightKg,
  );
}
