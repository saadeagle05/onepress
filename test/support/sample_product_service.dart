import 'package:onepress/services/product_service.dart';

import 'mock/mock_catalog.dart';

import 'package:onepress/data/models/collection.dart';
import 'package:onepress/data/models/product.dart';
import 'package:onepress/data/search.dart';

/// Serves the built-in sample catalogue ([MockCatalog]) with the same
/// filtering, ordering and paging rules as [FirestoreProductService], so
/// tests run without Firebase. Pass [latency] to see loading states.
class SampleProductService implements ProductService {
  SampleProductService({List<Product>? products, this.latency = Duration.zero})
    : _products = products ?? MockCatalog.products;

  final List<Product> _products;
  final Duration latency;

  /// Set to make every call fail, to test error states.
  Object? failWith;

  Future<void> _wait() async {
    await Future<void>.delayed(latency);
    if (failWith case final error?) throw error;
  }

  /// [filters] applied and sorted the way Firestore would: best match is
  /// most reviewed first. Equal values keep catalogue order.
  List<Product> _matching(SearchFilters filters) {
    final out = ProductSearch.apply(
      _products,
      filters.copyWith(sort: SearchSort.relevance),
    );
    int Function(Product, Product) by = switch (filters.sort) {
      SearchSort.relevance => (a, b) => b.reviewCount.compareTo(a.reviewCount),
      SearchSort.priceLow => (a, b) => a.price.compareTo(b.price),
      SearchSort.priceHigh => (a, b) => b.price.compareTo(a.price),
      SearchSort.rating => (a, b) => b.rating.compareTo(a.rating),
    };
    final indexed = out.indexed.toList()
      ..sort((a, b) {
        final c = by(a.$2, b.$2);
        return c != 0 ? c : a.$1.compareTo(b.$1);
      });
    return [for (final (_, p) in indexed) p];
  }

  @override
  Future<ProductPage> fetchPage(
    SearchFilters filters, {
    int pageSize = ProductService.pageSize,
    Object? after,
  }) async {
    await _wait();
    final all = _matching(filters);
    final start = after is int ? after : 0;
    final end = (start + pageSize).clamp(0, all.length);
    return ProductPage(
      items: all.sublist(start.clamp(0, all.length), end),
      hasMore: end < all.length,
      cursor: end,
    );
  }

  @override
  Future<int> count(SearchFilters filters) async {
    await _wait();
    return _matching(filters).length;
  }

  @override
  Future<Product?> fetchProduct(String id) async {
    await _wait();
    return _products.where((p) => p.id == id).firstOrNull;
  }

  @override
  Future<List<Product>> fetchSimilar(Product product, {int limit = 40}) async {
    await _wait();
    return _products
        .where(
          (p) =>
              p.id != product.id &&
              p.category == product.category &&
              p.gender == product.gender,
        )
        .take(limit)
        .toList();
  }

  @override
  Future<List<Product>> fetchProducts() async {
    await _wait();
    return _products;
  }

  @override
  Future<List<ProductCollection>> fetchCollections() async {
    await _wait();
    return MockCatalog.collections;
  }
}
