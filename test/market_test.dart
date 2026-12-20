// The market decides the stores and the currency. Run both ways:
//   flutter test test/market_test.dart
//   flutter test test/market_test.dart --dart-define=MARKET=eastAfrica
import 'package:flutter_test/flutter_test.dart';
import 'package:onepress/app/currency.dart';
import 'package:onepress/app/market.dart';
import 'package:onepress/app/tokens.dart';
import 'package:onepress/data/models/store.dart';
import 'package:onepress/data/preferences.dart';
import 'package:onepress/services/product_document.dart';

/// A product as the AliExpress importer writes it
/// (functions/src/aliexpressImport.ts).
Map<String, Object?> aliexpressDoc() => {
  'name': 'Women Floral Maxi Dress',
  'brand': 'Bloom Store',
  'category': 'women',
  'subcategory': 'womenDresses',
  'gender': 'women',
  'imageUrl': 'https://ae-pic-a1.aliexpress-media.com/kf/Sabc.jpg',
  'colors': <Object>[],
  'sizes': <Object>[],
  'prices': {
    'aliexpress': {
      'price': 12.49,
      'originalPrice': 24.98,
      'currency': 'USD',
      'url': 'https://s.click.aliexpress.com/e/_abc',
      'inStock': true,
      'productId': '1005006123456789',
    },
  },
  'stores': ['aliexpress'],
  'lowestPrice': 12.49,
  'lowestStore': 'aliexpress',
  'onSale': true,
  'rating': 4.8,
};

/// An AliExpress product for the Türkiye shop, priced in lira, as
/// tool/admin/upload_aliexpress_products.mjs writes it.
Map<String, Object?> aliexpressLiraDoc() => {
  'name': 'Polarized Sunglasses',
  'brand': 'AliExpress',
  'category': 'men',
  'subcategory': 'menAccessories',
  'gender': 'unisex',
  'imageUrl': 'https://ae-pic-a1.aliexpress-media.com/kf/Sdef.jpg',
  'prices': {
    'aliexpress': {
      'price': 1639.79,
      'originalPrice': 3904.33,
      'currency': 'TRY',
      'url': 'https://s.click.aliexpress.com/e/_def',
      'inStock': true,
      'productId': '1005012179213055',
      'shipTo': 'TR',
    },
  },
  'stores': ['aliexpress'],
  'lowestPrice': 1639.79,
  'lowestStore': 'aliexpress',
  'onSale': true,
  'rating': 5.0,
  'reviewCount': 0,
  'shipsTo': ['TR'],
};

/// A Turkish-store product.
Map<String, Object?> turkishDoc() => {
  'name': 'Linen shirt',
  'brand': 'Mavi',
  'category': 'men',
  'subcategory': 'menShirts',
  'prices': {
    'trendyol': {'price': 499.0, 'currency': 'TRY', 'inStock': true},
  },
};

void main() {
  if (currentMarket == Market.eastAfrica) {
    group('East Africa build', () {
      test('shows only AliExpress, in US dollars', () {
        expect(Store.shown, [Store.aliexpress]);
        expect(AppCurrency.code, 'USD');
        expect(OPFormat.plainPrice(1234.5), r'$1,234.50');
        expect(OPFormat.plainPrice(12), r'$12');
      });

      test('reads imported AliExpress products with their affiliate link', () {
        final p = ProductDocument.decode('ae_1', aliexpressDoc())!;
        expect(p.bestOffer.store, Store.aliexpress);
        expect(p.bestOffer.price, 12.49);
        expect(p.bestOffer.originalPrice, 24.98);
        expect(p.bestOffer.url, 'https://s.click.aliexpress.com/e/_abc');
      });

      test('hides Turkish-store products', () {
        expect(ProductDocument.decode('p1', turkishDoc()), isNull);
      });

      test('hides AliExpress products priced in lira', () {
        expect(ProductDocument.decode('ae_2', aliexpressLiraDoc()), isNull);
      });
    });
  } else {
    group('Türkiye build', () {
      test('shows the Turkish stores, in lira', () {
        expect(Store.shown, [
          Store.amazonTr,
          Store.trendyol,
          Store.shein,
          Store.aliexpress,
        ]);
        expect(AppCurrency.code, 'TRY');
        expect(OPFormat.plainPrice(1234.5), '₺1.234,50');
      });

      test('hides AliExpress products priced in dollars', () {
        expect(ProductDocument.decode('ae_1', aliexpressDoc()), isNull);
        expect(ProductDocument.decode('p1', turkishDoc()), isNotNull);
      });

      test('reads AliExpress products priced in lira, with their link', () {
        final p = ProductDocument.decode('ae_2', aliexpressLiraDoc())!;
        expect(p.bestOffer.store, Store.aliexpress);
        expect(p.bestOffer.price, 1639.79);
        expect(p.bestOffer.originalPrice, 3904.33);
        expect(p.bestOffer.url, 'https://s.click.aliexpress.com/e/_def');
      });
    });
  }

  group('shop country', () {
    test('Somaliland uses the Somalia delivery code', () {
      expect(ShopCountry.somaliland.shipTo, 'SO');
      expect(ShopCountry.somalia.shipTo, 'SO');
      expect(
        {for (final c in ShopCountry.values) c.shipTo},
        {'KE', 'DJ', 'SO', 'ET'},
      );
    });

    test('is saved with the settings, and missing until picked', () {
      expect(const ShopperPreferences().country, isNull);
      final saved = const ShopperPreferences()
          .copyWith(country: ShopCountry.djibouti)
          .toJson();
      expect(ShopperPreferences.fromJson(saved).country, ShopCountry.djibouti);
      expect(
        ShopperPreferences.fromJson({'country': 'atlantis'}).country,
        isNull,
      );
    });
  });
}
