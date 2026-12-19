import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/market.dart';
import '../data/catalog_repository.dart';
import '../data/models/collection.dart';
import '../data/models/product.dart';
import '../data/models/store.dart';
import '../data/preferences.dart';
import '../data/search.dart';
import 'product_document.dart';

/// One page of a product list.
class ProductPage {
  const ProductPage({required this.items, required this.hasMore, this.cursor});

  static const empty = ProductPage(items: [], hasMore: false);

  final List<Product> items;

  /// Whether another page follows.
  final bool hasMore;

  /// Pass to [ProductService.fetchPage] as `after` for the next page.
  /// What it holds is up to the service.
  final Object? cursor;
}

/// Where the app gets products. Screens and providers only use this, never
/// Firestore itself. [FirestoreProductService] is the real one;
/// `SampleProductService` (lib/data/sample_product_service.dart) serves the
/// built-in sample catalogue to tests.
abstract interface class ProductService implements CatalogRepository {
  /// Products per page in lists.
  static const pageSize = 20;

  /// One page of products matching [filters] (category, subcategory,
  /// gender, stores, on sale), in [SearchFilters.sort] order:
  /// best match = most reviewed first, price = `lowestPrice`, top rated =
  /// `rating`. Pass the previous page's [ProductPage.cursor] as [after].
  Future<ProductPage> fetchPage(
    SearchFilters filters, {
    int pageSize = ProductService.pageSize,
    Object? after,
  });

  /// How many products match [filters] in all.
  Future<int> count(SearchFilters filters);

  /// The product with [id], or null if there is none.
  Future<Product?> fetchProduct(String id);

  /// Up to [limit] other products in [product]'s section for the same
  /// shopper (same category and gender), for "You may also like".
  Future<List<Product>> fetchSimilar(Product product, {int limit = 40});
}

/// Tests set this (test/flutter_test_config.dart) to run on sample data
/// without Firebase. Leave null in the app.
@visibleForTesting
ProductService? debugProductServiceOverride;

final productServiceProvider = Provider<ProductService>(
  (ref) =>
      debugProductServiceOverride ??
      FirestoreProductService(
        FirebaseFirestore.instance,
        // East Africa: only products that ship to the shopper's country.
        // Somalia and Somaliland share a code, so switching between them
        // doesn't download the catalogue again.
        shipTo: currentMarket == Market.eastAfrica
            ? ref.watch(preferencesProvider.select((p) => p.country?.shipTo))
            : null,
      ),
);

/// Reads products from the Firestore `products` collection. Documents are
/// described in [ProductDocument]; the queries need the indexes in
/// firestore.indexes.json.
class FirestoreProductService implements ProductService {
  FirestoreProductService(this._db, {this.shipTo});

  final FirebaseFirestore _db;

  /// A delivery country code ([ShopCountry.shipTo]): lists show only
  /// products whose `shipsTo` has it. Null shows every product. A product
  /// opened by its link is shown either way.
  final String? shipTo;

  CollectionReference<Map<String, dynamic>> get _products =>
      _db.collection(ProductDocument.collection);

  /// Every product, or only those that ship to [shipTo].
  Query<Map<String, dynamic>> get _shown => shipTo == null
      ? _products
      : _products.where('shipsTo', arrayContains: shipTo);

  @override
  Future<ProductPage> fetchPage(
    SearchFilters filters, {
    int pageSize = ProductService.pageSize,
    Object? after,
  }) => _guard('fetchPage', () async {
    var query = _query(filters);
    if (after is DocumentSnapshot) query = query.startAfterDocument(after);
    // One extra tells whether there is another page, without a second read.
    final snap = await query.limit(pageSize + 1).get();
    final docs = snap.docs.take(pageSize).toList();
    return ProductPage(
      items: _decodeAll(docs),
      hasMore: snap.docs.length > pageSize,
      cursor: docs.isEmpty ? null : docs.last,
    );
  });

  @override
  Future<int> count(SearchFilters filters) => _guard('count', () async {
    final snap = await _filtered(filters).count().get();
    return snap.count ?? 0;
  });

