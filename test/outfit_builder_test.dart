import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onepress/app/router.dart';
import 'package:onepress/app/theme.dart';
import 'support/mock/mock_catalog.dart';
import 'package:onepress/data/models/garment.dart';
import 'package:onepress/data/outfit_state.dart';
import 'package:onepress/data/preferences.dart';
import 'package:onepress/data/saved.dart';
import 'package:onepress/features/outfit/outfit_builder_screen.dart';
import 'package:onepress/features/outfit/outfit_sections.dart';
import 'package:onepress/l10n/app_localizations.dart';
import 'package:onepress/main.dart';
import 'package:onepress/ui/components/components.dart';

final _byId = {for (final p in MockCatalog.products) p.id: p};

Future<void> _frames(WidgetTester tester, [int count = 4]) async {
  for (var i = 0; i < count; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
}

/// Opens the app straight at [location].
Future<ProviderContainer> _open(
  WidgetTester tester,
  double width,
  String location,
) async {
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final container = ProviderContainer();
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const OnePressApp()),
  );
  container.read(routerProvider).go(location);
  await _frames(tester);
  expect(find.byType(OutfitBuilderScreen), findsOneWidget);
  return container;
}

/// How see-through [element] is drawn: the product of every fade above it.
double _opacityOf(Element element) {
  var opacity = 1.0;
  element.visitAncestorElements((a) {
    final w = a.widget;
    if (w is FadeTransition) opacity *= w.opacity.value;
    if (w is Opacity) opacity *= w.opacity;
    return true;
  });
  return opacity;
}

