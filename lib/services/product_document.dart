
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/painting.dart';

import '../app/currency.dart';
import '../data/garment_guess.dart';
import '../data/models/garment.dart';
import '../data/models/product.dart';
import '../data/models/store.dart';

/// How a [Product] is stored in the `products` collection. The document id
/// is the product id (`p01`).
///
/// ```text
/// name, brand              strings
/// category                 "women" | "men" | "tech" | "home"
/// subcategory              "womenDresses", "menJeans", ... (Subcategory.name)
/// gender                   "women" | "men" | "unisex"
/// imageUrl                 https link, or the bundled photo's asset path
/// colors                   [{name: "Ecru", hex: "#EDE3D1"}]
/// sizes                    ["S", "M", "L"]
/// prices                   {amazon|trendyol|shein: {price, currency: "TRY",
///                           url, inStock, updatedAt, originalPrice?}}
///                          Only the stores that sell it.
/// stores                   ["amazon", "shein"]  (keys of prices, for filters)
/// lowestPrice, lowestStore cheapest in-stock price and its store key
/// onSale                   on sale at the cheapest store, or price dropped
/// createdAt, updatedAt     timestamps
///
/// Shown by the app, filled for the sample products:
/// description, highlights, specs, rating, reviewCount, trending,
/// dealEndsAt, previousPrice, art, layerImage
///
/// How the drawn model wears it (Outfit Builder and home page):
/// garmentType   a GarmentType name: "tshirt", "midiDress", "skinnyJeans"...
/// colorHex      "#RRGGBB", the colour it's drawn in
/// colorName     optional shopper-facing name of that colour ("Ecru")
/// pattern       "plain" | "stripes" | "check" | "floral" | "denim"
/// layer         "top" | "bottom" | "shoes" | "outerwear" | "accessory"
///               (optional: the template's layer is used otherwise)
/// ```
///
/// Older documents with `garment: {style, colour: {name, hex}}` are still
/// read; old style names (`tee`, `knit`, `dress`, `skirt`) map to the new
/// templates.
///
/// `stores`, `lowestPrice`, `lowestStore` and `onSale` are worked out from
/// `prices` by [encode]; whatever updates prices (the seed script, the
/// price-update function) must write them too.
abstract final class ProductDocument {
  static const collection = 'products';

  /// Every price is in Turkish lira.
  static const currency = 'TRY';

  /// The document for [p]. Dates are [DateTime]s, which Firestore stores as
  /// timestamps. [now] fills `createdAt`, `updatedAt` and any price without
  /// its own update time.
  static Map<String, Object?> encode(Product p, {required DateTime now}) {
    final best = p.bestOffer;
    return {
      'name': p.title,
      'brand': p.brand,
      'category': p.category.name,
      'subcategory': p.subcategory.name,
      'gender': p.gender.name,
      'imageUrl': p.imageUrl,
      'colors': [for (final c in p.colours) _colour(c)],
      'sizes': p.sizes,
      'prices': {
        for (final o in p.offers)
          o.store.key: {
            'price': o.price,
            'currency': currency,
            'url': o.url,
            'inStock': o.inStock,
            'updatedAt': o.updatedAt ?? now,
            if (o.originalPrice != null) 'originalPrice': o.originalPrice,
          },
      },
      'stores': [for (final o in p.offers) o.store.key],
      'lowestPrice': best.price,
      'lowestStore': best.store.key,
      'onSale': p.onSale,
      'description': p.description,
      'highlights': p.highlights,
      'specs': p.specs,
      'rating': p.rating,
      'reviewCount': p.reviewCount,
      'trending': p.trending,
      'dealEndsAt': p.dealEndsAt,
      'previousPrice': p.previousPrice,
      'art': {
        'kind': p.art.kind.name,
        'colour': hex(p.art.colour),
        'accent': p.art.accent == null ? null : hex(p.art.accent!),
      },
      'garmentType': p.garment?.type.name,
      'colorHex': p.garment == null ? null : hex(p.garment!.colour.color),
      'colorName': p.garment?.colour.name,
      'pattern': p.garment?.pattern.name,
      'layer': p.layer?.name,
      'layerImage': {for (final e in p.layerImage.entries) e.key.name: e.value},
      'createdAt': now,
      'updatedAt': now,
    };
  }

