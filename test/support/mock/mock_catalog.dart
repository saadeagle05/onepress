import 'package:flutter/painting.dart';

import 'package:onepress/data/models/collection.dart';
import 'package:onepress/data/models/garment.dart';
import 'package:onepress/data/models/product.dart';
import 'package:onepress/data/models/store.dart';

part 'mock_women.dart';
part 'mock_men.dart';
part 'mock_tech.dart';
part 'mock_home.dart';

/// Mock catalogue built around what sells best online: four sections
/// (Women, Men, Tech, Home), each split into subcategories with 6 products
/// apiece. Titles spell out who it is for, the colour, the material and the
/// type, the way shoppers search.
///
/// Every product gets its section and gender from its subcategory, so a
/// women's product can never land on the Men page or the other way round.
///
/// Brands are invented. Prices below are written in UAE dirhams, the
/// catalogue's first currency, and [_lira] turns them into Turkish lira
/// (SAMPLE prices: real ones must come from the stores). Offer links are affiliate searches
/// on each store until real product feeds (the Amazon, Trendyol and Shein
/// affiliate APIs) arrive. TEST DATA ONLY: the app
/// never shows these; its products come from Firestore.
abstract final class MockCatalog {
  static final List<Product> products = [
    ..._women,
    ..._men,
    ..._tech,
    ..._home,
  ];

  static const List<ProductCollection> collections = [
    ProductCollection(
      id: 'c1',
      title: 'Denim Edit',
      subtitle: 'Jeans and jackets that go with everything',
      productIds: ['p51', 'p140', 'p149', 'p70', 'p160', 'p144'],
    ),
    ProductCollection(
      id: 'c2',
      title: 'Gym Ready',
      subtitle: 'Training kit for her and for him',
      productIds: ['p52', 'p145', 'p147', 'p68', 'p171', 'p73', 'p184'],
    ),
    ProductCollection(
      id: 'c3',
      title: 'Home, Slowly',
      subtitle: 'Candles, linen and warm light',
      productIds: ['p25', 'p26', 'p209', 'p27', 'p29', 'p85'],
    ),
    ProductCollection(
      id: 'c4',
      title: 'Beach Days',
      subtitle: 'Swimwear, cover-ups and a speaker for the sand',
      productIds: ['p153', 'p154', 'p158', 'p155', 'p200', 'p202'],
    ),
    ProductCollection(
      id: 'c5',
      title: 'Desk Upgrade',
      subtitle: 'Sound, power and a stand for your phone',
      productIds: ['p18', 'p195', 'p194', 'p201', 'p196', 'p206'],
    ),
  ];

  /// The look shown in the home hero and login panel: blazer, straight
  /// jeans and white court sneakers.
  static const featuredLookIds = ['p120', 'p51', 'p09'];
}

const _apparelSizes = ['XS', 'S', 'M', 'L', 'XL'];
const _shoeSizes = ['38', '39', '40', '41', '42', '43', '44'];
const _womenShoeSizes = ['36', '37', '38', '39', '40', '41'];
const _womenJeanSizes = ['24', '25', '26', '27', '28', '29', '30', '31'];
const _menJeanSizes = ['28', '29', '30', '31', '32', '33', '34', '36', '38'];
const _oneSize = ['One size'];

/// Builds a product. Section comes from [sub], and so does gender unless
/// [gender] says otherwise: pass [Gender.unisex] for pieces anyone wears
/// (hoodies, plain T-shirts, everyday sneakers). The man on the 2D model
/// wears men's and unisex pieces; the woman wears everything.
Product _product({
  required String id,
  required String title,
  required String brand,
  required Subcategory sub,
  Gender? gender,
  required List<(Store, double, double?)> offers,
  required double rating,
  required int reviews,
  required ProductArtSpec art,
  required String description,
  GarmentSpec? garment,
  List<NamedColour> colours = const [],
  List<String> sizes = const [],
  List<String> highlights = const [],
  Map<String, String> specs = const {},
  bool trending = false,
  Duration? dealIn,
  double? previousPrice,
  GarmentSlot? layer,
  Map<ModelFigure, String> layerImage = const {},
}) {
  return Product(
    id: id,
    title: title,
    brand: brand,
    subcategory: sub,
    gender: gender ?? Gender.forSection(sub.section),
    offers: [
      for (final (store, price, original) in offers)
        StoreOffer(
          store: store,
          price: _lira(price),
          originalPrice: original == null ? null : _lira(original),
          url: store.affiliateSearch('$brand $title'),
        ),
    ],
    rating: rating,
    reviewCount: reviews,
    art: art,
    description: description,
    garment: garment,
    colours: colours,
    sizes: sizes,
    highlights: highlights,
    specs: specs,
    trending: trending,
    dealEndsAt: dealIn == null ? null : DateTime.now().add(dealIn),
    previousPrice: previousPrice == null ? null : _lira(previousPrice),
    layer: layer,
    layerImage: layerImage,
  );
}

/// UAE dirhams per US dollar (the dirham is pegged at this rate).
const double _aedPerUsd = 3.6725;

/// SAMPLE DATA ONLY: turns a sample price, written in dirhams, into Turkish
/// lira with [_liraPerUsd], ending in ,99 the way Turkish
/// shops price things. Real prices will come from the stores in lira.
/// Sample exchange rate: lira per US dollar.
const double _liraPerUsd = 43.0;

double _lira(double aed) {
  final lira = (aed / _aedPerUsd * _liraPerUsd).roundToDouble();
  return lira < 1 ? lira : lira - 0.01;
}
