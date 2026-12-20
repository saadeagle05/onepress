// The product page's pictures: magnified under the mouse, small pictures to
// choose from when the product has several.
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onepress/app/currency.dart';
import 'package:onepress/app/theme.dart';
import 'package:onepress/features/product/product_sections.dart';
import 'package:onepress/l10n/app_localizations.dart';
import 'package:onepress/services/product_document.dart';
import 'package:onepress/ui/art/product_photo.dart';

void main() {
  final product = ProductDocument.decode('p1', {
    'name': 'Linen shirt',
    'brand': 'Mavi',
    'category': 'men',
    'subcategory': 'menShirts',
    'imageUrl': 'https://img.example/a.jpg',
    'images': [
      'https://img.example/a.jpg',
      'https://img.example/b.jpg',
      'https://img.example/c.jpg',
    ],
    'prices': {
      'aliexpress': {
        'price': 499.0,
        'currency': AppCurrency.code,
        'inStock': true,
      },
    },
  })!;

  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(600, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: OPTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: ProductGallery(product: product, art: product.art),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  String mainUrl(WidgetTester tester) => tester
      .widgetList<ProductPhoto>(find.byType(ProductPhoto))
      .firstWhere((w) => w.detail > 1)
      .url!;

  testWidgets('the picture is magnified under the mouse', (tester) async {
    await open(tester);
    double scale() =>
        tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale;
    expect(scale(), 1);

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(590, 1190));
    addTearDown(mouse.removePointer);
    await mouse.moveTo(const Offset(150, 150));
    await tester.pump();
    expect(scale(), greaterThan(2));
    // Around the pointer: here the picture's top-left quarter.
    final at = tester
        .widget<AnimatedScale>(find.byType(AnimatedScale))
        .alignment
        .resolve(TextDirection.ltr);
    expect(at.x, lessThan(0));
    expect(at.y, lessThan(0));

    await mouse.moveTo(const Offset(590, 1190));
    await tester.pump();
    expect(scale(), 1);
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
  });

  testWidgets('several pictures: pressing a small one shows it', (
    tester,
  ) async {
    await open(tester);
    // The main picture and one small picture each.
    expect(find.byType(ProductPhoto), findsNWidgets(4));
    expect(mainUrl(tester), 'https://img.example/a.jpg');

    final third = find.byWidgetPredicate(
      (w) =>
          w is ProductPhoto &&
          w.detail == 1 &&
          w.url == 'https://img.example/c.jpg',
    );
    await tester.tap(third);
    await tester.pump(const Duration(milliseconds: 300));
    expect(mainUrl(tester), 'https://img.example/c.jpg');
    expect(tester.takeException(), isNull);
  });

  testWidgets('pressing the picture opens it full screen, zoomable', (
    tester,
  ) async {
    await open(tester);
    await tester.tapAt(const Offset(300, 300));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(InteractiveViewer), findsWidgets);
    expect(find.text('1 / 3'), findsOneWidget);

    await tester.tap(find.byTooltip('Close'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(InteractiveViewer), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