  /// The product stored as [data] under [id], or null if the document is
  /// missing something a product needs (a known subcategory and at least
  /// one price).
  static Product? decode(String id, Map<String, Object?> data) {
    final sub = _enum(Subcategory.values, data['subcategory']);
    if (sub == null) return null;

    final offers = <StoreOffer>[];
    final prices = data['prices'];
    if (prices is Map) {
      for (final store in Store.shown) {
        final raw = prices[store.key];
        if (raw is! Map) continue;
        final price = raw['price'];
        if (price is! num) continue;
        // AliExpress prices are in dollars for the East Africa shop and in
        // lira for the Türkiye one: a price in the other shop's money isn't
        // this shop's offer.
        final money = raw['currency'];
        if (money is String && money != AppCurrency.code) continue;
        final original = raw['originalPrice'];
        offers.add(
          StoreOffer(
            store: store,
            price: price.toDouble(),
            originalPrice: original is num ? original.toDouble() : null,
            url: raw['url'] is String
                ? raw['url'] as String
                : store.affiliateSearch(_string(data['name'])),
            inStock: raw['inStock'] != false,
            updatedAt: date(raw['updatedAt']),
          ),
        );
      }
    }
    if (offers.isEmpty) return null;

    final art = data['art'];
    final layerImage = data['layerImage'];

    return Product(
      id: id,
      title: _string(data['name']),
      brand: _string(data['brand']),
      subcategory: sub,
      gender:
          _enum(Gender.values, data['gender']) ??
          Gender.forSection(sub.section),
      offers: offers,
      rating: _double(data['rating']),
      reviewCount: _double(data['reviewCount']).round(),
      art: art is Map
          ? ProductArtSpec(
              _enum(ArtKind.values, art['kind']) ?? ArtKind.basket,
              parseHex(art['colour']) ?? _fallbackColour,
              accent: parseHex(art['accent']),
            )
          : const ProductArtSpec(ArtKind.basket, _fallbackColour),
      description: _string(data['description']),
      translations: {
        if (data['i18n'] case final Map i18n)
          for (final e in i18n.entries)
            if (e.key is String && e.value is Map)
              e.key as String: {
                for (final f in (e.value as Map).entries)
                  if (f.key is String && f.value is String)
                    f.key as String: f.value as String,
              },
      },
      garment: _garmentOf(data) ?? GarmentGuess.of(_string(data['name']), sub),
      colours: [for (final c in _list(data['colors'])) ?_namedColour(c)],
      sizes: [for (final s in _list(data['sizes'])) ?_stringOrNull(s)],
      highlights: [
        for (final h in _list(data['highlights'])) ?_stringOrNull(h),
      ],
      specs: {
        if (data['specs'] case final Map specs)
          for (final e in specs.entries)
            if (e.key is String && e.value is String)
              e.key as String: e.value as String,
      },
      trending: data['trending'] == true,
      dealEndsAt: date(data['dealEndsAt']),
      previousPrice: data['previousPrice'] is num
          ? (data['previousPrice'] as num).toDouble()
          : null,
      layer: GarmentSlot.parse(data['layer']),
      layerImage: {
        if (layerImage is Map)
          for (final f in ModelFigure.values)
            if (layerImage[f.name] case final String path) f: path,
      },
      imageUrl: _stringOrNull(data['imageUrl']),
    );
  }

  /// A Firestore timestamp, a [DateTime] or an ISO 8601 string as a
  /// [DateTime]; null for anything else.
  static DateTime? date(Object? raw) => switch (raw) {
    Timestamp t => t.toDate(),
    DateTime d => d,
    String s => DateTime.tryParse(s),
    _ => null,
  };

  /// `#RRGGBB`, or `#AARRGGBB` when not fully opaque.
  static String hex(Color c) {
    final argb = c.toARGB32();
    final rgb = (argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0');
    final a = argb >>> 24;
    return a == 0xFF
        ? '#${rgb.toUpperCase()}'
        : '#${a.toRadixString(16).padLeft(2, '0')}$rgb'.toUpperCase();
  }

  /// Reads [hex]'s format back; null if [raw] isn't one.
  static Color? parseHex(Object? raw) {
    if (raw is! String) return null;
    final digits = raw.startsWith('#') ? raw.substring(1) : raw;
    final value = int.tryParse(digits, radix: 16);
    if (value == null) return null;
    return switch (digits.length) {
      6 => Color(0xFF000000 | value),
      8 => Color(value),
      _ => null,
    };
  }

  static const _fallbackColour = Color(0xFFCDC3B2);

  static Map<String, String> _colour(NamedColour c) => {
    'name': c.name,
    'hex': hex(c.color),
  };

  static NamedColour? _namedColour(Object? raw) {
    if (raw is! Map) return null;
    final name = raw['name'];
    final color = parseHex(raw['hex']);
    if (name is! String || color == null) return null;
    return NamedColour(name, color);
  }

  /// The garment from `garmentType`, `colorHex`, `colorName` and `pattern`,
  /// or else from the older `garment: {style, colour}` map. Null without a
  /// known type and a colour.
  static GarmentSpec? _garmentOf(Map<String, Object?> data) {
    final type = GarmentType.parse(data['garmentType']);
    final color = parseHex(data['colorHex']);
    if (type != null && color != null) {
      final name = data['colorName'];
      return GarmentSpec(
        type,
        NamedColour(name is String ? name : '', color),
        GarmentPattern.parse(data['pattern']),
      );
    }
    final old = data['garment'];
    if (old is! Map) return null;
    final oldType = GarmentType.parse(old['style']);
    final colour = _namedColour(old['colour']);
    if (oldType == null || colour == null) return null;
    return GarmentSpec(oldType, colour, GarmentPattern.parse(old['pattern']));
  }

  static T? _enum<T extends Enum>(List<T> values, Object? name) =>
      values.where((v) => v.name == name).firstOrNull;

  static String _string(Object? raw) => raw is String ? raw : '';

  static String? _stringOrNull(Object? raw) => raw is String ? raw : null;

  static double _double(Object? raw) => raw is num ? raw.toDouble() : 0;

  static List<Object?> _list(Object? raw) =>
      raw is List ? raw : const <Object?>[];
}
