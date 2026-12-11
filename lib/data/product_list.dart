import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/product_service.dart';
import 'models/product.dart';
import 'search.dart';

/// A product list loaded a page at a time.
class ProductListState {
  const ProductListState({
    this.items = const [],
    this.hasMore = false,
    this.cursor,
    this.loadingMore = false,
    this.moreError,
  });

  final List<Product> items;

  /// Whether another page can be loaded.
  final bool hasMore;
  final Object? cursor;

  /// True while the next page loads.
  final bool loadingMore;

  /// Why the last "Show more" failed, if it did. The items so far stay.
  final Object? moreError;
}

/// The products matching [filters], [ProductService.pageSize] at a time.
/// The first page loads as soon as it is watched; [loadMore] adds the next.
class ProductListController extends AsyncNotifier<ProductListState> {
  ProductListController(this.filters);

  final SearchFilters filters;

  @override
  Future<ProductListState> build() async {
    final page = await ref.watch(productServiceProvider).fetchPage(filters);
    return ProductListState(
      items: page.items,
      hasMore: page.hasMore,
      cursor: page.cursor,
    );
  }

  /// Adds the next page. Does nothing while a page is loading or when there
  /// is no next page.
  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || current.loadingMore) return;
    state = AsyncData(
      ProductListState(
        items: current.items,
        hasMore: current.hasMore,
        cursor: current.cursor,
        loadingMore: true,
      ),
    );
    try {
      final page = await ref
          .read(productServiceProvider)
          .fetchPage(filters, after: current.cursor);
      if (!ref.mounted) return;
      state = AsyncData(
        ProductListState(
          items: [...current.items, ...page.items],
          hasMore: page.hasMore,
          cursor: page.cursor,
        ),
      );
    } catch (e) {
      if (!ref.mounted) return;
      state = AsyncData(
        ProductListState(
          items: current.items,
          hasMore: current.hasMore,
          cursor: current.cursor,
          moreError: e,
        ),
      );
    }
  }
}

/// Browsing a section or the whole store, paged (search screen).
final productListProvider = AsyncNotifierProvider.autoDispose
    .family<ProductListController, ProductListState, SearchFilters>(
      ProductListController.new,
    );

/// How many products match the filters in all.
final productCountProvider = FutureProvider.autoDispose
    .family<int, SearchFilters>(
      (ref, filters) => ref.watch(productServiceProvider).count(filters),
    );

/// The ten most-bought products for a section or subcategory.
final bestSellersProvider = FutureProvider.autoDispose
    .family<List<Product>, SearchFilters>((ref, filters) async {
      final page = await ref
          .watch(productServiceProvider)
          .fetchPage(
            SearchFilters(
              category: filters.category,
              subcategory: filters.subcategory,
            ),
            pageSize: 10,
          );
      return page.items;
    });
