import 'package:flutter/painting.dart';

import 'garment.dart';
import 'store.dart';

/// The four sections of the store. Each has its own page with a chip row of
/// its [Subcategory]s.
enum ProductCategory {
  women('Women'),
  men('Men'),
  tech('Tech'),
  home('Home');

  const ProductCategory(this.label);
  final String label;

  /// This section's subcategories, in the order their chips show.
  List<Subcategory> get subcategories =>
      Subcategory.values.where((s) => s.section == this).toList();
}

/// Who a product is for. Women's and men's products never share a page.
enum Gender {
  women('Women'),
  men('Men'),
  unisex('Unisex');

  const Gender(this.label);
  final String label;

  /// Women's section → women, Men's → men, Tech and Home → unisex.
  static Gender forSection(ProductCategory section) => switch (section) {
    ProductCategory.women => Gender.women,
    ProductCategory.men => Gender.men,
    _ => Gender.unisex,
  };
}

/// What shoppers browse within a section, ordered by what sells most.
enum Subcategory {
  womenDresses(ProductCategory.women, 'Dresses', 'dresses'),
  womenJeans(ProductCategory.women, 'Jeans', 'jeans'),
  womenActivewear(ProductCategory.women, 'Activewear', 'activewear'),
  womenHandbags(ProductCategory.women, 'Handbags', 'handbags'),
  womenShoes(ProductCategory.women, 'Shoes', 'shoes'),
  womenCoats(ProductCategory.women, 'Coats & Jackets', 'coats-jackets'),
  womenSwimwear(ProductCategory.women, 'Swimwear', 'swimwear'),
  womenBeauty(ProductCategory.women, 'Beauty', 'beauty'),
  womenClothing(ProductCategory.women, 'Clothing', 'clothing'),
  womenAccessories(
    ProductCategory.women,
    'Jewelry & Accessories',
    'jewelry-accessories',
  ),

  menJeans(ProductCategory.men, 'Jeans', 'jeans'),
  menShirts(ProductCategory.men, 'Shirts & Tees', 'shirts-tees'),
  menOvershirts(ProductCategory.men, 'Overshirts', 'overshirts'),
  menSportswear(ProductCategory.men, 'Sportswear', 'sportswear'),
  menShoes(ProductCategory.men, 'Shoes', 'shoes'),
  menWatches(ProductCategory.men, 'Watches', 'watches'),
  menAccessories(
    ProductCategory.men,
    'Wallets & Accessories',
    'wallets-accessories',
  ),
  menGrooming(ProductCategory.men, 'Grooming', 'grooming'),
  menCoats(ProductCategory.men, 'Coats & Jackets', 'coats-jackets'),
  menClothing(ProductCategory.men, 'Clothing', 'clothing'),

  techAudio(ProductCategory.tech, 'Earbuds & Headphones', 'earbuds-headphones'),
  techSmartwatches(ProductCategory.tech, 'Smartwatches', 'smartwatches'),
  techPhoneAccessories(
    ProductCategory.tech,
    'Phone Accessories',
    'phone-accessories',
  ),
  techChargers(
    ProductCategory.tech,
    'Chargers & Power Banks',
    'chargers-power-banks',
  ),
  techSpeakers(ProductCategory.tech, 'Speakers', 'speakers'),
  techGadgets(
    ProductCategory.tech,
    'Projectors & Gadgets',
    'projectors-gadgets',
  ),

  homeLamps(ProductCategory.home, 'Lamps', 'lamps'),
  homeBedding(ProductCategory.home, 'Bedding', 'bedding'),
  homeKitchen(ProductCategory.home, 'Kitchen', 'kitchen'),
  homeStorage(ProductCategory.home, 'Storage', 'storage'),
  homeDecor(ProductCategory.home, 'Decor & Candles', 'decor-candles'),
  homeOutdoor(ProductCategory.home, 'Outdoor & Sports', 'outdoor-sports');

  const Subcategory(this.section, this.label, this.slug);

  /// The model layer for pieces from here that don't say which layer they
  /// go on (no `layer` and no `garmentType`): dresses and shirts as tops,
  /// jeans as bottoms, coats and overshirts over the top, bags and watches
  /// as accessories. Such pieces are worn in the Outfit Builder and listed
  /// as "Preview coming soon" until they get a `garmentType`.
  GarmentSlot? get modelSlot => switch (this) {
    womenDresses || menShirts => GarmentSlot.top,
    womenJeans || menJeans => GarmentSlot.bottom,
    womenShoes || menShoes => GarmentSlot.shoes,
    womenCoats || menOvershirts => GarmentSlot.outerwear,
    womenHandbags ||
    menWatches ||
    menAccessories ||
    techSmartwatches => GarmentSlot.accessory,
    _ => null,
  };

