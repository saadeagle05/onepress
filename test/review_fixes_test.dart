// Regression tests for the December 2026 front-end review: links for
// product and Compare pages, search opening product pages, Compare only
// crowning a winner within one kind of product, guest price alerts, short
// names, unisex clothing and reveals that survive fast scrolling.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onepress/app/motion.dart';
import 'package:onepress/app/router.dart';
import 'package:onepress/app/theme.dart';
import 'support/mock/mock_catalog.dart';
import 'package:onepress/data/models/garment.dart';
import 'package:onepress/data/models/product.dart';
import 'package:onepress/data/models/product_title.dart';
import 'package:onepress/data/preferences.dart';
import 'package:onepress/features/product/product_screen.dart';
import 'package:onepress/l10n/app_localizations_en.dart';
import 'package:onepress/main.dart';
import 'package:onepress/ui/components/components.dart';

Future<void> _frames(WidgetTester tester, [int count = 4]) async {
  for (var i = 0; i < count; i++) {
    await tester.pump(const Duration(milliseconds: 300));
  }
}

Future<ProviderContainer> _open(
  WidgetTester tester,
  String location, {
  double width = 1440,
  double height = 900,
}) async {
  tester.view.physicalSize = Size(width, height);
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

Future<void> _close(WidgetTester tester) =>
    tester.pumpWidget(const SizedBox.shrink());

/// The address the browser shows.
String _path(ProviderContainer c) =>
    c.read(routerProvider).routeInformationProvider.value.uri.toString();

Product _byId(String id) => MockCatalog.products.firstWhere((p) => p.id == id);

void main() {
  OPTheme.useGoogleFonts = false;

  testWidgets('a search result opens its product page, not the Outfit '
      'Builder', (tester) async {
    final c = await _open(tester, '/search?q=blazer');
    final card = find.byType(ProductCard).first;
    await tester.ensureVisible(card);
    await tester.pump();
    await tester.tap(card);
    await _frames(tester);
    expect(_path(c), startsWith('/product/'));
    expect(find.byType(ProductScreen), findsOneWidget);
    await _close(tester);
  });

  testWidgets('/product/<id> opens directly and has its own title', (
    tester,
  ) async {
    final c = await _open(tester, Routes.product('p120'));
    expect(find.byType(ProductScreen), findsOneWidget);
    expect(_path(c), '/product/p120');
    final title = pageTitleFor(
      AppLocalizationsEn(),
      Uri.parse('/product/p120'),
      productTitle: (id) => _byId(id).title,
    );
    expect(title, '${_byId('p120').title} | OnePress');
    expect(
      pageTitleFor(AppLocalizationsEn(), Uri.parse('/compare?ids=p51,p70')),
      'Compare prices | OnePress',
    );
    await _close(tester);
  });

  testWidgets('Compare crowns no winner across different kinds', (
    tester,
  ) async {
    // A dress, jeans and a watch.
    await _open(tester, Routes.compareIds(['p49', 'p51', 'p31']));
    expect(
      find.textContaining('different types, so prices aren’t directly'),
      findsOneWidget,
    );
    expect(find.text('Lowest price'), findsNothing);
    await _close(tester);
  });

  testWidgets('Compare still crowns the lowest price for one kind', (
    tester,
  ) async {
    // Women's and men's jeans are the same kind of thing.
    await _open(tester, Routes.compareIds(['p51', 'p70']));
    expect(find.textContaining('different types'), findsNothing);
    expect(find.text('Lowest price'), findsOneWidget);
    await _close(tester);
  });

  testWidgets('price-drop alerts are off for guests and ask for an email', (
    tester,
  ) async {
    final c = await _open(tester, Routes.account);
    expect(c.read(preferencesProvider).priceAlerts, isFalse);
    final row = find.text('Price-drop alerts');
    await tester.scrollUntilVisible(
      row,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump(const Duration(milliseconds: 300));
    final toggle = find.descendant(
      of: find.ancestor(of: row, matching: find.byType(SwitchRow)),
      matching: find.byType(Switch),
    );
    expect(tester.widget<Switch>(toggle).value, isFalse);
    await tester.tap(toggle);
    await _frames(tester, 2);
    // Not switched on yet: the shopper is asked where to send alerts.
    expect(find.text('Turn on alerts'), findsOneWidget);
    expect(find.text('Log in instead'), findsOneWidget);
    expect(c.read(preferencesProvider).priceAlerts, isFalse);

    await tester.enterText(find.byType(TextField).last, 'shopper@example.com');
    await tester.tap(find.text('Turn on alerts'));
    await _frames(tester, 2);
    expect(c.read(preferencesProvider).priceAlerts, isTrue);
    expect(c.read(preferencesProvider).email, 'shopper@example.com');
    await tester.pump(const Duration(seconds: 3)); // let the toast go
    await _close(tester);
  });

  test('short names drop the Women\'s / Men\'s prefix', () {
    expect(_byId('p120').shortTitle, 'Black Tailored Single-Breasted Blazer');
    expect(_byId('p70').shortTitle, 'Slim-Fit Dark Blue Stretch Jeans');
    expect(_byId('p93').shortTitle, 'Charcoal Oversized Fleece Hoodie');
  });

  test('the man wears men\'s and unisex pieces; the woman wears all', () {
    final unisexHoodie = _byId('p93'); // in the Women section
    final dress = _byId('p49');
    final mensJeans = _byId('p70');
    expect(unisexHoodie.wearableBy(ModelFigure.man), isTrue);
    expect(dress.wearableBy(ModelFigure.man), isFalse);
    expect(mensJeans.wearableBy(ModelFigure.man), isTrue);
    for (final p in [unisexHoodie, dress, mensJeans]) {
      expect(p.wearableBy(ModelFigure.woman), isTrue);
    }
  });

  testWidgets('jumping straight to the bottom of Home leaves nothing hidden', (
    tester,
  ) async {
    await _open(tester, Routes.home, height: 700);
    final scrollable = tester.state<ScrollableState>(
      find
          .descendant(
            of: find.byType(CustomScrollView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    // Like dragging the scrollbar to the end in one go.
    scrollable.position.jumpTo(scrollable.position.maxScrollExtent);
    await _frames(tester, 3);

    final screen = tester.view.physicalSize.height;
    for (final element
        in find.byType(RevealOnScroll, skipOffstage: false).evaluate()) {
      final box = element.renderObject! as RenderBox;
      if (!box.attached) continue;
      final top = box.localToGlobal(Offset.zero).dy;
      if (top >= screen) continue; // still below the window
      final fade = tester.widget<FadeTransition>(
        find
            .descendant(
              of: find.byElementPredicate(
                (e) => e == element,
                skipOffstage: false,
              ),
              matching: find.byType(FadeTransition, skipOffstage: false),
              skipOffstage: false,
            )
            .first,
      );
      expect(fade.opacity.value, 1.0, reason: 'section at y=$top is hidden');
    }
    await _close(tester);
  });
}
