import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onepress/app/router.dart';
import 'package:onepress/app/theme.dart';
import 'support/mock/mock_catalog.dart';
import 'package:onepress/data/models/product.dart';
import 'package:onepress/data/models/store.dart';
import 'package:onepress/data/search.dart';
import 'package:onepress/features/compare/compare_tray.dart';
import 'package:onepress/features/search/search_screen.dart';
import 'package:onepress/main.dart';

Future<void> _frames(WidgetTester tester, [int count = 4]) async {
  for (var i = 0; i < count; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
}

Future<ProviderContainer> _open(
  WidgetTester tester,
  String location,
  double width,
) async {
  tester.view.physicalSize = Size(width, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final container = ProviderContainer();
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const OnePressApp()),
  );
  container.read(routerProvider).go(location);
  await _frames(tester);
  return container;
}

void main() {
  OPTheme.useGoogleFonts = false;
  final products = MockCatalog.products;

  group('ProductSearch', () {
    test('empty query returns everything, trending first', () {
      final r = ProductSearch.match(products, '');
      expect(r.length, products.length);
      expect(r.first.trending, isTrue);
    });

    test('matches titles, plurals and brands', () {
      expect(ProductSearch.match(products, 'denim jacket').first.id, 'p149');
      expect(
        ProductSearch.match(products, 'linen shirt').take(3).map((p) => p.id),
        contains('p66'),
      );
      expect(
        ProductSearch.match(
          products,
          'sneakers',
        ).every((p) => p.title.toLowerCase().contains('sneaker')),
        isTrue,
      );
      expect(ProductSearch.match(products, 'watches'), isNotEmpty);
      expect(
        ProductSearch.match(products, 'atelier nord').first.brand,
        'Atelier Nord',
      );
      expect(ProductSearch.match(products, 'zzzz'), isEmpty);
    });

    test('category and store names are shortcuts', () {
      final women = ProductSearch.match(products, 'Women');
      expect(women, isNotEmpty);
      expect(women.every((p) => p.category == ProductCategory.women), isTrue);
      final shein = ProductSearch.match(products, 'amazon.com.tr');
      expect(shein.every((p) => p.offerFrom(Store.amazonTr) != null), isTrue);
      expect(
        ProductSearch.match(products, 'trending').every((p) => p.trending),
        isTrue,
      );
    });

    test('filters and sorting', () {
      final all = ProductSearch.match(products, '');
      final cheap = ProductSearch.apply(
        all,
        const SearchFilters(sort: SearchSort.priceLow),
      );
      for (var i = 1; i < cheap.length; i++) {
        expect(cheap[i].price >= cheap[i - 1].price, isTrue);
      }
      final sale = ProductSearch.apply(
        all,
        const SearchFilters(onSaleOnly: true),
      );
      expect(sale, isNotEmpty);
      expect(
        sale.every((p) => p.originalPrice != null || p.priceDropped),
        isTrue,
      );
      final tech = ProductSearch.apply(
        all,
        const SearchFilters(category: ProductCategory.tech),
      );
      expect(tech.every((p) => p.category == ProductCategory.tech), isTrue);
    });
  });

  group('CompareSelectionController', () {
    test('holds at most three, in order', () {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      final n = c.read(compareSelectionProvider.notifier);
      expect(n.toggle('p01'), isTrue);
      expect(n.toggle('p02'), isTrue);
      expect(n.toggle('p03'), isTrue);
      expect(n.toggle('p04'), isFalse);
      expect(c.read(compareSelectionProvider), ['p01', 'p02', 'p03']);
      n.toggle('p02');
      expect(c.read(compareSelectionProvider), ['p01', 'p03']);
    });
  });

  for (final width in [360.0, 768.0, 1440.0]) {
    testWidgets('search works at ${width.toInt()}px', (tester) async {
      final container = await _open(tester, Routes.searchFor('shirt'), width);
      expect(find.byType(SearchScreen), findsOneWidget);
      expect(find.text('“shirt”'), findsOneWidget);
      expect(find.byType(ComparableProductCard), findsWidgets);

      // Tick two products: the tray appears and Compare opens the page.
      final ticks = find.byType(CompareToggle);
      await tester.tap(ticks.at(0));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Pick 1 more to compare'), findsOneWidget);
      await tester.tap(ticks.at(1));
      await _frames(tester, 2);
      expect(container.read(compareSelectionProvider).length, 2);
      await tester.tap(find.widgetWithText(FilledButton, 'Compare'));
      await _frames(tester);
      expect(container.read(routerProvider).state.uri.path, Routes.compare);

      // A search with no matches shows the empty state.
      container.read(routerProvider).go(Routes.searchFor('qwertyuiop'));
      await _frames(tester);
      expect(find.textContaining('No results'), findsOneWidget);

      // Empty search shows suggestions.
      container.read(routerProvider).go(Routes.search);
      await _frames(tester);
      expect(find.text('POPULAR SEARCHES'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
