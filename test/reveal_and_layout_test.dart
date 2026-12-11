import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onepress/app/motion.dart';
import 'package:onepress/app/router.dart';
import 'package:onepress/app/theme.dart';
import 'package:onepress/features/home/home_sections.dart';
import 'package:onepress/main.dart';
import 'package:onepress/ui/components/components.dart';
import 'package:onepress/ui/model/fashion_model.dart';

/// Countdowns and animations never settle, so pump fixed frames.
Future<void> _frames(WidgetTester tester, [int count = 4]) async {
  for (var i = 0; i < count; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
}

Future<void> _open(
  WidgetTester tester,
  String route, {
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
  container.read(routerProvider).go(route);
  await _frames(tester, 7);
}

Future<void> _close(WidgetTester tester) =>
    tester.pumpWidget(const SizedBox.shrink());

/// Opacity of the reveal animation wrapping [reveal] (a FadeSlideIn or
/// RevealOnScroll), or 1 when it renders with no fade at all.
double _opacity(WidgetTester tester, Finder reveal) {
  final fade = find.descendant(
    of: reveal,
    matching: find.byType(FadeTransition, skipOffstage: false),
    skipOffstage: false,
  );
  if (fade.evaluate().isEmpty) return 1;
  return tester.widget<FadeTransition>(fade.first).opacity.value;
}

bool _onScreen(WidgetTester tester, Finder finder) {
  final rect = tester.getRect(finder);
  final screen = Offset.zero & tester.view.physicalSize;
  final overlap = rect.intersect(screen);
  return overlap.width > 0 && overlap.height > 0;
}

void main() {
  OPTheme.useGoogleFonts = false;

  group('reveal animations', () {
    testWidgets('product page content is visible without scrolling', (
      tester,
    ) async {
      await _open(tester, '/product/p120');
      final reveals = find.byType(FadeSlideIn);
      expect(reveals, findsWidgets);
      for (final element in reveals.evaluate()) {
        final reveal = find.byElementPredicate((e) => e == element);
        if (_onScreen(tester, reveal)) {
          expect(_opacity(tester, reveal), 1.0);
        }
      }
      await _close(tester);
    });

    testWidgets('home sections already on screen reveal without scrolling', (
      tester,
    ) async {
      // A tall window: "Trending now" and "For you" are both in view.
      await _open(tester, Routes.home, height: 2400);
      final headers = find.ancestor(
        of: find.text('Trending now'),
        matching: find.byType(RevealOnScroll),
      );
      expect(headers, findsOneWidget);
      expect(_opacity(tester, headers), 1.0);
      final forYou = find.ancestor(
        of: find.text('For you'),
        matching: find.byType(RevealOnScroll),
      );
      expect(_opacity(tester, forYou), 1.0);
      await _close(tester);
    });

    testWidgets('sections below the fold wait, then reveal on scroll', (
      tester,
    ) async {
      await _open(tester, Routes.home, width: 1440, height: 700);
      final forYou = find.ancestor(
        of: find.text('For you', skipOffstage: false),
        matching: find.byType(RevealOnScroll, skipOffstage: false),
      );
      expect(forYou, findsOneWidget);
      // Off screen: still hidden.
      expect(_opacity(tester, forYou), 0.0);

      await tester.scrollUntilVisible(
        find.text('For you'),
        300,
        scrollable: find
            .descendant(
              of: find.byType(CustomScrollView),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await _frames(tester, 3);
      expect(_opacity(tester, forYou), 1.0);
      await _close(tester);
    });

    testWidgets('growing the window reveals newly visible sections', (
      tester,
    ) async {
      await _open(tester, Routes.home, width: 1440, height: 700);
      final forYou = find.ancestor(
        of: find.text('For you', skipOffstage: false),
        matching: find.byType(RevealOnScroll, skipOffstage: false),
      );
      expect(_opacity(tester, forYou), 0.0);

      tester.view.physicalSize = const Size(1440, 2400);
      await _frames(tester, 4);
      expect(_opacity(tester, forYou), 1.0);
      await _close(tester);
    });

    testWidgets('reduced motion shows content with no animation', (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await _open(tester, '/product/p120');
      for (final element in find.byType(FadeSlideIn).evaluate()) {
        final reveal = find.byElementPredicate((e) => e == element);
        expect(_opacity(tester, reveal), 1.0);
      }
      await _close(tester);
    });
  });

  group('home hero', () {
    for (final width in [
      700.0,
      800.0,
      900.0,
      1000.0,
      1024.0,
      1100.0,
      1280.0,
      1440.0,
      1920.0,
    ]) {
      testWidgets('"On the model" card never covers the model at '
          '${width.toInt()}px', (tester) async {
        await _open(tester, Routes.home, width: width);
        final card = find.ancestor(
          of: find.text('ON THE MODEL'),
          matching: find.byType(FadeSlideIn),
        );
        if (width < 900) expect(card, findsNothing);
        if (card.evaluate().isNotEmpty) {
          final model = find.descendant(
            of: find.byType(HomeHero),
            matching: find.byType(FashionModel),
          );
          final overlap = tester
              .getRect(card.first)
              .intersect(tester.getRect(model));
          expect(
            overlap.width <= 0 || overlap.height <= 0,
            isTrue,
            reason:
                'card ${tester.getRect(card.first)} overlaps model '
                '${tester.getRect(model)}',
          );
        }
        await _close(tester);
      });
    }
  });

  testWidgets('Outfit Builder model panel stays visible while scrolling', (
    tester,
  ) async {
    await _open(tester, Routes.outfit, width: 1440, height: 900);
    final page = find
        .descendant(
          of: find.byType(SingleChildScrollView),
          matching: find.byType(Scrollable),
        )
        .first;
    final position = tester.state<ScrollableState>(page).position;
    final model = find.byType(FashionModel).first;

    final lastSection = find
        .byWidgetPredicate((w) => w.runtimeType.toString() == '_SlotSection')
        .last;
    // The sidebar is the nearest inner scroll view around the model.
    final panel = find
        .ancestor(of: model, matching: find.byType(SingleChildScrollView))
        .first;
    final panelHeight = tester.getRect(panel).height;
    // The panel pins 24px below the top of the page's scroll view.
    final viewportTop = tester.getRect(page).top;
    final pinnedPanelTop = viewportTop + 24;

    var pinnedChecks = 0;
    double? pinnedModelTop;
    for (var i = 0; i < 8; i++) {
      await tester.drag(page, const Offset(0, -100));
      await _frames(tester, 1);
      final modelRect = tester.getRect(model);
      final panelRect = tester.getRect(panel);
      final listBottom = tester.getRect(lastSection).bottom;

      // Never runs past the end of the item list.
      expect(panelRect.bottom, lessThanOrEqualTo(listBottom + 1));
      if (panelRect.top <= pinnedPanelTop + 1 &&
          listBottom >= pinnedPanelTop + panelHeight + 1) {
        // While the list still reaches below the pinned panel, the panel is
        // pinned and the model holds still on screen.
        expect(panelRect.top, closeTo(pinnedPanelTop, 1));
        expect(modelRect.top, greaterThanOrEqualTo(0));
        pinnedModelTop ??= modelRect.top;
        expect(modelRect.top, closeTo(pinnedModelTop, 1));
        pinnedChecks++;
      }
    }
    expect(pinnedChecks, greaterThanOrEqualTo(1), reason: 'panel pinned');
    expect(position.pixels, greaterThan(600), reason: 'the page scrolled');
    await _close(tester);
  });

  for (final width in [360.0, 390.0, 430.0]) {
    testWidgets('phone header bell lines up with the search bar at '
        '${width.toInt()}px', (tester) async {
      await _open(tester, Routes.home, width: width, height: 844);
      final bell = tester.getRect(find.byIcon(OPIcons.bell));
      final search = tester.getRect(find.byType(OPSearchField));
      expect((bell.right - search.right).abs(), lessThanOrEqualTo(1.0));
      await _close(tester);
    });
  }
}
