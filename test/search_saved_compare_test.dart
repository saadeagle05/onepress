import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onepress/app/router.dart';
import 'package:onepress/app/theme.dart';
import 'support/mock/mock_catalog.dart';
import 'package:onepress/data/saved.dart';
import 'package:onepress/data/search.dart';
import 'package:onepress/features/compare/compare_screen.dart';
import 'package:onepress/features/saved/saved_screen.dart';
import 'package:onepress/main.dart';

/// Countdowns never settle, so pump fixed frames instead.
Future<void> _frames(WidgetTester tester, [int count = 4]) async {
  for (var i = 0; i < count; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
}

Future<ProviderContainer> _open(
  WidgetTester tester,
  String location, {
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
  container.read(routerProvider).go(location);
  await _frames(tester);
  return container;
}

Future<void> _scrollAll(WidgetTester tester) async {
  final scrollable = find.byType(Scrollable).first;
  for (var i = 0; i < 8; i++) {
    await tester.drag(scrollable, const Offset(0, -700));
    await tester.pump(const Duration(milliseconds: 300));
  }
}

/// Unmount so timers (countdowns, toasts) are cancelled.
Future<void> _close(WidgetTester tester) =>
    tester.pumpWidget(const SizedBox.shrink());

void main() {
  OPTheme.useGoogleFonts = false;
  final products = MockCatalog.products;
  final collections = MockCatalog.collections;

  // The rest of search is covered by test/search_test.dart.
  test('collection titles linked from Home resolve to the collection', () {
    final denim = collections.firstWhere((c) => c.title == 'Denim Edit');
    final ids = ProductSearch.match(
      products,
      'Denim Edit',
      collections: collections,
    ).map((p) => p.id);
    expect(ids, denim.productIds);
  });

  for (final width in [360.0, 768.0, 1440.0]) {
    final w = width.toInt();

    testWidgets('saved items and looks lay out at ${w}px', (tester) async {
      await _open(tester, Routes.saved, width: width);
      expect(find.byType(SavedScreen), findsOneWidget);
      await _scrollAll(tester);

      // Back to the top, then switch to Looks.
      final looks = find.textContaining('Looks (');
      await tester.ensureVisible(looks);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(looks);
      await _frames(tester, 2);
      expect(find.text('No saved looks yet'), findsOneWidget);
      await _close(tester);
    });

    testWidgets('compare lays out at ${w}px', (tester) async {
      await _open(
        tester,
        Routes.compareIds(['p120', 'p09', 'p13']),
        width: width,
      );
      expect(find.byType(CompareTable), findsOneWidget);
      await _scrollAll(tester);
      await _close(tester);
    });
  }

  testWidgets('two ticked results open side by side in Compare', (
    tester,
  ) async {
    final container = await _open(tester, Routes.searchFor('jeans'));
    final picks = container.read(compareSelectionProvider.notifier);
    picks.toggle('p51');
    picks.toggle('p70');
    await _frames(tester, 2);

    await tester.tap(find.widgetWithText(FilledButton, 'Compare'));
    await _frames(tester);
    final uri = container.read(routerProvider).state.uri;
    expect(uri.path, Routes.compare);
    expect(uri.queryParameters['ids'], 'p51,p70');
    expect(find.byType(CompareTable), findsOneWidget);
    await _close(tester);
  });

  testWidgets('removing a saved item updates the list', (tester) async {
    final container = await _open(tester, Routes.saved);
    // The Saved tab starts empty: save two products first.
    container.read(savedItemsProvider.notifier)
      ..toggle('p49')
      ..toggle('p70');
    await tester.pumpAndSettle();
    final before = container.read(savedItemsProvider).length;
    expect(before, 2);
    await tester.tap(find.byTooltip(RegExp('^Remove .* from Saved\$')).first);
    await tester.pump();
    expect(container.read(savedItemsProvider).length, before - 1);
    await _close(tester);
  });

  testWidgets('compare with one product asks for more', (tester) async {
    await _open(tester, Routes.compareIds(['p120']));
    expect(find.text('Pick 2 or 3 products to compare'), findsOneWidget);
    await _close(tester);
  });
}
