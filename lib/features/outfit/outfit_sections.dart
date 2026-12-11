import 'package:flutter/material.dart';

import '../../app/links.dart';
import '../../app/motion.dart';
import '../../app/theme.dart';
import '../../app/tokens.dart';
import '../../data/models/garment.dart';
import '../../data/models/outfit.dart';
import '../../data/models/product.dart';
import '../../l10n/l10n.dart';
import '../../ui/art/product_photo.dart';
import '../../ui/components/components.dart';

/// Shopper-facing slot copy: "Add a top or dress".
extension SlotCopy on GarmentSlot {
  String addLabel(AppLocalizations l) => switch (this) {
    GarmentSlot.top => l.outfitAddTop,
    GarmentSlot.bottom => l.outfitAddBottom,
    GarmentSlot.shoes => l.outfitAddShoes,
    GarmentSlot.outerwear => l.outfitAddJacket,
    GarmentSlot.accessory => l.outfitAddAccessory,
  };
}

/// The order slots are listed in, head to toe.
const outfitSlots = [
  GarmentSlot.top,
  GarmentSlot.outerwear,
  GarmentSlot.bottom,
  GarmentSlot.shoes,
  GarmentSlot.accessory,
];

/// Jacket and accessory are extras: listed only when there's something to
/// wear in them, and left out of a look's rows until one is on.
bool isOptionalSlot(GarmentSlot slot) =>
    slot == GarmentSlot.outerwear || slot == GarmentSlot.accessory;

/// The slots to offer when [pieces] are what can be worn: every core slot,
/// plus jacket and accessory when any piece goes there.
List<GarmentSlot> slotsFor(Iterable<Product> pieces) => [
  for (final slot in outfitSlots)
    if (!isOptionalSlot(slot) || pieces.any((p) => p.modelSlot == slot)) slot,
];

/// The rows a look shows: core slots always (no bottoms under a dress or
/// abaya), jacket and accessory only when one is on.
List<GarmentSlot> lookSlots(Outfit outfit) => [
  for (final slot in outfitSlots)
    if (!(slot == GarmentSlot.bottom && outfit.isFullLength) &&
        !(isOptionalSlot(slot) && outfit[slot] == null))
      slot,
];

/// How much cheaper the best store is than the dearest one, in Turkish lira.
double savingOn(Product product) {
  if (!product.onMultipleStores) return 0;
  final highest = product.offers
      .map((o) => o.price)
      .reduce((a, b) => a > b ? a : b);
  return highest - product.price;
}

/// What the look saves by buying each piece where it's cheapest.
double savingOnLook(Outfit outfit) =>
    outfit.pieces.fold(0, (sum, p) => sum + savingOn(p));

/// "Amazon.com.tr", "Amazon.com.tr and Shein", "Amazon.com.tr, Shein and Trendyol".
String storeList(Outfit outfit, AppLocalizations l) =>
    listJoin(l, outfit.stores.map((s) => s.label).toList());

// ---------------------------------------------------------------------------
// Piece tile
// ---------------------------------------------------------------------------

/// One wearable piece in the picker. Tap to put it on, tap again to take it
/// off. The coral border and tick show it's on the model.
class PieceTile extends StatelessWidget {
  const PieceTile({
    super.key,
    required this.piece,
    required this.selected,
    required this.onTap,
  });

  final Product piece;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    final t = context.text;
    final l = context.l10n;
    final price = OPFormat.price(piece.price);
    final store = piece.store.label;

