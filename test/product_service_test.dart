import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onepress/app/router.dart';
import 'package:onepress/app/theme.dart';

import 'support/mock/mock_catalog.dart';

import 'package:onepress/data/models/product.dart';
import 'package:onepress/data/models/store.dart';
import 'package:onepress/features/compare/compare_tray.dart';

import 'support/sample_product_service.dart';

import 'package:onepress/data/search.dart';
import 'package:onepress/l10n/app_localizations.dart';
import 'package:onepress/services/product_document.dart';
import 'package:onepress/services/product_service.dart';
import 'package:onepress/ui/art/product_photo.dart';
import 'package:onepress/ui/art/product_art.dart';
import 'package:onepress/ui/components/components.dart';

/// A fake Firestore holding every sample product, as the seed script
/// writes them.
Future<FakeFirebaseFirestore> _seeded() async {
  final db = FakeFirebaseFirestore();
  final now = DateTime.utc(2026, 12, 3, 12);
  for (final p in MockCatalog.products) {
    await db
        .collection(ProductDocument.collection)
        .doc(p.id)
        .set(ProductDocument.encode(p, now: now));
  }
  return db;
}

/// Every page of [filters], following the cursors.
Future<List<Product>> _allPages(
  ProductService service,
  SearchFilters filters,
) async {
  final out = <Product>[];
  Object? after;
  for (var guard = 0; guard < 50; guard++) {
    final page = await service.fetchPage(filters, after: after);
    expect(page.items.length, lessThanOrEqualTo(ProductService.pageSize));
    out.addAll(page.items);
    if (!page.hasMore) return out;
    after = page.cursor;
  }
  fail('paging never ended');
}

