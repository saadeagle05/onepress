import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/product.dart';
import '../../../data/models/store.dart';
import '../../../services/product_document.dart';
import '../../core/admin_data.dart';

/// A product as the admin sees it: published (`products`) or a draft
/// (`productDrafts`).
class AdminProduct {
  const AdminProduct(this.doc, {required this.published});
  final AdminDoc doc;
  final bool published;

  String get id => doc.id;
  Map<String, dynamic> get data => doc.data;
  String get collection => published ? 'products' : 'productDrafts';

  Map<String, Map<String, dynamic>> get offers => offersOf(data);

  bool get inStock => offers.values.any((o) => o['inStock'] != false);
  bool get featured => doc.flag('featured');
  bool get demo => doc.flag('demo');
}

Map<String, Map<String, dynamic>> offersOf(Map<String, dynamic> data) {
  final prices = data['prices'];
  return {
    if (prices is Map)
      for (final s in Store.values)
        if (prices[s.key] is Map)
          s.key: Map<String, dynamic>.from(prices[s.key] as Map),
  };
}

/// Every product, published and drafts, newest changes first.
final adminProductsProvider =
    Provider.autoDispose<AsyncValue<List<AdminProduct>>>((ref) {
      final live = ref.watch(docsProvider(const DocsQuery('products')));
      final drafts = ref.watch(docsProvider(const DocsQuery('productDrafts')));
      if (live.hasError) return AsyncError(live.error!, live.stackTrace!);
      if (!live.hasValue || !drafts.hasValue && !drafts.hasError) {
        return const AsyncLoading();
      }
      final out = [
        for (final d in drafts.value ?? const <AdminDoc>[])
          AdminProduct(d, published: false),
        for (final d in live.value!) AdminProduct(d, published: true),
      ];
      out.sort((a, b) {
        final x = a.doc.date('updatedAt'), y = b.doc.date('updatedAt');
        if (x == null || y == null) return x == null ? 1 : -1;
        return y.compareTo(x);
      });
      return AsyncData(out);
    });

/// Works out the fields the shop filters and sorts on from `prices`, the
/// same way the seed script and the price sync do (ProductDocument.encode):
/// `stores`, `lowestPrice`, `lowestStore`, `onSale`, and keeps `imageUrl`
/// equal to the first picture.
Map<String, dynamic> withDerivedFields(Map<String, dynamic> data) {
  final out = Map<String, dynamic>.from(data);
  final offers = offersOf(out);
  out['stores'] = [
    for (final s in Store.values)
      if (offers.containsKey(s.key)) s.key,
  ];
  MapEntry<String, Map<String, dynamic>>? best;
  for (final inStockOnly in [true, false]) {
    for (final e in offers.entries) {
      if (inStockOnly && e.value['inStock'] == false) continue;
      final p = e.value['price'];
      if (p is! num) continue;
      if (best == null || p < (best.value['price'] as num)) best = e;
    }
    if (best != null) break;
  }
  if (best != null) {
    out['lowestPrice'] = best.value['price'];
    out['lowestStore'] = best.key;
    final original = best.value['originalPrice'];
    final previous = out['previousPrice'];
    out['onSale'] =
        (original is num && original > (best.value['price'] as num)) ||
        (previous is num && (best.value['price'] as num) < previous);
  }
  final images = out['images'];
  if (images is List && images.isNotEmpty) out['imageUrl'] = images.first;
  out['gender'] ??= Gender.forSection(
    Subcategory.values
            .where((s) => s.name == out['subcategory'])
            .firstOrNull
            ?.section ??
        ProductCategory.women,
  ).name;
  final sub = Subcategory.values
      .where((s) => s.name == out['subcategory'])
      .firstOrNull;
  if (sub != null) out['category'] = sub.section.name;
  return out;
}

/// The product as the shop would show it, for previews. Null while it's
/// missing a subcategory or a price.
Product? previewProduct(String id, Map<String, dynamic> data) =>
    ProductDocument.decode(id, withDerivedFields(data));

/// Lower-case words of a name, for finding the same product in two stores.
String matchKey(Map<String, dynamic> data) {
  final words =
      '${data['brand'] ?? ''} ${data['name'] ?? ''}'
          .toLowerCase()
          .replaceAll(RegExp(r"(women's|men's|unisex|kadın|erkek)"), ' ')
          .replaceAll(RegExp(r'[^a-z0-9çğıöşü]+'), ' ')
          .split(' ')
          .where((w) => w.length > 1)
          .toSet()
          .toList()
        ..sort();
  return words.join(' ');
}

/// How alike two names are (0–1): shared words over all words.
double similarity(String a, String b) {
  final x = a.split(' ').toSet(), y = b.split(' ').toSet();
  if (x.isEmpty || y.isEmpty) return 0;
  return x.intersection(y).length / x.union(y).length;
}