    return OPCard(
      selected: selected,
      onTap: onTap,
      padding: const EdgeInsets.all(OPSpace.sm),
      semanticLabel: selected
          ? l.outfitPieceTileOn(piece.title, price, store)
          : l.outfitPieceTileOff(piece.title, price, store),
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ProductPhoto(product: piece, radius: 10),
                  PositionedDirectional(
                    top: 6,
                    end: 6,
                    child: SelectedTick(visible: selected, size: 22),
                  ),
                  if (piece.bestOffer.onSale && !selected)
                    PositionedDirectional(
                      top: 6,
                      start: 6,
                      child: OPBadge(
                        label: l.outfitSale,
                        tone: OPBadgeTone.coral,
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(4, 10, 4, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    piece.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.bodySmall!.copyWith(
                      color: op.ink,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  // One text, so the price always shows in full and only the
                  // store name gives way on narrow tiles.
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: OPFormat.price(piece.price),
                          style: t.labelMedium!.copyWith(
                            fontWeight: FontWeight.w600,
                            color: op.ink,
                          ),
                        ),
                        TextSpan(text: '  ${piece.store.label}'),
                      ],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.bodySmall!.copyWith(fontSize: OPFontSize.caption),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Your look
// ---------------------------------------------------------------------------

/// The pieces on the model, where each is cheapest, and the total.
class LookSummary extends StatelessWidget {
  const LookSummary({
    super.key,
    required this.outfit,
    required this.onRemove,
    required this.onOpenPiece,
    required this.onAddSlot,
    this.onSave,
    this.saved = false,
    this.notShown = const {},
  });

  final Outfit outfit;

  /// Pieces worn that the model can't show yet (no picture or drawing).
  /// Listed with "Preview coming soon".
  final Set<Product> notShown;
  final ValueChanged<GarmentSlot> onRemove;
  final ValueChanged<Product> onOpenPiece;

  /// Tapping an empty slot's "Add …" row.
  final ValueChanged<GarmentSlot> onAddSlot;

  /// Shows a "Save look" button. Buying lives next to the model, where it's
  /// always in view.
  final VoidCallback? onSave;
  final bool saved;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    final t = context.text;
    final l = context.l10n;
    final saving = savingOnLook(outfit);

    return Container(
      padding: const EdgeInsets.all(OPSpace.xl),
      decoration: BoxDecoration(
        color: op.card,
        borderRadius: OPRadius.panelAll,
        border: Border.all(color: op.border),
        boxShadow: OPShadows.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(l.outfitYourLook, style: context.sectionTitleStyle),
          ),
          const SizedBox(height: 2),
          Text(
            outfit.isEmpty
                ? l.outfitNothingOnModel
                : FormatLook.count(outfit, l),
            style: t.bodySmall,
          ),
          const SizedBox(height: OPSpace.lg),
          for (final slot in lookSlots(outfit))
            AnimatedSwitcher(
              duration: OPMotion.medium,
              child: outfit[slot] == null
                  ? _EmptySlotRow(
                      key: ValueKey('empty-${slot.name}'),
                      slot: slot,
                      onTap: () => onAddSlot(slot),
                    )
                  : _PieceRow(
                      key: ValueKey('piece-${outfit[slot]!.id}'),
                      piece: outfit[slot]!,
                      previewComingSoon: notShown.contains(outfit[slot]),
                      onOpen: () => onOpenPiece(outfit[slot]!),
                      onRemove: () => onRemove(slot),
                    ),
            ),
          const SizedBox(height: OPSpace.sm),
          const Divider(),
          const SizedBox(height: OPSpace.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.outfitWholeLook, style: t.bodySmall),
                    const SizedBox(height: 2),
                    AnimatedCounter(
                      value: outfit.total,
                      semanticsPrefix: l.outfitWholeLook,
                      style: t.headlineSmall!.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              if (saving > 0)
                OPBadge(
                  label: l.outfitSaves(OPFormat.price(saving)),
                  tone: OPBadgeTone.tint,
                  icon: OPIcons.priceDrop,
                ),
            ],
          ),
          if (!outfit.isEmpty) ...[
            const SizedBox(height: OPSpace.sm),
            Text(
              l.outfitEachPieceFrom(storeList(outfit, l)),
              style: t.bodySmall,
            ),
          ],
          if (onSave != null) ...[
            const SizedBox(height: OPSpace.xl),
            OPButton(
              label: saved ? l.outfitSaved : l.outfitSaveLook,
              icon: saved ? OPIcons.savedFilled : OPIcons.saved,
              variant: OPButtonVariant.secondary,
              expand: true,
              onPressed: outfit.isEmpty ? null : onSave,
            ),
          ],
        ],
      ),
    );
  }
}

class _PieceRow extends StatelessWidget {
  const _PieceRow({
    super.key,
    required this.piece,
    required this.onOpen,
    required this.onRemove,
    this.previewComingSoon = false,
  });

  final Product piece;

  /// The model can't show this piece yet.
  final bool previewComingSoon;
  final VoidCallback onOpen;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    final t = context.text;
    final l = context.l10n;
    final saving = savingOn(piece);