  @override
  Future<Product?> fetchProduct(String id) => _guard('fetchProduct', () async {
    // Ids come from links; a slash would point at another document.
    if (id.isEmpty || id.contains('/')) return null;
    final doc = await _products.doc(id).get();
    final data = doc.data();
    return data == null ? null : ProductDocument.decode(doc.id, data);
  });

  @override
  Future<List<Product>> fetchSimilar(Product product, {int limit = 40}) =>
      _guard('fetchSimilar', () async {
        final snap = await _shown
            .where('category', isEqualTo: product.category.name)
            .where('gender', isEqualTo: product.gender.name)
            .limit(limit + 1)
            .get();
        return _decodeAll(snap.docs.where((d) => d.id != product.id))
            .take(limit)
            .toList();
      });

  /// The whole catalogue, for the home page, text search and the Outfit
  /// Builder. Read once per visit (productsProvider keeps it).
  @override
  Future<List<Product>> fetchProducts() => _guard('fetchProducts', () async {
    final snap = await _shown.get();
    return _decodeAll(snap.docs);
  });

  /// Hand-picked sets for the home page, from the `collections` collection:
  /// `{title, subtitle, productIds: [...], order?}`, shown by `order`.
  /// Optional: none (or an error reading them) just hides the section.
  @override
  Future<List<ProductCollection>> fetchCollections() async {
    try {
      final snap = await _db.collection('collections').get();
      final docs = [...snap.docs]
        ..sort(
          (a, b) => ((a.data()['order'] as num?) ?? 0).compareTo(
            (b.data()['order'] as num?) ?? 0,
          ),
        );
      return [
        for (final d in docs)
          if (d.data() case {
            'title': final String title,
            'productIds': final List<dynamic> ids,
          })
            ProductCollection(
              id: d.id,
              title: title,
              subtitle: d.data()['subtitle'] as String? ?? '',
              productIds: ids.whereType<String>().toList(),
            ),
      ];
    } on FirebaseException catch (e) {
      if (kDebugMode) {
        debugPrint('ProductService.fetchCollections: ${e.code} ${e.message}');
      }
      return const [];
    }
  }

  /// [filters] as a Firestore query, without the order. A subcategory
  /// already names its section, so the category isn't repeated (fewer
  /// indexes needed).
  Query<Map<String, dynamic>> _filtered(SearchFilters f) {
    var q = _shown;
    if (f.subcategory != null) {
      q = q.where('subcategory', isEqualTo: f.subcategory!.name);
    } else if (f.category != null) {
      q = q.where('category', isEqualTo: f.category!.name);
    }
    if (f.gender != null) q = q.where('gender', isEqualTo: f.gender!.name);
    if (f.stores.isNotEmpty && f.stores.length < Store.shown.length) {
      q = q.where(
        'stores',
        arrayContainsAny: [for (final s in f.stores) s.key],
      );
    }
    if (f.onSaleOnly) q = q.where('onSale', isEqualTo: true);
    return q;
  }

  Query<Map<String, dynamic>> _query(SearchFilters f) {
    final q = _filtered(f);
    return switch (f.sort) {
      SearchSort.relevance => q.orderBy('reviewCount', descending: true),
      SearchSort.priceLow => q.orderBy('lowestPrice'),
      SearchSort.priceHigh => q.orderBy('lowestPrice', descending: true),
      SearchSort.rating => q.orderBy('rating', descending: true),
    };
  }

  /// Documents that don't make a valid product are skipped (and logged in
  /// debug builds) rather than breaking the whole list.
  List<Product> _decodeAll(
    Iterable<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    final out = <Product>[];
    for (final d in docs) {
      final p = ProductDocument.decode(d.id, d.data());
      if (p != null) {
        out.add(p);
      } else if (kDebugMode) {
        debugPrint('products/${d.id} skipped: no known subcategory or price');
      }
    }
    return out;
  }

  /// Logs Firestore errors in debug builds. A missing index error carries a
  /// link that creates the index.
  Future<T> _guard<T>(String what, Future<T> Function() run) async {
    try {
      return await run();
    } on FirebaseException catch (e) {
      if (kDebugMode) {
        debugPrint('ProductService.$what: ${e.code} ${e.message}');
      }
      rethrow;
    }
  }
}