  /// The section page this subcategory belongs to.
  final ProductCategory section;
  final String label;

  /// Used in links: `/search?category=women&sub=dresses`.
  final String slug;

  /// The subcategory of [section] with [slug], if any.
  static Subcategory? fromSlug(ProductCategory? section, String? slug) {
    if (section == null || slug == null) return null;
    return Subcategory.values
        .where((s) => s.section == section && s.slug == slug)
        .firstOrNull;
  }
}

/// What the drawn product art shows. Clothing kinds reuse the 2D model's
/// garment drawings, so a product looks the same in its card and on the model.
enum ArtKind {
  shirt,
  tee,
  knit,
  trousers,
  skirt,
  shorts,
  sneakers,
  boots,
  handbag,
  watch,
  sunglasses,
  headphones,
  phone,
  perfume,
  serum,
  candle,
  mug,
  lamp,

  /// Tech and home objects added with the best-seller catalogue.
  speaker,
  pillow,
  basket,
  wallet,

  /// Dresses and full-length robes (abayas, kaftans, kanduras, thobes).
  /// Drawn with the 2D model's garment drawings, like the other clothing.
  dress,
  robe,
  cap,
  sandals,

  /// Women's accessories and beauty: drawn as objects, not worn on the model.
  heels,
  scarf,
  jewellery,
  headband,
  makeup;

  /// The garment template this art kind draws, if it is clothing. Product
  /// cards draw these with the model's own garment drawings.
  GarmentType? get garmentType => switch (this) {
    ArtKind.shirt => GarmentType.shirt,
    ArtKind.tee => GarmentType.tshirt,
    ArtKind.knit => GarmentType.sweater,
    ArtKind.dress => GarmentType.midiDress,
    ArtKind.robe => GarmentType.robe,
    ArtKind.trousers => GarmentType.trousers,
    ArtKind.skirt => GarmentType.midiSkirt,
    ArtKind.shorts => GarmentType.shorts,
    ArtKind.sneakers => GarmentType.sneakers,
    ArtKind.boots => GarmentType.boots,
    _ => null,
  };
}

/// Instructions for drawing a product: what it is and its colours.
class ProductArtSpec {
  const ProductArtSpec(this.kind, this.colour, {this.accent});
  final ArtKind kind;
  final Color colour;

  /// Secondary colour: hardware, caps, watch cases, lamp bases.
  final Color? accent;
}

/// One store's listing of a product.
class StoreOffer {
  const StoreOffer({
    required this.store,
    required this.price,
    required this.url,
    this.originalPrice,
    this.inStock = true,
    this.updatedAt,
  });

  final Store store;

  /// Price in Turkish lira (see AppCurrency).
  final double price;

  /// Pre-sale price in Turkish lira, if on sale.
  final double? originalPrice;

  /// Affiliate link.
  final String url;

  /// Whether the store has it in stock right now.
  final bool inStock;

  /// When this price was last checked. Null for sample data.
  final DateTime? updatedAt;

  bool get onSale => originalPrice != null && originalPrice! > price;
}

class Product {
  const Product({
    required this.id,
    required this.title,
    required this.brand,
    required this.subcategory,
    required this.gender,
    required this.offers,
    required this.rating,
    required this.reviewCount,
    required this.art,
    required this.description,
    this.garment,
    this.colours = const [],
    this.sizes = const [],
    this.highlights = const [],
    this.specs = const {},
    this.trending = false,
    this.dealEndsAt,
    this.previousPrice,
    this.layer,
    this.layerImage = const {},
    this.imageUrl,
    this.images = const [],
    this.translations = const {},
  }) : assert(offers.length > 0, 'A product needs at least one store offer');

  /// Names and descriptions in other languages (`i18n` in the backend):
  /// language code → {'name': …, 'description': …}. Applied by [localized].
  final Map<String, Map<String, String>> translations;

  /// This product with its name and description in [lang], where the
  /// admin has translated them; otherwise unchanged.
  Product localized(String lang) {
    final t = translations[lang];
    if (t == null) return this;
    final name = (t['name'] ?? '').trim();
    final text = (t['description'] ?? '').trim();
    if (name.isEmpty && text.isEmpty) return this;
    return Product(
      id: id,
      title: name.isEmpty ? title : name,
      brand: brand,
      subcategory: subcategory,
      gender: gender,
      offers: offers,
      rating: rating,
      reviewCount: reviewCount,
      art: art,
      description: text.isEmpty ? description : text,
      garment: garment,
      colours: colours,
      sizes: sizes,
      highlights: highlights,
      specs: specs,
      trending: trending,
      dealEndsAt: dealEndsAt,
      previousPrice: previousPrice,
      layer: layer,
      layerImage: layerImage,
      imageUrl: imageUrl,
      images: images,
      translations: translations,
    );
  }