    return Padding(
      padding: const EdgeInsets.only(bottom: OPSpace.sm),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              button: true,
              label: [
                l.outfitPieceRowSemantics(
                  piece.title,
                  OPFormat.price(piece.price),
                  piece.store.label,
                ),
                if (previewComingSoon) l.outfitPreviewComingSoon,
              ].join('. '),
              excludeSemantics: true,
              child: InkWell(
                onTap: onOpen,
                borderRadius: OPRadius.inputAll,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      SizedBox.square(
                        dimension: 52,
                        child: ProductPhoto(product: piece, radius: 10),
                      ),
                      const SizedBox(width: OPSpace.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              piece.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: t.bodyMedium!.copyWith(
                                color: op.ink,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            if (previewComingSoon) ...[
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  Icon(OPIcons.info, size: 14, color: op.muted),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      l.outfitPreviewComingSoon,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: t.bodySmall,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Expanded(
                                  // Shrinks rather than overflows with very
                                  // large text in the narrow tablet column.
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: AlignmentDirectional.centerStart,
                                    child: StoreBadge(
                                      store: piece.store.label,
                                      highlight: saving > 0,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: OPSpace.sm),
                                // Lira prices run long: shrink, never overflow.
                                Flexible(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: AlignmentDirectional.centerEnd,
                                    child: Text(
                                      OPFormat.price(piece.price),
                                      style: t.labelLarge!.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: op.ink,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          OPIconButton(
            icon: OPIcons.close,
            tooltip: l.outfitTakeOff(piece.title),
            onPressed: onRemove,
            size: 40,
          ),
        ],
      ),
    );
  }
}

class _EmptySlotRow extends StatelessWidget {
  const _EmptySlotRow({super.key, required this.slot, required this.onTap});

  final GarmentSlot slot;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    final label = slot.addLabel(context.l10n);
    return Padding(
      padding: const EdgeInsets.only(bottom: OPSpace.sm),
      child: Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: OPRadius.inputAll,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    borderRadius: OPRadius.mediumAll,
                    border: Border.all(color: op.inputBorder),
                  ),
                  child: Icon(OPIcons.add, color: op.muted, size: 20),
                ),
                const SizedBox(width: OPSpace.md),
                Expanded(
                  child: Text(
                    label,
                    style: context.text.bodyMedium!.copyWith(color: op.muted),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "3 pieces · 2 stores".
abstract final class FormatLook {
  static String count(Outfit outfit, AppLocalizations l) {
    final pieces = l.outfitPieceCount(outfit.pieces.length);
    final stores = l.outfitStoreCount(outfit.stores.length);
    return '$pieces · $stores';
  }
}

// ---------------------------------------------------------------------------
// Buy sheet
// ---------------------------------------------------------------------------

/// Lists every piece with a button to its cheapest store. Browsers block
/// opening several tabs at once, so each piece gets its own button.
Future<void> showBuyLookSheet(BuildContext context, Outfit outfit) {
  return showResponsiveSheet<void>(
    context,
    title: context.l10n.outfitBuyTheLook,
    builder: (c) => _BuyLookList(outfit: outfit),
    footerBuilder: (c) => _BuyLookFooter(outfit: outfit),
  );
}

class _BuyLookList extends StatelessWidget {
  const _BuyLookList({required this.outfit});

  final Outfit outfit;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    final t = context.text;
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l.outfitBuySheetIntro,
          style: t.bodyMedium!.copyWith(color: op.muted),
        ),
        const SizedBox(height: OPSpace.lg),
        for (final piece in outfit.pieces) ...[
          Container(
            padding: const EdgeInsets.all(OPSpace.md),
            decoration: BoxDecoration(
              borderRadius: OPRadius.cardAll,
              border: Border.all(color: op.border),
            ),
            child: Row(
              children: [
                SizedBox.square(
                  dimension: 56,
                  child: ProductPhoto(product: piece, radius: 10),
                ),
                const SizedBox(width: OPSpace.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        piece.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: t.bodyMedium!.copyWith(
                          color: op.ink,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      PriceText(
                        price: piece.price,
                        originalPrice: piece.originalPrice,
                        size: PriceSize.small,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: OPSpace.sm),
                OPButton(
                  label: piece.store.label,
                  trailingIcon: OPIcons.external,
                  compact: true,
                  variant: OPButtonVariant.dark,
                  semanticLabel: l.outfitBuyPieceSemantics(
                    piece.title,
                    piece.store.label,
                  ),
                  onPressed: () => openStoreLink(
                    context,
                    piece.bestOffer,
                    product: piece,
                    source: 'outfit',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: OPSpace.md),
        ],
      ],
    );
  }
}

class _BuyLookFooter extends StatelessWidget {
  const _BuyLookFooter({required this.outfit});

  final Outfit outfit;

  @override
  Widget build(BuildContext context) {
    final t = context.text;
    final l = context.l10n;
    final saving = savingOnLook(outfit);
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(FormatLook.count(outfit, l), style: t.bodySmall),
              Text(
                OPFormat.price(outfit.total),
                style: t.titleLarge!.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
        if (saving > 0)
          OPBadge(
            label: l.outfitSaves(OPFormat.price(saving)),
            tone: OPBadgeTone.tint,
            icon: OPIcons.priceDrop,
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Real photos of the look
// ---------------------------------------------------------------------------

/// The chosen pieces as real product photos, stacked top to bottom (top,
/// bottom, shoes) beside the 2D model. Empty slots show a quiet placeholder;
/// with a dress or abaya on, the bottoms slot is left out. Tapping a photo
/// opens that product.
class LookPhotoColumn extends StatelessWidget {
  const LookPhotoColumn({
    super.key,
    required this.outfit,
    required this.onOpenPiece,
    this.spacing = OPSpace.sm,
  });

  final Outfit outfit;
  final ValueChanged<Product> onOpenPiece;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    final slots = lookSlots(outfit);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: spacing,
      children: [
        for (final slot in slots)
          Expanded(
            child: _LookPhotoTile(
              slot: slot,
              piece: outfit[slot],
              onOpen: onOpenPiece,
            ),
          ),
      ],
    );
  }
}

class _LookPhotoTile extends StatelessWidget {
  const _LookPhotoTile({
    required this.slot,
    required this.piece,
    required this.onOpen,
  });

  final GarmentSlot slot;
  final Product? piece;
  final ValueChanged<Product> onOpen;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    final piece = this.piece;
    final radius = BorderRadius.circular(OPRadius.card - 4);
    final l = context.l10n;
    final label = switch (slot) {
      GarmentSlot.top when piece?.garment?.fullLength ?? false =>
        l.outfitPhotoDress,
      GarmentSlot.top => l.outfitPhotoTop,
      GarmentSlot.bottom => l.outfitPhotoBottom,
      GarmentSlot.shoes => l.outfitPhotoShoes,
      GarmentSlot.outerwear => l.outfitPhotoJacket,
      GarmentSlot.accessory => l.outfitPhotoAccessory,
    };

    final Widget tile;
    if (piece == null) {
      tile = Semantics(
        // Empty, so never a dress.
        label: switch (slot) {
          GarmentSlot.top => l.outfitNoTopYet,
          GarmentSlot.bottom => l.outfitNoBottomYet,
          GarmentSlot.shoes => l.outfitNoShoesYet,
          GarmentSlot.outerwear => l.outfitNoJacketYet,
          GarmentSlot.accessory => l.outfitNoAccessoryYet,
        },
        child: ExcludeSemantics(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: op.background,
              borderRadius: radius,
              border: Border.all(color: op.border),
            ),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(OPSpace.xs),
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: context.text.labelSmall!.copyWith(
                    fontSize: 10,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    } else {
      tile = Semantics(
        button: true,
        label: l.outfitPhotoSemantics(label, piece.fullName),
        excludeSemantics: true,
        onTap: () => onOpen(piece),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: () => onOpen(piece),
            borderRadius: radius,
            child: Stack(
              fit: StackFit.expand,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: radius,
                    border: Border.all(color: op.border),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(1),
                    child: ProductPhoto(
                      product: piece,
                      radius: OPRadius.card - 5,
                    ),
                  ),
                ),
                PositionedDirectional(
                  start: 4,
                  bottom: 4,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: op.card.withValues(alpha: 0.92),
                      borderRadius: OPRadius.pillAll,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      child: Text(
                        label,
                        style: context.text.labelSmall!.copyWith(
                          fontSize: 9.5,
                          letterSpacing: 0.6,
                          color: op.ink,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Crossfade when a piece goes on, comes off or is swapped.
    return AnimatedSwitcher(
      duration: OPMotion.medium,
      switchInCurve: OPMotion.enter,
      switchOutCurve: OPMotion.exit,
      layoutBuilder: (current, previous) =>
          Stack(fit: StackFit.expand, children: [...previous, ?current]),
      child: KeyedSubtree(key: ValueKey(piece?.id ?? 'empty'), child: tile),
    );
  }
}
