import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'local_store.dart';
import 'model_art.dart';
import 'models/garment.dart';
import 'models/outfit.dart';
import 'models/product.dart';
import 'providers.dart';
import 'saved.dart';

/// What's on the Outfit Builder's model right now.
class OutfitBuilderState {
  const OutfitBuilderState({
    this.outfit = Outfit.empty,
    this.skinTone = SkinTone.medium,
    this.figure = ModelFigure.woman,
    this.styling = ModelStyling.standard,
    this.shuffles = 0,
  });

  final Outfit outfit;
  final SkinTone skinTone;
  final ModelFigure figure;

  /// Hair and extras.
  final ModelStyling styling;

  /// How many times "Shuffle" was pressed: the model does a little turn
  /// each time. Not saved.
  final int shuffles;

  OutfitBuilderState copyWith({
    Outfit? outfit,
    SkinTone? skinTone,
    ModelFigure? figure,
    ModelStyling? styling,
    int? shuffles,
  }) => OutfitBuilderState(
    outfit: outfit ?? this.outfit,
    skinTone: skinTone ?? this.skinTone,
    figure: figure ?? this.figure,
    styling: styling ?? this.styling,
    shuffles: shuffles ?? this.shuffles,
  );
}

/// The Outfit Builder's look. Lives above the screen so the look survives
/// switching tabs or opening a product page.
class OutfitBuilderController extends Notifier<OutfitBuilderState> {
  /// The look on the model is remembered between visits.
  @override
  OutfitBuilderState build() {
    final store = ref.watch(localStoreProvider);
    final lookup = ref.watch(productLookupProvider);
    final m = jsonAs<Map<String, dynamic>>(store.read(StoreKeys.outfit));
    // Until the catalogue arrives the stored pieces can't be found: keep
    // them in storage as they are, and show the model's settings without
    // them. Settings changed meanwhile are still saved. This rebuilds once
    // products are in.
    final ready = ref.watch(productsReadyProvider);
    listenSelf(
      (_, s) => store.write(StoreKeys.outfit, {
        'pieces': (!ready && s.outfit.isEmpty)
            ? (m == null ? const <String>[] : m['pieces'])
            : outfitToJson(s.outfit),
        'skinTone': s.skinTone.name,
        'figure': s.figure.name,
        'styling': s.styling.toJson(),
      }),
    );
    if (m == null) return const OutfitBuilderState();
    return OutfitBuilderState(
      outfit: ready ? outfitFromJson(m['pieces'], lookup) : Outfit.empty,
      skinTone: enumByName(SkinTone.values, m['skinTone']) ?? SkinTone.medium,
      figure: enumByName(ModelFigure.values, m['figure']) ?? ModelFigure.woman,
      styling: ModelStyling.fromJson(m['styling']),
    );
  }

  Outfit get outfit => state.outfit;

  /// Wears [piece], or takes it off if it's already on.
  void toggle(Product piece) {
    if (state.outfit.contains(piece)) {
      state = state.copyWith(outfit: state.outfit.toggle(piece));
    } else {
      wear(piece);
    }
  }

  /// The model pictures, to know what the model can show.
  ModelArt get art => ref.read(modelArtNowProvider);

  /// Puts [piece] on, replacing whatever was in its slot. Switches figure
  /// when the piece only shows on the other one: a women's piece on the man,
  /// or a bag pictured only on the woman. Pieces the model can't show are
  /// ignored.
  void wear(Product piece) {
    if (piece.modelSlot == null || !art.canShow(piece)) return;
    final outfit = state.outfit.wear(piece);
    final figure = art.figureFor([piece], state.figure);
    state = state.copyWith(outfit: outfit.wearableBy(figure), figure: figure);
  }

  void remove(GarmentSlot slot) =>
      state = state.copyWith(outfit: state.outfit.remove(slot));

  /// Replaces the whole look, e.g. a shuffle, an undo or a "Buy the look"
  /// link. A look with women's pieces switches the man model to the woman.
  void dress(Outfit outfit) => state = state.copyWith(
    outfit: outfit,
    figure: art.figureFor(outfit.pieces, state.figure),
  );

  /// Replaces the whole look with [pieces]. Pieces the model can't show are
  /// skipped.
  void dressIn(Iterable<Product> pieces) => dress(
    pieces
        .where((p) => p.modelSlot != null && art.canShow(p))
        .fold<Outfit>(Outfit.empty, (look, p) => look.wear(p)),
  );

  void clear() => dress(Outfit.empty);

  /// Marks a shuffle, so the model turns.
  void shuffled() => state = state.copyWith(shuffles: state.shuffles + 1);

  void setSkinTone(SkinTone tone) => state = state.copyWith(skinTone: tone);

  /// Switches the model. Pieces the new figure can't wear come off.
  void setFigure(ModelFigure figure) => state = state.copyWith(
    figure: figure,
    outfit: state.outfit.wearableBy(figure),
  );

  void setStyling(ModelStyling styling) =>
      state = state.copyWith(styling: styling);
}

final outfitBuilderProvider =
    NotifierProvider<OutfitBuilderController, OutfitBuilderState>(
      OutfitBuilderController.new,
    );
