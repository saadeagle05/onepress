import 'dart:ui' show Locale;

import '../../l10n/app_localizations.dart';
import 'garment.dart';
import 'product.dart';
import 'store.dart';

/// A look on the 2D model: at most one piece per slot.
class Outfit {
  const Outfit({
    this.top,
    this.bottom,
    this.shoes,
    this.outerwear,
    this.accessory,
  });

  static const empty = Outfit();

  final Product? top;
  final Product? bottom;
  final Product? shoes;

  /// A blazer, coat, jacket or overshirt over the top.
  final Product? outerwear;

  /// A bag, watch, sunglasses or cap.
  final Product? accessory;

  Product? operator [](GarmentSlot slot) => switch (slot) {
    GarmentSlot.top => top,
    GarmentSlot.bottom => bottom,
    GarmentSlot.shoes => shoes,
    GarmentSlot.outerwear => outerwear,
    GarmentSlot.accessory => accessory,
  };

  /// A copy with [slot] holding [piece] (or emptied, when null).
  Outfit _with(GarmentSlot slot, Product? piece) => Outfit(
    top: slot == GarmentSlot.top ? piece : top,
    bottom: slot == GarmentSlot.bottom ? piece : bottom,
    shoes: slot == GarmentSlot.shoes ? piece : shoes,
    outerwear: slot == GarmentSlot.outerwear ? piece : outerwear,
    accessory: slot == GarmentSlot.accessory ? piece : accessory,
  );

  /// Chosen pieces, in display order: top, outerwear, bottom, shoes,
  /// accessory.
  List<Product> get pieces => [?top, ?outerwear, ?bottom, ?shoes, ?accessory];

  bool get isEmpty => pieces.isEmpty;

  /// Sum of each piece's cheapest price, in Turkish lira.
  double get total => pieces.fold(0, (sum, p) => sum + p.price);

  /// Stores the look is bought from (each piece's cheapest store).
  Set<Store> get stores => pieces.map((p) => p.store).toSet();

  bool contains(Product product) => pieces.contains(product);

  /// The figure to show this look on when nobody chose one: the man for a
  /// look of men's (and unisex) pieces, otherwise the woman.
  ModelFigure get suggestedFigure =>
      pieces.any((p) => p.gender == Gender.men) &&
          !pieces.any((p) => p.gender == Gender.women)
      ? ModelFigure.man
      : ModelFigure.woman;

  /// True when a dress or abaya is on, so there are no separate bottoms.
  bool get isFullLength => top?.garment?.fullLength ?? false;

  /// Puts [piece] on, replacing whatever was in its slot. A dress or abaya
  /// replaces the top and the bottoms; bottoms take off a dress or abaya.
  Outfit wear(Product piece) {
    final slot = piece.modelSlot;
    assert(slot != null, '${piece.id} does not go on the model');
    if (slot == null) return this;
    var look = _with(slot, piece);
    if (slot == GarmentSlot.top && (piece.garment?.fullLength ?? false)) {
      look = look._with(GarmentSlot.bottom, null);
    } else if (slot == GarmentSlot.bottom && isFullLength) {
      look = look._with(GarmentSlot.top, null);
    }
    return look;
  }

  /// Takes off whatever is in [slot].
  Outfit remove(GarmentSlot slot) => _with(slot, null);

  /// Keeps only the pieces [figure] can wear.
  Outfit wearableBy(ModelFigure figure) => GarmentSlot.values.fold(
    this,
    (look, slot) =>
        look[slot]?.wearableBy(figure) ?? true ? look : look._with(slot, null),
  );

  /// Wears [piece], or takes it off if it's already on.
  Outfit toggle(Product piece) {
    if (contains(piece)) return remove(piece.modelSlot!);
    return wear(piece);
  }

  /// "linen camp-collar shirt, wide-leg pleated trousers and leather court
  /// sneakers" — for screen readers, in [l]'s language (pass
  /// `context.l10n`; English only when left out).
  String describe([AppLocalizations? l]) {
    l ??= lookupAppLocalizations(const Locale('en'));
    final names = pieces.map((p) => p.title.toLowerCase()).toList();
    if (names.isEmpty) return l.outfitBaseLayers;
    return listJoin(l, names);
  }

  @override
  bool operator ==(Object other) =>
      other is Outfit &&
      other.top == top &&
      other.bottom == bottom &&
      other.shoes == shoes &&
      other.outerwear == outerwear &&
      other.accessory == accessory;

  @override
  int get hashCode => Object.hash(top, bottom, shoes, outerwear, accessory);
}

/// A look the user saved.
class SavedLook {
  const SavedLook({
    required this.id,
    required this.name,
    required this.outfit,
    required this.skinTone,
    this.figure = ModelFigure.woman,
    this.styling = ModelStyling.standard,
    required this.savedAt,
  });

  final String id;
  final String name;
  final Outfit outfit;
  final SkinTone skinTone;
  final ModelFigure figure;
  final ModelStyling styling;
  final DateTime savedAt;
}

/// "a", "a and b", "a, b and c" in the shopper's language.
String listJoin(AppLocalizations l, List<String> items) {
  if (items.length <= 1) return items.join();
  return l.outfitListAnd(
    items.sublist(0, items.length - 1).join(l.outfitListSeparator),
    items.last,
  );
}
