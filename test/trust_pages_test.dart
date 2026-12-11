import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onepress/app/router.dart';
import 'package:onepress/app/site.dart';
import 'package:onepress/app/theme.dart';
import 'package:onepress/app/tokens.dart';
import 'package:onepress/l10n/app_localizations.dart';
import 'package:onepress/main.dart';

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

Future<void> _close(WidgetTester tester) =>
    tester.pumpWidget(const SizedBox.shrink());

final _en = lookupAppLocalizations(const Locale('en'));

void main() {
  OPTheme.useGoogleFonts = false;

  group('page titles', () {
    test('home and named pages', () {
      expect(
        pageTitleFor(_en, Uri(path: '/')),
        'OnePress | Compare Amazon.com.tr, Trendyol and Shein',
      );
      expect(pageTitleFor(_en, Uri(path: Routes.saved)), 'Saved | OnePress');
      expect(
        pageTitleFor(_en, Uri(path: Routes.privacy)),
        'Privacy Policy | OnePress',
      );
      expect(
        pageTitleFor(_en, Uri(path: '/nope')),
        'Page not found | OnePress',
      );
    });

    test('search and products', () {
      expect(
        pageTitleFor(_en, Uri.parse('/search?q=linen%20shirt')),
        '“linen shirt” | OnePress',
      );
      expect(
        pageTitleFor(_en, Uri.parse('/search?category=women')),
        'Shop Women | OnePress',
      );
      expect(
        pageTitleFor(
          _en,
          Uri(path: '/product/p01'),
          productTitle: (id) => id == 'p01' ? 'Linen Shirt' : null,
        ),
        'Linen Shirt | OnePress',
      );
    });
  });

  test('grids never show more than four products per row', () {
    expect(OPGrid.columnsFor(1280), 4);
    expect(OPGrid.columnsFor(800), 3);
    expect(OPGrid.columnsFor(360, minTile: OPGrid.minTileWidthMobile), 2);
  });

  for (final (path, heading) in [
    (Routes.about, 'Shopping in one press'),
    (Routes.contact, 'Get in touch'),
    (Routes.privacy, 'Your privacy'),
    (Routes.terms, 'Terms of use'),
    (Routes.affiliateDisclosure, 'How OnePress is paid'),
  ]) {
    testWidgets('$path renders', (tester) async {
      await _open(tester, path);
      expect(find.text(heading), findsOneWidget);
      await _close(tester);
    });
  }

  testWidgets('disclosure page carries the Amazon Associates sentence', (
    tester,
  ) async {
    await _open(tester, Routes.affiliateDisclosure);
    expect(find.text(OPSite.amazonDisclosure), findsOneWidget);
    await _close(tester);
  });

  testWidgets('footer links to the trust pages', (tester) async {
    await _open(tester, Routes.about);
    await tester.scrollUntilVisible(
      find.text('Terms of Use'),
      400,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pump(const Duration(milliseconds: 300));
    for (final label in [
      'About',
      'Contact',
      'Affiliate disclosure',
      'Privacy Policy',
      'Terms of Use',
    ]) {
      expect(find.widgetWithText(TextButton, label), findsWidgets);
    }
    await tester.tap(find.widgetWithText(TextButton, 'Privacy Policy'));
    await _frames(tester);
    expect(find.text('Your privacy'), findsOneWidget);
    await _close(tester);
  });

  testWidgets('unknown addresses show a friendly 404', (tester) async {
    await _open(tester, '/no-such-page');
    expect(find.text('We couldn’t find that page'), findsOneWidget);
    expect(find.text('Go to home'), findsOneWidget);
    await _close(tester);
  });
}