void main() {
  OPTheme.useGoogleFonts = false;

  for (final language in [AppLanguage.english, AppLanguage.arabic]) {
    testWidgets('on a 375px phone every piece on screen ends up fully '
        'visible (${language.label})', (tester) async {
      final c = await _open(tester, 375, Routes.outfit);
      c.read(preferencesProvider.notifier).setLanguage(language);
      await _frames(tester, 6);
      final tiles = find.byType(PieceTile).evaluate().toList();
      expect(tiles, isNotEmpty);
      var onScreen = 0;
      for (final tile in tiles) {
        final box = tile.renderObject! as RenderBox;
        final rect = box.localToGlobal(Offset.zero) & box.size;
        if (rect.right <= 0 || rect.left >= 375 || rect.top >= 900) continue;
        onScreen++;
        expect(_opacityOf(tile), closeTo(1, 0.01), reason: '$rect');
      }
      expect(onScreen, greaterThan(1));
    });
  }

  group('OutfitBuilderController', () {
    test('toggles pieces on and off, one per slot', () {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      final builder = c.read(outfitBuilderProvider.notifier);

      builder.toggle(_byId['p120']!);
      builder.toggle(_byId['p51']!);
      expect(c.read(outfitBuilderProvider).outfit.pieces.length, 2);

      // A second top replaces the first.
      builder.toggle(_byId['p02']!);
      expect(c.read(outfitBuilderProvider).outfit.top?.id, 'p02');

      // Tapping it again takes it off.
      builder.toggle(_byId['p02']!);
      expect(c.read(outfitBuilderProvider).outfit.top, isNull);

      builder.setSkinTone(SkinTone.deep);
      builder.clear();
      expect(c.read(outfitBuilderProvider).outfit.isEmpty, isTrue);
      expect(c.read(outfitBuilderProvider).skinTone, SkinTone.deep);
    });

    test('dressIn skips anything the model cannot wear', () {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      final notGarment = MockCatalog.products.firstWhere((p) => !p.isGarment);
      c.read(outfitBuilderProvider.notifier).dressIn([
        _byId['p120']!,
        notGarment,
        _byId['p10']!,
      ]);
      final outfit = c.read(outfitBuilderProvider).outfit;
      expect(outfit.pieces.map((p) => p.id), ['p120', 'p10']);
    });
  });

  test('saving counts the gap to the dearest store', () {
    for (final p in MockCatalog.products.where((p) => p.isGarment)) {
      final highest = p.offers
          .map((o) => o.price)
          .reduce((a, b) => a > b ? a : b);
      expect(savingOn(p), highest - p.price);
      expect(savingOn(p), greaterThanOrEqualTo(0));
    }
  });

  for (final width in [360.0, 768.0, 1440.0]) {
    testWidgets('dresses the model and lays out at ${width.toInt()}px', (
      tester,
    ) async {
      final container = await _open(tester, width, Routes.outfit);
      final mobile = width < 600;

      expect(find.byType(OPBottomNav), mobile ? findsOneWidget : findsNothing);
      expect(container.read(outfitBuilderProvider).outfit.isEmpty, isTrue);

      // Phones show one slot in a lazy sideways rail; wider screens show all
      // twelve pieces.
      expect(
        find.byType(PieceTile),
        mobile
            ? findsWidgets
            : findsNWidgets(
                MockCatalog.products
                    .where((p) => p.wearableBy(ModelFigure.woman))
                    .length,
              ),
      );
      if (mobile) {
        // The rail is visible above the buy bar without scrolling.
        final tile = tester.getRect(find.byType(PieceTile).first);
        final buy = tester.getRect(
          find.widgetWithText(OPButton, 'Buy the look'),
        );
        expect(tile.bottom, lessThan(buy.top));
      }

      // Tap the first top.
      await tester.tap(find.byType(PieceTile).first);
      await _frames(tester, 2);
      final outfit = container.read(outfitBuilderProvider).outfit;
      expect(outfit.top, isNotNull);

      // On phones, switch to shoes and put a pair on.
      if (mobile) {
        // The slot tab, not the empty "Shoes" tile in the look strip.
        await tester.tap(
          find.descendant(
            of: find.byType(SlidingToggle),
            matching: find.text('Shoes'),
          ),
        );
        await _frames(tester, 2);
        await tester.tap(find.byType(PieceTile).first);
        await _frames(tester, 2);
        expect(container.read(outfitBuilderProvider).outfit.shoes, isNotNull);
      }

      // Scroll the whole page to catch layout errors further down.
      final scrollable = find.byType(SingleChildScrollView).first;
      for (var i = 0; i < 4; i++) {
        await tester.drag(scrollable, const Offset(0, -600));
        await tester.pump(const Duration(milliseconds: 400));
      }

      await tester.pumpWidget(const SizedBox.shrink());
    });
  }

  testWidgets('?look= opens with the whole look on', (tester) async {
    final container = await _open(
      tester,
      1440,
      Routes.outfitLook(MockCatalog.featuredLookIds),
    );
    await _frames(tester, 2);
    final outfit = container.read(outfitBuilderProvider).outfit;
    expect(
      outfit.pieces.map((p) => p.id),
      unorderedEquals(MockCatalog.featuredLookIds),
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('?add= puts one piece on and keeps the rest', (tester) async {
    final container = await _open(tester, 360, Routes.outfit);
    container.read(outfitBuilderProvider.notifier).wear(_byId['p51']!);
    container.read(routerProvider).go(Routes.outfitWith('p10'));
    await _frames(tester, 3);

    final outfit = container.read(outfitBuilderProvider).outfit;
    expect(outfit.bottom?.id, 'p51');
    expect(outfit.shoes?.id, 'p10');
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('?add= with an unknown piece says so', (tester) async {
    final container = await _open(tester, 1440, Routes.outfitWith('nope'));
    await _frames(tester, 2);
    expect(find.textContaining("isn't available"), findsOneWidget);
    expect(container.read(outfitBuilderProvider).outfit.isEmpty, isTrue);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('buy, save and clear with undo', (tester) async {
    final container = await _open(
      tester,
      1440,
      Routes.outfitLook(MockCatalog.featuredLookIds),
    );
    await _frames(tester, 2);

    // Buy the look opens the sheet with one store button per piece.
    final buy = find.widgetWithText(OPButton, 'Buy the look');
    await tester.ensureVisible(buy);
    await tester.tap(buy);
    await _frames(tester, 2);
    expect(
      find.textContaining('Each piece opens on the store'),
      findsOneWidget,
    );
    await tester.tapAt(const Offset(10, 10)); // Tap the barrier to close.
    await _frames(tester, 2);

    // Save the look.
    final save = find.widgetWithText(OPButton, 'Save look');
    await tester.ensureVisible(save);
    await tester.tap(save);
    await _frames(tester, 1);
    expect(container.read(savedLooksProvider), hasLength(1));
    expect(find.text('Look 1 saved'), findsOneWidget);
    expect(find.widgetWithText(OPButton, 'Saved'), findsOneWidget);

    // Saving the same look again doesn't make a copy.
    await tester.tap(find.widgetWithText(OPButton, 'Saved'));
    await _frames(tester, 3);
    expect(container.read(savedLooksProvider), hasLength(1));
    expect(find.text('Look 1 is already saved'), findsOneWidget);

    // Clear, then undo.
    await tester.ensureVisible(find.byTooltip('Clear the look'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byTooltip('Clear the look'));
    await _frames(tester, 3); // The save toast slides out first.
    expect(container.read(outfitBuilderProvider).outfit.isEmpty, isTrue);
    await tester.tap(find.text('Undo'));
    await _frames(tester, 1);
    expect(container.read(outfitBuilderProvider).outfit.pieces, hasLength(3));

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('the look survives leaving the tab', (tester) async {
    final container = await _open(tester, 360, Routes.outfit);
    await tester.tap(find.byType(PieceTile).first);
    await _frames(tester, 2);
    final top = container.read(outfitBuilderProvider).outfit.top;
    expect(top, isNotNull);

    container.read(routerProvider).go(Routes.home);
    await _frames(tester);
    container.read(routerProvider).go(Routes.outfit);
    await _frames(tester);
    expect(container.read(outfitBuilderProvider).outfit.top, top);
    expect(
      tester.widget<PieceTile>(find.byType(PieceTile).first).selected,
      isTrue,
    );
    expect(
      GarmentSlot.top.addLabel(lookupAppLocalizations(const Locale('en'))),
      'Add a top or dress',
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
