// Writes the TEST catalogue (test/support/mock), products and home-page
// collections, to tool/seed/mock-products.json in the format seed.mjs uploads
// (emulator only: npm run seed:emulator -- --file mock-products.json). Run from the project root:
//   flutter test tool/seed/export_mock_test.dart

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:onepress/services/product_document.dart';

import '../../test/support/mock/mock_catalog.dart';

Object? _jsonable(Object? v) => switch (v) {
  DateTime d => {'__timestamp': d.toUtc().toIso8601String()},
  Map m => {for (final e in m.entries) '${e.key}': _jsonable(e.value)},
  Iterable l => [for (final x in l) _jsonable(x)],
  _ => v,
};

void main() {
  test('export mock catalogue to products.json', () {
    final now = DateTime.now();
    final products = {
      for (final p in MockCatalog.products)
        p.id: _jsonable(ProductDocument.encode(p, now: now)),
    };
    final ids = products.keys.toSet();
    final collections = {
      for (final (i, c) in MockCatalog.collections.indexed)
        c.id: {
          'title': c.title,
          'subtitle': c.subtitle,
          'productIds': c.productIds,
          'order': i + 1,
        },
    };
    // Every product a collection names must be in the upload.
    for (final c in MockCatalog.collections) {
      expect(ids.containsAll(c.productIds), isTrue, reason: c.id);
    }
    File('tool/seed/mock-products.json').writeAsStringSync(
      const JsonEncoder.withIndent('  ').convert({
        'products': products,
        'collections': collections,
      }),
    );
    expect(products, isNotEmpty);
  });
}