  final String id;
  final String title;
  final String brand;

  /// Where it sits within its section ("Dresses" in Women).
  final Subcategory subcategory;

  /// Who it is for. Always matches the section: women's products are only
  /// in Women, men's only in Men.
  final Gender gender;

  /// One offer per store that sells it.
  final List<StoreOffer> offers;
  final double rating;
  final int reviewCount;
  final ProductArtSpec art;
  final String description;

  /// How the drawn model wears it: `garmentType`, `colorHex` and `pattern`
  /// in the backend. Null when there's no template for it yet: it can
  /// still be worn (see [modelSlot]) and shows "Preview coming soon".
  final GarmentSpec? garment;
  final List<NamedColour> colours;
  final List<String> sizes;
  final List<String> highlights;
  final Map<String, String> specs;
  final bool trending;

  /// When the flash deal on this product ends, if it has one.
  final DateTime? dealEndsAt;

  /// The best price before the latest drop. Drives "Price dropped" badges.
  final double? previousPrice;

  /// The layer it goes on in the Outfit Builder: top, bottom, shoes,
  /// outerwear or accessory. Leave null to work it out from the garment
  /// template, then the subcategory (see [modelSlot]).
  final GarmentSlot? layer;

  /// Its transparent cut-out for each model figure, relative to the model
  /// pictures folder (`ModelArt.root`), e.g.
  /// `{ModelFigure.woman: 'woman/pieces/p02.webp'}`. Leave empty to use
  /// `<figure>/pieces/<id>.webp`. Cards and product pages keep using the
  /// normal product photo.
  final Map<ModelFigure, String> layerImage;

  /// The product picture's web address (`https://...`), from the backend.
  /// Anything else (or null) shows a plain placeholder.
  final String? imageUrl;

  /// More pictures of it (`images` in the backend), main one first. Empty
  /// when it only has [imageUrl].
  final List<String> images;

  /// Every picture to show on its page, as web addresses, main one first:
  /// [images], or else [imageUrl] alone. Empty when it has no photo.
  List<String> get photos {
    bool web(String? u) =>
        u != null &&
        (Uri.tryParse(u)?.hasScheme ?? false) &&
        u.startsWith('http');
    final all = [
      for (final u in images)
        if (web(u)) u,
    ];
    if (all.isNotEmpty) return all;
    return [if (web(imageUrl)) imageUrl!];
  }

  /// The section it is shown in: Women, Men, Tech or Home.
  ProductCategory get section => subcategory.section;

  /// Same as [section]. Kept so search filters and links read naturally.
  ProductCategory get category => subcategory.section;

  /// The cheapest offer that is in stock, or the cheapest of all if no
  /// store has it.
  StoreOffer get bestOffer {
    final inStock = offers.where((o) => o.inStock);
    return (inStock.isEmpty ? offers : inStock).reduce(
      (a, b) => b.price < a.price ? b : a,
    );
  }

  /// Whether at least one store has it in stock.
  bool get inStock => offers.any((o) => o.inStock);

  /// Whether it is on sale or its price just dropped.
  bool get onSale => originalPrice != null || priceDropped;

  /// Cheapest price, in Turkish lira.
  double get price => bestOffer.price;

  /// The store with the cheapest price.
  Store get store => bestOffer.store;

  double? get originalPrice => bestOffer.originalPrice;

  bool get onMultipleStores => offers.length > 1;

  bool get priceDropped => previousPrice != null && previousPrice! > price;

  /// Whether the drawn model has a template for it.
  bool get isGarment => garment != null;

  /// Its garment template, if it has one.
  GarmentType? get garmentType => garment?.type;

  /// Its print on the model (plain when it has no template).
  GarmentPattern get pattern => garment?.pattern ?? GarmentPattern.plain;

  /// The model layer it goes on, or null if it never goes on the model:
  /// [layer] if set, else its template's, else its subcategory's.
  GarmentSlot? get modelSlot => layer ?? garment?.slot ?? subcategory.modelSlot;

  /// Whether [figure] may wear this: the woman can wear women's, men's and
  /// unisex pieces; the man only men's and unisex. Whether there's a
  /// drawing or a picture of it on the model is checked separately.
  bool wearableBy(ModelFigure figure) =>
      modelSlot != null &&
      (figure == ModelFigure.woman || gender != Gender.women);

  bool get hasDeal => dealEndsAt != null && dealEndsAt!.isAfter(DateTime.now());

  /// "Maison Sable Wide-leg pleated trousers" — used for search links.
  String get fullName => '$brand $title';

  StoreOffer? offerFrom(Store store) =>
      offers.where((o) => o.store == store).firstOrNull;

  @override
  bool operator ==(Object other) => other is Product && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