void main() {
  OPTheme.useGoogleFonts = false;
  final all = MockCatalog.products;

  group('ProductDocument', () {
    test('every sample product survives the round trip', () {
      final now = DateTime.utc(2026, 12, 3);
      for (final p in all) {
        final doc = ProductDocument.encode(p, now: now);
        final back = ProductDocument.decode(p.id, doc)!;
        expect(back.title, p.title, reason: p.id);
        expect(back.brand, p.brand);
        expect(back.subcategory, p.subcategory);
        expect(back.gender, p.gender);
        expect(back.price, p.price);
        expect(back.store, p.store);
        expect(back.offers.length, p.offers.length);
        expect(back.colours, p.colours);
        expect(back.sizes, p.sizes);
        expect(back.highlights, p.highlights);
        expect(back.specs, p.specs);
        expect(back.rating, p.rating);
        expect(back.reviewCount, p.reviewCount);
        expect(back.trending, p.trending);
        expect(back.previousPrice, p.previousPrice);
        expect(back.art.kind, p.art.kind);
        expect(back.art.colour, p.art.colour);
        expect(back.garment?.type, p.garment?.type);
        expect(back.garment?.colour.color, p.garment?.colour.color);
        expect(back.garment?.colour.name, p.garment?.colour.name);
        expect(back.garment?.pattern, p.garment?.pattern);
        expect(back.modelSlot, p.modelSlot);
        expect(back.layerImage, p.layerImage);
        for (final o in back.offers) {
          expect(o.updatedAt, now);
          expect(o.inStock, isTrue);
        }
      }
    });

    test('matches the agreed schema', () {
      final p = all.firstWhere((p) => p.offers.length == 3);
      final doc = ProductDocument.encode(p, now: DateTime.utc(2026));
      for (final key in [
        'name',
        'brand',
        'category',
        'gender',
        'imageUrl',
        'colors',
        'sizes',
        'prices',
        'lowestPrice',
        'lowestStore',
        'createdAt',
        'updatedAt',
      ]) {
        expect(doc, contains(key));
      }
      final prices = doc['prices']! as Map;
      expect(prices.keys, unorderedEquals(['amazon', 'trendyol', 'shein']));
      for (final entry in prices.values) {
        expect(
          (entry as Map).keys,
          containsAll(['price', 'currency', 'url', 'inStock', 'updatedAt']),
        );
        expect(entry['currency'], 'TRY');
      }
      expect(doc['lowestPrice'], p.price);
      expect(doc['lowestStore'], p.store.key);
    });

    test('lowest price skips stores that are out of stock', () {
      final p = Product(
        id: 'x',
        title: 'Tee',
        brand: 'B',
        subcategory: Subcategory.menShirts,
        gender: Gender.men,
        rating: 4,
        reviewCount: 1,
        art: const ProductArtSpec(ArtKind.tee, Colors.white),
        description: '',
        offers: const [
          StoreOffer(store: Store.shein, price: 100, url: 'u', inStock: false),
          StoreOffer(store: Store.trendyol, price: 150, url: 'u'),
        ],
      );
      final doc = ProductDocument.encode(p, now: DateTime.utc(2026));
      expect(doc['lowestPrice'], 150);
      expect(doc['lowestStore'], 'trendyol');
    });

    test('documents missing a subcategory or a price are refused', () {
      expect(ProductDocument.decode('a', {'name': 'x'}), isNull);
      expect(
        ProductDocument.decode('b', {'subcategory': 'menJeans', 'prices': {}}),
        isNull,
      );
      expect(
        ProductDocument.decode('c', {
          'subcategory': 'menJeans',
          'prices': {
            'amazon': {'price': 10},
          },
        }),
        isNotNull,
      );
    });
  });

  group('FirestoreProductService', () {
    test('collections come from Firestore, in order; none is fine', () async {
      final db = FakeFirebaseFirestore();
      expect(await FirestoreProductService(db).fetchCollections(), isEmpty);
      await db.collection('collections').doc('b').set({
        'title': 'Second',
        'productIds': ['p02'],
        'order': 2,
      });
      await db.collection('collections').doc('a').set({
        'title': 'First',
        'subtitle': 'Hand-picked',
        'productIds': ['p01', 'p03'],
        'order': 1,
      });
      await db.collection('collections').doc('bad').set({'title': 'No ids'});
      final got = await FirestoreProductService(db).fetchCollections();
      expect([for (final c in got) c.title], ['First', 'Second']);
      expect(got.first.subtitle, 'Hand-picked');
      expect(got.first.productIds, ['p01', 'p03']);
    });

    late FirestoreProductService service;
    setUp(() async => service = FirestoreProductService(await _seeded()));

    test('pages of 20 cover every product exactly once', () async {
      final first = await service.fetchPage(const SearchFilters());
      expect(first.items, hasLength(20));
      expect(first.hasMore, isTrue);
      final everything = await _allPages(service, const SearchFilters());
      expect(everything.map((p) => p.id).toSet(), {for (final p in all) p.id});
      expect(everything, hasLength(all.length));
    });

    test('filters by category and gender, sorted by lowest price', () async {
      const filters = SearchFilters(
        category: ProductCategory.women,
        gender: Gender.unisex,
        sort: SearchSort.priceLow,
      );
      final got = await _allPages(service, filters);
      final want = all.where(
        (p) => p.category == ProductCategory.women && p.gender == Gender.unisex,
      );
      expect(got, isNotEmpty);
      expect(got.map((p) => p.id).toSet(), {for (final p in want) p.id});
      for (var i = 1; i < got.length; i++) {
        expect(got[i].price, greaterThanOrEqualTo(got[i - 1].price));
      }
      expect(await service.count(filters), want.length);
    });

    test('price high to low, across pages', () async {
      const filters = SearchFilters(
        category: ProductCategory.men,
        sort: SearchSort.priceHigh,
      );
      final got = await _allPages(service, filters);
      expect(
        got,
        hasLength(all.where((p) => p.category == filters.category).length),
      );
      for (var i = 1; i < got.length; i++) {
        expect(got[i].price, lessThanOrEqualTo(got[i - 1].price));
      }
    });

    test('store and on-sale filters', () async {
      final shein = await _allPages(
        service,
        const SearchFilters(stores: {Store.shein}),
      );
      expect(shein.map((p) => p.id).toSet(), {
        for (final p in all)
          if (p.offerFrom(Store.shein) != null) p.id,
      });
      final sale = await _allPages(
        service,
        const SearchFilters(onSaleOnly: true),
      );
      expect(sale.map((p) => p.id).toSet(), {
        for (final p in all)
          if (p.onSale) p.id,
      });
    });

    test('a subcategory page', () async {
      const filters = SearchFilters(
        category: ProductCategory.men,
        subcategory: Subcategory.menJeans,
      );
      final got = await _allPages(service, filters);
      expect(got, isNotEmpty);
      expect(got.every((p) => p.subcategory == Subcategory.menJeans), isTrue);
    });

    test('one product, a missing one, and similar ones', () async {
      final p = await service.fetchProduct('p51');
      expect(p?.id, 'p51');
      expect(await service.fetchProduct('nope'), isNull);
      expect(await service.fetchProduct('a/b'), isNull);
      final similar = await service.fetchSimilar(p!);
      expect(similar, isNotEmpty);
      expect(similar.any((s) => s.id == 'p51'), isFalse);
      expect(
        similar.every((s) => s.category == p.category && s.gender == p.gender),
        isTrue,
      );
    });

    test('whole catalogue', () async {
      expect(await service.fetchProducts(), hasLength(all.length));
    });
  });

  test('the sample service pages the same way as Firestore', () async {
    final firestore = FirestoreProductService(await _seeded());
    final sample = SampleProductService();
    for (final f in const [
      SearchFilters(sort: SearchSort.priceLow),
      SearchFilters(category: ProductCategory.tech, sort: SearchSort.priceHigh),
      SearchFilters(gender: Gender.men),
    ]) {
      final a = await _allPages(firestore, f);
      final b = await _allPages(sample, f);
      expect(a.map((p) => p.id).toSet(), b.map((p) => p.id).toSet());
      expect(a.map((p) => p.price).toList(), b.map((p) => p.price).toList());
    }
  });

  group('screens', () {
    Future<void> open(
      WidgetTester tester,
      String path,
      ProductService service,
    ) async {
      tester.view.physicalSize = const Size(1440, 4000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final c = ProviderContainer(
        overrides: [productServiceProvider.overrideWithValue(service)],
      );
      addTearDown(c.dispose);
      final router = c.read(routerProvider)..go(path);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: c,
          child: MaterialApp.router(
            theme: OPTheme.light,
            routerConfig: router,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
    }

    Future<void> settle(WidgetTester tester) async {
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    testWidgets('list: loading, then products', (tester) async {
      final service = SampleProductService(latency: const Duration(seconds: 1));
      await open(tester, Routes.searchCategory(ProductCategory.tech), service);
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.byType(ProductGridSkeleton), findsOneWidget);
      await settle(tester);
      expect(find.byType(ProductCard), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('list: error with Try again', (tester) async {
      final service = SampleProductService()..failWith = Exception('offline');
      await open(tester, Routes.searchCategory(ProductCategory.home), service);
      await settle(tester);
      expect(find.text('Couldn’t load products'), findsOneWidget);
      service.failWith = null;
      await tester.tap(find.widgetWithText(OPButton, 'Try again'));
      await settle(tester);
      expect(find.text('Couldn’t load products'), findsNothing);
      expect(find.byType(ProductCard), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('list: Firestore behind the page, not the sample', (
      tester,
    ) async {
      final service = FirestoreProductService(await _seeded());
      await open(tester, Routes.searchCategory(ProductCategory.tech), service);
      await settle(tester);
      expect(find.byType(ProductCard), findsWidgets);
      expect(find.byType(EmptyState), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('list: Firestore pages of 20, the next loads on scroll', (
      tester,
    ) async {
      final service = FirestoreProductService(await _seeded());
      await open(tester, Routes.searchCategory(ProductCategory.women), service);
      await settle(tester);
      final women = all.where((p) => p.category == ProductCategory.women);
      List<String> grid() => tester
          .widgetList<ComparableProductCard>(
            find.byType(ComparableProductCard, skipOffstage: false),
          )
          .map((w) => w.product.id)
          .toList();
      // Pages of 20: the first, and any more the window has room for.
      expect(grid().length % 20, 0);
      expect(grid().length, lessThan(women.length));
      expect(
        find.text('Showing ${grid().length} of ${women.length}'),
        findsOneWidget,
      );
      // Scrolling down to "Show more" loads the next page by itself, until
      // everything is shown.
      final more = find.widgetWithText(OPButton, 'Show more');
      for (var i = 0; i < 5 && more.evaluate().isNotEmpty; i++) {
        await tester.ensureVisible(more);
        await settle(tester);
      }
      expect(more, findsNothing);
      expect(grid(), hasLength(women.length));
      expect(grid().toSet(), hasLength(women.length), reason: 'none twice');
      expect(tester.takeException(), isNull);
    });

    testWidgets('home with an empty database: empty, no demo products', (
      tester,
    ) async {
      final service = FirestoreProductService(FakeFirebaseFirestore());
      await open(tester, Routes.home, service);
      await settle(tester);
      expect(find.byType(ProductCard), findsNothing);
      for (final p in all.take(20)) {
        expect(find.text(p.title), findsNothing);
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('home: error with Try again, then products', (tester) async {
      final service = SampleProductService()..failWith = Exception('offline');
      await open(tester, Routes.home, service);
      await settle(tester);
      expect(find.text('Couldn’t load products'), findsOneWidget);
      service.failWith = null;
      await tester.tap(find.widgetWithText(OPButton, 'Try again'));
      await settle(tester);
      expect(find.text('Couldn’t load products'), findsNothing);
      expect(find.byType(ProductCard), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a product without a photo link shows its drawn picture', (
      tester,
    ) async {
      final source = all.first;
      for (final url in [null, 'assets/images/products/${source.id}.webp']) {
        final p = ProductDocument.decode(source.id, {
          ...ProductDocument.encode(source, now: DateTime.utc(2026)),
          'imageUrl': url,
        })!;
        await tester.pumpWidget(
          MaterialApp(
            theme: OPTheme.light,
            home: SizedBox.square(
              dimension: 200,
              child: ProductPhoto(product: p),
            ),
          ),
        );
        expect(find.byType(Image), findsNothing);
        expect(find.byType(ProductArt), findsOneWidget);
      }
    });

    testWidgets('list: empty state', (tester) async {
      await open(
        tester,
        Routes.searchCategory(ProductCategory.home),
        SampleProductService(products: const []),
      );
      await settle(tester);
      expect(find.byType(EmptyState), findsOneWidget);
      expect(find.byType(ProductCard), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('product page: error with Try again, then the product', (
      tester,
    ) async {
      final service = SampleProductService()..failWith = Exception('offline');
      await open(tester, Routes.product('p51'), service);
      await settle(tester);
      expect(find.text('This product didn’t load'), findsOneWidget);
      service.failWith = null;
      await tester.tap(find.widgetWithText(OPButton, 'Try again'));
      await settle(tester);
      final p51 = all.firstWhere((p) => p.id == 'p51');
      expect(find.text(p51.title), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('product page shows when each price was checked', (
      tester,
    ) async {
      final service = FirestoreProductService(await _seeded());
      await open(tester, Routes.product('p51'), service);
      await settle(tester);
      // 2026-12-03 12:00 UTC, in the test machine's time zone.
      expect(find.textContaining('Updated Dec 3'), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  });
}
