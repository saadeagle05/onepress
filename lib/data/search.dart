import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'models/collection.dart';
import 'models/product.dart';
import 'models/store.dart';

/// How search results are ordered.
enum SearchSort {
  relevance('Best match'),
  priceLow('Price: low to high'),
  priceHigh('Price: high to low'),
  rating('Top rated');

  const SearchSort(this.label);
  final String label;
}

/// Filters the shopper can apply on top of a query.
class SearchFilters {
  const SearchFilters({
    this.category,
    this.subcategory,
    this.gender,
    this.stores = const {},
    this.onSaleOnly = false,
    this.sort = SearchSort.relevance,
  });

  /// Null means every category.
  final ProductCategory? category;

  /// Null means every subcategory of [category].
  final Subcategory? subcategory;

  /// Null means women's, men's and unisex products.
  final Gender? gender;

  /// Empty means every store.
  final Set<Store> stores;

  /// Only products on sale or with a recent price drop.
  final bool onSaleOnly;
  final SearchSort sort;

  /// True when anything narrows the results (sort doesn't count).
  bool get narrowing =>
      category != null ||
      subcategory != null ||
      gender != null ||
      stores.isNotEmpty ||
      onSaleOnly;

  /// How many filters are on, for the "Filters (2)" button.
  int get activeCount =>
      (category != null ? 1 : 0) +
      (subcategory != null ? 1 : 0) +
      (gender != null ? 1 : 0) +
      stores.length +
      (onSaleOnly ? 1 : 0);

  SearchFilters copyWith({
    ProductCategory? Function()? category,
    Subcategory? Function()? subcategory,
    Gender? Function()? gender,
    Set<Store>? stores,
    bool? onSaleOnly,
    SearchSort? sort,
  }) => SearchFilters(
    category: category != null ? category() : this.category,
    subcategory: subcategory != null ? subcategory() : this.subcategory,
    gender: gender != null ? gender() : this.gender,
    stores: stores ?? this.stores,
    onSaleOnly: onSaleOnly ?? this.onSaleOnly,
    sort: sort ?? this.sort,
  );

  @override
  bool operator ==(Object other) =>
      other is SearchFilters &&
      other.category == category &&
      other.subcategory == subcategory &&
      other.gender == gender &&
      other.stores.length == stores.length &&
      other.stores.containsAll(stores) &&
      other.onSaleOnly == onSaleOnly &&
      other.sort == sort;

  @override
  int get hashCode => Object.hash(
    category,
    subcategory,
    gender,
    Object.hashAllUnordered(stores),
    onSaleOnly,
    sort,
  );

  /// Clears the narrowing filters but keeps the sort order.
  SearchFilters cleared() => SearchFilters(sort: sort);
}

/// Searches the catalogue. Pure, so it is easy to test and to move behind an
/// API later.
abstract final class ProductSearch {
  /// Suggestions shown before the shopper types anything. Shown translated
  /// (popularSearchLabel in lib/l10n/labels.dart); add a translation there
  /// when adding one here.
  static const popular = [
    'Jeans',
    'Dresses',
    'Sneakers',
    'Overshirt',
    'Earbuds',
    'Air fryer',
  ];

  /// Products matching [query], best match first. An empty query returns
  /// everything, trending first. Category and store names ("Women",
  /// "Amazon.com.tr"), collection titles ("Linen Season") and "trending" act
  /// as shortcuts.
  static List<Product> match(
    List<Product> products,
    String query, {
    List<ProductCollection> collections = const [],
  }) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return _trendingFirst(products);
    if (q == 'trending') return products.where((p) => p.trending).toList();

    final collection = collections
        .where((c) => c.title.toLowerCase() == q)
        .firstOrNull;
    if (collection != null) {
      final byId = {for (final p in products) p.id: p};
      return [for (final id in collection.productIds) ?byId[id]];
    }

    final category = categoryFor(q);
    if (category != null) {
      return _trendingFirst(products.where((p) => p.category == category));
    }
    final store = storeFor(q);
    if (store != null) {
      return _trendingFirst(products.where((p) => p.offerFrom(store) != null));
    }

    final tokens = q
        .split(RegExp(r'[^a-z0-9.]+'))
        .where((t) => t.isNotEmpty)
        .map(_stem)
        .toList();
    if (tokens.isEmpty) return _trendingFirst(products);

