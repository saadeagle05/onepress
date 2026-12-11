import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onepress/app/router.dart';
import 'package:onepress/app/theme.dart';
import 'package:onepress/data/saved.dart';
import 'package:onepress/features/product/product_screen.dart';
import 'package:onepress/features/product/product_sections.dart';
import 'package:onepress/main.dart';

/// Countdowns and animations never settle, so pump fixed frames.
Future<void> _frames(WidgetTester tester, [int count = 4]) async {
  for (var i = 0; i < count; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
}

Future<ProviderContainer> _open(
  WidgetTester tester,
  String id, {
  double width = 1440,
}) async {
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final container = ProviderContainer();
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const OnePressApp()),
  );
  container.read(routerProvider).go(Routes.product(id));
  await _frames(tester);
  return container;
}

/// Unmount so timers (countdowns, toasts) are cancelled.
Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
}

void main() {
  OPTheme.useGoogleFonts = false;

  // p120 is a wearable blazer; p18 is headphones (not wearable).
  for (final id in ['p120', 'p18']) {
    for (final width in [360.0, 768.0, 1440.0]) {
      testWidgets('$id lays out and scrolls at ${width.toInt()}px', (
        tester,
      ) async {
        await _open(tester, id, width: width);
        expect(find.byType(ProductScreen), findsOneWidget);
        expect(find.byType(ProductGallery), findsOneWidget);
        expect(find.byType(StoreComparison), findsOneWidget);

        // Phones get the sticky buy bar; wider screens the buy box actions.
        expect(
          find.byType(StickyBuyBar),
          width < 600 ? findsOneWidget : findsNothing,
        );
        expect(
          find.text('Try it on the model'),
          id == 'p120' && width >= 600 ? findsOneWidget : findsNothing,
        );

        final scrollable = find.byType(CustomScrollView);
        for (var i = 0; i < 10; i++) {
          await tester.drag(scrollable, const Offset(0, -700));
          await tester.pump(const Duration(milliseconds: 300));
        }
        await _close(tester);
      });
    }
  }

  testWidgets('unknown product shows a friendly not-found state', (
    tester,
  ) async {
    await _open(tester, 'nope');
    expect(find.text('We couldn’t find that product'), findsOneWidget);
    await _close(tester);
  });

  testWidgets('heart toggles the product in Saved', (tester) async {
    final container = await _open(tester, 'p120');
    expect(container.read(savedItemsProvider).contains('p120'), isFalse);

    await tester.tap(find.byTooltip('Save').first);
    await tester.pump();
    expect(container.read(savedItemsProvider).contains('p120'), isTrue);

    await tester.tap(find.byTooltip('Remove from Saved').first);
    await tester.pump();
    expect(container.read(savedItemsProvider).contains('p120'), isFalse);
    await _close(tester);
  });

  testWidgets('tabs switch between details, reviews and specs', (tester) async {
    await _open(tester, 'p120');
    final reviews = find.text('Reviews');
    await tester.ensureVisible(reviews);
    await tester.pump();
    await tester.tap(reviews);
    await _frames(tester, 2);
    expect(find.textContaining('reviews across all stores'), findsOneWidget);

    await tester.tap(find.text('Specs'));
    await _frames(tester, 2);
    expect(find.text('Material'), findsOneWidget);
    await _close(tester);
  });

  testWidgets('Try it on the model opens the Outfit Builder with the piece', (
    tester,
  ) async {
    final container = await _open(tester, 'p120');
    await tester.tap(find.text('Try it on the model'));
    await _frames(tester);
    final uri = container.read(routerProvider).state.uri;
    expect(uri.path, Routes.outfit);
    expect(uri.queryParameters['add'], 'p120');
    await _close(tester);
  });
}
