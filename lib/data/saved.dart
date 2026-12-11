import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'local_store.dart';
import 'models/garment.dart';
import 'models/outfit.dart';
import 'models/product.dart';
import 'providers.dart';

/// An outfit as the ids of its pieces, for saving.
List<String> outfitToJson(Outfit outfit) => [
  for (final p in outfit.pieces) p.id,
];

/// Rebuilds an outfit from saved ids. Pieces no longer in the catalogue are
/// left off.
Outfit outfitFromJson(Object? json, Product? Function(String) lookup) {
  final ids = jsonAs<List<dynamic>>(json)?.whereType<String>() ?? const [];
  return ids
      .map(lookup)
      .whereType<Product>()
      .where((p) => p.modelSlot != null)
      .fold(Outfit.empty, (look, p) => look.wear(p));
}

/// Looks the shopper saved from the Outfit Builder. Kept on the device;
/// swap for Firestore later without touching the screens.
class SavedLooksController extends Notifier<List<SavedLook>> {
  int _next = 1;

  @override
  List<SavedLook> build() {
    final store = ref.watch(localStoreProvider);
    final lookup = ref.watch(productLookupProvider);
    final stored =
        jsonAs<List<dynamic>>(store.read(StoreKeys.savedLooks)) ?? const [];
    // Until the catalogue arrives every piece is unknown. Show no looks, and
    // keep the stored ones exactly as they are (after any look saved in the
    // meantime) instead of saving them without their pieces. This rebuilds
    // once products are in.
    final ready = ref.watch(productsReadyProvider);
    listenSelf(
      (_, looks) => store.write(StoreKeys.savedLooks, [
        for (final l in looks)
          {
            'id': l.id,
            'name': l.name,
            'pieces': outfitToJson(l.outfit),
            'skinTone': l.skinTone.name,
            'figure': l.figure.name,
            'styling': l.styling.toJson(),
            'savedAt': l.savedAt.toIso8601String(),
          },
        if (!ready) ...stored,
      ]),
    );
    // Continue numbering after the highest stored id, loaded or not.
    for (final raw in stored) {
      final id = jsonAs<String>(jsonAs<Map<String, dynamic>>(raw)?['id']);
      final n = int.tryParse(id?.replaceFirst('look-', '') ?? '') ?? 0;
      if (n >= _next) _next = n + 1;
    }
    if (!ready) return const [];

    final looks = <SavedLook>[];
    for (final raw in stored) {
      final m = jsonAs<Map<String, dynamic>>(raw);
      final id = jsonAs<String>(m?['id']);
      final outfit = outfitFromJson(m?['pieces'], lookup);
      if (m == null || id == null || outfit.isEmpty) continue;
      looks.add(
        SavedLook(
          id: id,
          name: jsonAs<String>(m['name']) ?? 'Look',
          outfit: outfit,
          skinTone:
              enumByName(SkinTone.values, m['skinTone']) ?? SkinTone.medium,
          figure:
              enumByName(ModelFigure.values, m['figure']) ?? ModelFigure.woman,
          styling: ModelStyling.fromJson(m['styling']),
          savedAt:
              DateTime.tryParse(jsonAs<String>(m['savedAt']) ?? '') ??
              DateTime.now(),
        ),
      );
    }
    return looks;
  }

  /// Saves [outfit] as a new look and returns it. Newest first.
  ///
  /// [name] turns the look's number into its name, in the shopper's
  /// language ("Look 3"). The name is stored as it is.
  SavedLook save(
    Outfit outfit,
    SkinTone skinTone, {
    String Function(int number)? name,
    ModelFigure figure = ModelFigure.woman,
    ModelStyling styling = ModelStyling.standard,
  }) {
    final look = SavedLook(
      id: 'look-${_next++}',
      name: name?.call(state.length + 1) ?? 'Look ${state.length + 1}',
      outfit: outfit,
      skinTone: skinTone,
      figure: figure,
      styling: styling,
      savedAt: DateTime.now(),
    );
    state = [look, ...state];
    return look;
  }

  void remove(String id) => state = state.where((l) => l.id != id).toList();
}

final savedLooksProvider =
    NotifierProvider<SavedLooksController, List<SavedLook>>(
      SavedLooksController.new,
    );

/// Ids of products the shopper saved (the heart button), newest first.
class SavedItemsController extends Notifier<List<String>> {
  /// Whatever the shopper saved; nothing on first launch.
  @override
  List<String> build() {
    final store = ref.watch(localStoreProvider);
    listenSelf((_, ids) => store.write(StoreKeys.savedItems, ids));
    final saved = jsonAs<List<dynamic>>(store.read(StoreKeys.savedItems));
    return saved?.whereType<String>().toList() ?? const [];
  }

  bool contains(String productId) => state.contains(productId);

  /// Saves the product, or un-saves it if already saved. Returns true when
  /// it is now saved.
  bool toggle(String productId) {
    if (state.contains(productId)) {
      state = state.where((id) => id != productId).toList();
      return false;
    }
    state = [productId, ...state];
    return true;
  }

  void remove(String productId) =>
      state = state.where((id) => id != productId).toList();
}

final savedItemsProvider = NotifierProvider<SavedItemsController, List<String>>(
  SavedItemsController.new,
);