    final scored = <(Product, int)>[];
    for (final p in products) {
      final score = _score(p, tokens);
      if (score > 0) scored.add((p, score));
    }
    // Stable: equal scores keep catalogue order.
    scored.sort((a, b) => b.$2.compareTo(a.$2));
    return [for (final (p, _) in scored) p];
  }

  /// Applies [filters] and the sort order to [results].
  static List<Product> apply(List<Product> results, SearchFilters filters) {
    final out = results.where((p) {
      if (filters.category != null && p.category != filters.category) {
        return false;
      }
      if (filters.subcategory != null && p.subcategory != filters.subcategory) {
        return false;
      }
      if (filters.gender != null && p.gender != filters.gender) return false;
      if (filters.stores.isNotEmpty &&
          !p.offers.any((o) => filters.stores.contains(o.store))) {
        return false;
      }
      if (filters.onSaleOnly && !p.onSale) {
        return false;
      }
      return true;
    }).toList();

    switch (filters.sort) {
      case SearchSort.relevance:
        break;
      case SearchSort.priceLow:
        out.sort((a, b) => a.price.compareTo(b.price));
      case SearchSort.priceHigh:
        out.sort((a, b) => b.price.compareTo(a.price));
      case SearchSort.rating:
        out.sort((a, b) {
          final byRating = b.rating.compareTo(a.rating);
          return byRating != 0
              ? byRating
              : b.reviewCount.compareTo(a.reviewCount);
        });
    }
    return out;
  }

  /// The best sellers in [products], most reviewed first: reviews are the
  /// closest thing the mock data has to sales. Ties go to the higher rating.
  static List<Product> bestSellers(
    Iterable<Product> products, {
    int limit = 10,
  }) {
    final ranked = [...products]
      ..sort((a, b) {
        final byReviews = b.reviewCount.compareTo(a.reviewCount);
        return byReviews != 0 ? byReviews : b.rating.compareTo(a.rating);
      });
    return ranked.take(limit).toList();
  }

  /// The category a query names exactly ("women", "Tech"), if any.
  static ProductCategory? categoryFor(String query) {
    final q = query.trim().toLowerCase();
    for (final c in ProductCategory.values) {
      if (c.label.toLowerCase() == q) return c;
    }
    return null;
  }

  /// The store a query names ("amazon.com.tr", "amazon", "Shein"), if any.
  static Store? storeFor(String query) {
    final q = query.trim().toLowerCase();
    for (final s in Store.values) {
      final label = s.label.toLowerCase();
      if (label == q || label.split('.').first == q) return s;
    }
    return null;
  }

  /// Everyday words for what a product is, so "shoes" finds boots too.
  static String _typeWords(ArtKind kind) => switch (kind) {
    ArtKind.sneakers || ArtKind.boots => 'shoes footwear',
    ArtKind.sandals => 'shoes footwear sandals slippers',
    ArtKind.dress => 'dress clothing',
    ArtKind.robe => 'clothing modest abaya kaftan kandura thobe robe',
    ArtKind.cap => 'hat cap accessories',
    ArtKind.heels => 'shoes footwear heels pumps',
    ArtKind.scarf => 'modest accessories hijab shayla scarf shawl',
    ArtKind.jewellery => 'accessories jewellery jewelry gold',
    ArtKind.headband => 'accessories hair headband hairband',
    ArtKind.makeup => 'beauty makeup cosmetics',
    ArtKind.handbag => 'bag handbag',
    ArtKind.watch => 'watch',
    ArtKind.speaker => 'speaker audio music bluetooth',
    ArtKind.pillow => 'bedding bed pillow',
    ArtKind.basket => 'storage organiser organizer basket',
    ArtKind.wallet => 'wallet accessories leather',
    ArtKind.sunglasses => 'sunglasses eyewear',
    ArtKind.shirt || ArtKind.tee || ArtKind.knit => 'top clothing',
    ArtKind.trousers || ArtKind.skirt || ArtKind.shorts => 'bottom clothing',
    _ => '',
  };

  static List<Product> _trendingFirst(Iterable<Product> products) => [
    ...products.where((p) => p.trending),
    ...products.where((p) => !p.trending),
  ];

  /// "shirts" → "shirt", "watches" → "watch", "shoes" → "shoe". Short words
  /// are left alone.
  static String _stem(String word) {
    if (word.length > 4 && RegExp(r'(ch|sh|x|ss)es$').hasMatch(word)) {
      return word.substring(0, word.length - 2);
    }
    if (word.length > 3 && word.endsWith('s') && !word.endsWith('ss')) {
      return word.substring(0, word.length - 1);
    }
    return word;
  }

  /// 0 unless every token appears somewhere. Title hits weigh most.
  static int _score(Product p, List<String> tokens) {
    final title = p.title.toLowerCase();
    final brand = p.brand.toLowerCase();
    final rest = [
      p.category.label,
      p.subcategory.label,
      _typeWords(p.art.kind),
      p.description,
      ...p.highlights,
      ...p.offers.map((o) => o.store.label),
      ...p.colours.map((c) => c.name),
    ].join(' ').toLowerCase();

    var score = 0;
    for (final t in tokens) {
      // Match from the start of a word, so "men" doesn't find "women".
      final word = RegExp(r'(^|[^a-z0-9])' + RegExp.escape(t));
      // A whole word ("sandals") beats the start of a longer one
      // ("sandalwood").
      final whole = RegExp(
        r'(^|[^a-z0-9])' + RegExp.escape(t) + r'(s|es)?([^a-z0-9]|$)',
      );
      final s =
          (whole.hasMatch(title) ? 3 : 0) +
          (word.hasMatch(title) ? 6 : 0) +
          (word.hasMatch(brand) ? 4 : 0) +
          (word.hasMatch(rest) ? 1 : 0);
      if (s == 0) return 0;
      score += s;
    }
    return score;
  }
}

/// Products ticked for comparison (at most [max]), in the order ticked.
/// Kept app-wide so the selection survives moving between pages.
class CompareSelectionController extends Notifier<List<String>> {
  static const max = 3;

  @override
  List<String> build() => const [];

  bool contains(String id) => state.contains(id);

  bool get isFull => state.length >= max;

  /// Ticks or unticks [id]. Returns false if it couldn't be added because
  /// the selection is full.
  bool toggle(String id) {
    if (state.contains(id)) {
      state = state.where((x) => x != id).toList();
      return true;
    }
    if (isFull) return false;
    state = [...state, id];
    return true;
  }

  void set(List<String> ids) => state = ids.take(max).toList();

  void clear() => state = const [];
}

final compareSelectionProvider =
    NotifierProvider<CompareSelectionController, List<String>>(
      CompareSelectionController.new,
    );
