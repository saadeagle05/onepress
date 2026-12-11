import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/product_service.dart';
import 'catalog_repository.dart';
import 'models/collection.dart';
import 'models/garment.dart';
import 'models/outfit.dart';
import 'models/product.dart';
import 'preferences.dart';
import 'site_content.dart';

/// The whole catalogue, from Firestore (see [productServiceProvider]).
final catalogRepositoryProvider = Provider<CatalogRepository>(
  (ref) => ref.watch(productServiceProvider),
);

/// Whether the catalogue has arrived from the backend. Saved looks and the
/// Outfit Builder's look wait for it: rebuilt from an empty catalogue, they
/// would lose every piece and save that loss over the shopper's data.
final productsReadyProvider = Provider<bool>(
  (ref) => ref.watch(productsProvider).hasValue,
);

/// Finds a loaded product by id, for rebuilding the saved looks and the
/// Outfit Builder's look and for page titles. Finds nothing until the
/// catalogue has arrived (see [productsReadyProvider]).
final productLookupProvider = Provider<Product? Function(String id)>((ref) {
  final products = ref.watch(productsProvider).value ?? const <Product>[];
  final byId = {for (final p in products) p.id: p};
  return (id) => byId[id];
});

/// Every product in the catalogue. Not retried behind the scenes: while
/// Riverpod retries, a failure looks like endless loading. The pages show
/// the error with a "Try again" button instead.
final productsProvider = FutureProvider<List<Product>>((ref) async {
  final products = await ref.watch(fetchedProductsProvider.future);
  final lang = ref.watch(preferencesProvider.select((p) => p.language.code));
  return [for (final p in products) p.localized(lang)];
}, retry: (retryCount, error) => null);

/// The catalogue as downloaded; [productsProvider] adds the shopper's
/// language without downloading again.
final fetchedProductsProvider = FutureProvider<List<Product>>(
  (ref) => ref.watch(catalogRepositoryProvider).fetchProducts(),
  retry: (retryCount, error) => null,
);

/// One product by id, or null if it doesn't exist. Read on its own, so a
/// product page opened from a link doesn't load the whole catalogue.
final productProvider = FutureProvider.family<Product?, String>((
  ref,
  id,
) async {
  final product = await ref.watch(productServiceProvider).fetchProduct(id);
  final lang = ref.watch(preferencesProvider.select((p) => p.language.code));
  return product?.localized(lang);
});

/// Products with the given ids, in the same order. Unknown ids are skipped.
final productsByIdsProvider =
    FutureProvider.family<List<Product>, List<String>>((ref, ids) async {
      final products = await ref.watch(productsProvider.future);
      final byId = {for (final p in products) p.id: p};
      return [for (final id in ids) ?byId[id]];
    });

/// Everything that can go on the model: drawn clothes, plus coats, bags
/// and watches (which may only have pictures). Which of these a figure is
/// offered depends on the pictures (see `ModelArt.offers`).
final outfitPiecesProvider = FutureProvider<List<Product>>((ref) async {
  final products = await ref.watch(productsProvider.future);
  return products.where((p) => p.modelSlot != null).toList();
});

/// Pieces for one model slot.
final piecesForSlotProvider = FutureProvider.family<List<Product>, GarmentSlot>(
  (ref, slot) async {
    final pieces = await ref.watch(outfitPiecesProvider.future);
    return pieces.where((p) => p.modelSlot == slot).toList();
  },
);

/// A new number each time the app opens. It seeds the home page's shuffle,
/// so "Trending" and "For you" feel fresh on every visit but don't jump
/// around while the shopper is looking at them. Tests can override it.
final launchSeedProvider = Provider<int>(
  (ref) => math.Random().nextInt(1 << 31),
);

/// Every product in a fresh order for this visit.
final shuffledProductsProvider = FutureProvider<List<Product>>((ref) async {
  final products = await ref.watch(productsProvider.future);
  return [...products]..shuffle(math.Random(ref.watch(launchSeedProvider)));
});

/// Trending products, in this visit's shuffled order.
final trendingProvider = FutureProvider<List<Product>>((ref) async {
  final products = await ref.watch(shuffledProductsProvider.future);
  return products.where((p) => p.trending).toList();
});

/// Products with a live flash deal, ending soonest first.
final dealsProvider = FutureProvider<List<Product>>((ref) async {
  final products = await ref.watch(productsProvider.future);
  return products.where((p) => p.hasDeal).toList()
    ..sort((a, b) => a.dealEndsAt!.compareTo(b.dealEndsAt!));
});

final collectionsProvider = FutureProvider<List<ProductCollection>>(
  (ref) => ref.watch(catalogRepositoryProvider).fetchCollections(),
);

/// The look shown in the home hero: one trending piece for each of top,
/// bottom and shoes (then outerwear and an accessory), all for the same
/// shopper, preferring pieces the drawn model can show. A dress leaves out
/// the bottoms. Empty when the catalogue has no pieces for the model; the
/// hero then shows the model in its base clothes.
final featuredOutfitProvider = FutureProvider<Outfit>((ref) async {
  final pieces = await ref.watch(outfitPiecesProvider.future);
  if (pieces.isEmpty) return Outfit.empty;
  // The outfit chosen in Admin → Home page, when there is one.
  final chosen =
      (ref.watch(homeContentProvider).value?['defaultOutfit'] as List?) ??
      const [];
  if (chosen.isNotEmpty) {
    final byId = {for (final p in pieces) p.id: p};
    var look = Outfit.empty;
    for (final id in chosen) {
      final piece = byId['$id'];
      if (piece != null) look = look.wear(piece);
    }
    if (look != Outfit.empty) return look;
  }
  final trending = pieces.where((p) => p.trending).toList();
  final drawn = pieces.where((p) => p.isGarment).toList();
  final pool = trending.isNotEmpty ? trending : pieces;
  final gender = pool.first.gender;
  final forThem = pieces
      .where((p) => p.gender == gender || p.gender == Gender.unisex)
      .toList();
  var look = Outfit.empty;
  for (final slot in const [
    GarmentSlot.top,
    GarmentSlot.bottom,
    GarmentSlot.shoes,
    GarmentSlot.outerwear,
    GarmentSlot.accessory,
  ]) {
    if (slot == GarmentSlot.bottom && look.isFullLength) continue;
    bool fits(Product p) => p.modelSlot == slot && forThem.contains(p);
    final piece =
        pool.where((p) => fits(p) && drawn.contains(p)).firstOrNull ??
        drawn.where(fits).firstOrNull ??
        pool.where(fits).firstOrNull ??
        forThem.where((p) => p.modelSlot == slot).firstOrNull;
    if (piece != null) look = look.wear(piece);
  }
  return look;
});
