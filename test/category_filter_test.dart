import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onepress/app/router.dart';
import 'package:onepress/app/theme.dart';
import 'package:onepress/l10n/app_localizations.dart';

import 'support/mock/mock_catalog.dart';

import 'package:onepress/data/models/product.dart';
import 'package:onepress/data/search.dart';
import 'package:onepress/services/product_service.dart';
import 'package:onepress/ui/components/components.dart';

void main() {
  OPTheme.useGoogleFonts = false;
  final all = MockCatalog.products;

  test('sections keep women and men apart; watches live in Men', () {
    List<String> titles(ProductCategory c) =>
        all.where((p) => p.category == c).map((p) => p.title).toList();
    expect(titles(ProductCategory.women), hasLength(48));
    expect(titles(ProductCategory.men), hasLength(48));
    expect(
      titles(ProductCategory.women),
      containsAll([
        "Unisex White Leather Court Sneakers",
        "Women's Camel Lace-Up Ankle Boots",
        "Women's Brown Structured Leather Tote Bag",
        "Women's Blush Floral Chiffon Midi Dress",
      ]),
    );
    expect(
      titles(ProductCategory.men),
      containsAll([
        "Men's Black Leather Chelsea Boots",
        "Men's Classic Leather Watch",
        "Men's Olive Cotton Twill Overshirt",
      ]),
    );
    expect(
      titles(ProductCategory.women).any((t) => t.startsWith("Men's")),
      isFalse,
    );
    expect(
      titles(ProductCategory.men).any((t) => t.startsWith("Women's")),
      isFalse,
    );
    expect(
      all.where((p) => p.subcategory == Subcategory.menWatches),
      everyElement(predicate<Product>((p) => p.art.kind == ArtKind.watch)),
    );
  });

  test('typing a type still finds it', () {
    expect(
      ProductSearch.match(all, 'shoes').map((p) => p.title),
      containsAll([
        "Men's Black Leather Chelsea Boots",
        "Unisex White Leather Court Sneakers",
      ]),
    );
    final bags = ProductSearch.match(all, 'bag');
    expect(
      bags,
      containsAll(all.where((p) => p.subcategory == Subcategory.womenHandbags)),
    );
    expect(
      ProductSearch.match(all, 'jeans').take(12),
      everyElement(
        predicate<Product>(
          (p) =>
              p.subcategory == Subcategory.womenJeans ||
              p.subcategory == Subcategory.menJeans,
        ),
      ),
    );
    expect(
      ProductSearch.match(all, 'swimwear').take(6),
      everyElement(
        predicate<Product>((p) => p.subcategory == Subcategory.womenSwimwear),
      ),
    );
    expect(ProductSearch.match(all, 'watch').length, greaterThanOrEqualTo(12));
  });

  test('best sellers are the most reviewed in the section', () {
    final women = all.where((p) => p.category == ProductCategory.women);
    final best = ProductSearch.bestSellers(women);
    expect(best, hasLength(10));
    expect(best.every((p) => p.category == ProductCategory.women), isTrue);
    for (var i = 1; i < best.length; i++) {
      expect(
        best[i - 1].reviewCount,
        greaterThanOrEqualTo(best[i].reviewCount),
      );
    }
  });

  test('men does not match women', () {
    final r = ProductSearch.match(all, 'men shirt');
    expect(
      r.every(
        (p) =>
            p.category != ProductCategory.women ||
            p.title.toLowerCase().contains('men'),
      ),
      isTrue,
      reason: r.map((p) => p.title).join(', '),
    );
  });

  for (final (size, label) in [
    (const Size(1440, 1800), 'desktop'),
    (const Size(390, 1800), 'mobile'),
  ]) {
    testWidgets('search category chips filter ($label)', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final c = ProviderContainer();
      addTearDown(c.dispose);
      final router = c.read(routerProvider);
      router.go(Routes.searchFor('Women'));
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
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(router.state.uri.toString(), '/search?category=women');
      List<Product> cards() => tester
          .widgetList<ProductCard>(
            find.byType(ProductCard, skipOffstage: false),
          )
          .map((w) => w.product)
          .toList();
      expect(cards(), isNotEmpty);
      expect(cards().every((p) => p.category == ProductCategory.women), isTrue);

      await tester.tap(find.widgetWithText(OPChip, 'Men').first);
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(router.state.uri.toString(), '/search?category=men');
      expect(cards(), isNotEmpty);
      expect(cards().every((p) => p.category == ProductCategory.men), isTrue);

      await tester.tap(find.widgetWithText(OPChip, 'All').first);
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      // Browsing shows a page of 20; scrolling down to "Show more" loads
      // the next 20 by itself.
      expect(cards().length, ProductService.pageSize);
      final more = find.widgetWithText(OPButton, 'Show more');
      await tester.ensureVisible(more);
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(cards().length, 2 * ProductService.pageSize);
      expect(find.text('Showing 40 of ${all.length}'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('home category filters every section', (tester) async {
    tester.view.physicalSize = const Size(1440, 6000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final c = ProviderContainer();
    addTearDown(c.dispose);
    final router = c.read(routerProvider);
    router.go(Routes.home);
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
    for (var i = 0; i < 25; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    for (final cat in [
      ProductCategory.men,
      ProductCategory.women,
      ProductCategory.tech,
    ]) {
      await tester.tap(find.widgetWithText(OPChip, cat.label).first);
      for (var i = 0; i < 15; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      final shown = tester
          .widgetList<ProductCard>(
            find.byType(ProductCard, skipOffstage: false),
          )
          .map((w) => w.product)
          .toList();
      expect(shown, isNotEmpty);
      expect(
        shown.where((p) => p.category != cat).map((p) => p.title).toList(),
        isEmpty,
        reason: cat.label,
      );
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('section page: subcategory chips, best sellers, then grid', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final c = ProviderContainer();
    addTearDown(c.dispose);
    final router = c.read(routerProvider);
    router.go(Routes.searchCategory(ProductCategory.women));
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
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Best sellers in Women'), findsOneWidget);
    for (final sub in ProductCategory.women.subcategories) {
      expect(find.widgetWithText(OPChip, sub.label), findsOneWidget);
    }
    // Men's subcategories are not offered on the Women page.
    expect(find.widgetWithText(OPChip, 'Overshirts'), findsNothing);

    await tester.tap(find.widgetWithText(OPChip, 'Dresses'));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(router.state.uri.toString(), '/search?category=women&sub=dresses');
    expect(find.text('Best sellers in Dresses'), findsOneWidget);
    final shown = tester
        .widgetList<ProductCard>(find.byType(ProductCard, skipOffstage: false))
        .map((w) => w.product)
        .toList();
    // 6 in the best-seller row and the same 6 in the grid.
    expect(shown, hasLength(12));
    expect(
      shown.every((p) => p.subcategory == Subcategory.womenDresses),
      isTrue,
    );
    expect(tester.takeException(), isNull);
  });
}
