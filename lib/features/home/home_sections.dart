import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/motion.dart';
import '../../app/router.dart';
import '../../app/theme.dart';
import '../../app/tokens.dart';
import '../../data/models/collection.dart';
import '../../data/models/outfit.dart';
import '../../data/models/product.dart';
import '../../data/models/product_title.dart';
import '../../data/models/store.dart';
import '../../l10n/l10n.dart';
import '../../ui/art/product_photo.dart';
import '../../ui/components/components.dart';
import '../../ui/model/fashion_model.dart';
import '../../data/model_art.dart';

String _lookSummary(AppLocalizations l, Outfit outfit) =>
    '${l.homeLookPieces(outfit.pieces.length)} · '
    '${l.homeLookStores(outfit.stores.length)}';

// ---------------------------------------------------------------------------
// Hero
// ---------------------------------------------------------------------------

/// Desktop and tablet hero: charcoal panel with the dressed model, the look's
/// pieces and a "Buy the look" pill.
class HomeHero extends ConsumerWidget {
  const HomeHero({super.key, required this.outfit});

  static const double _modelTop = 32;
  static const double _lookCardWidth = 220;
  static const double _lookCardGap = 16;

  /// Below this window width the "On the model" card is always hidden.
  static const double _lookCardMinScreen = 900;

  final Outfit outfit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final op = context.op;
    final desktop = context.isDesktop;
    final ids = outfit.pieces.map((p) => p.id).toList();
    final stageHeight = desktop ? 500.0 : 440.0;
    // Drawn or illustrated: they're different shapes.
    final modelAspect = FashionModel(outfit: outfit)
        .aspectRatioWith(ref.watch(modelArtNowProvider));
    final l = context.l10n;

    final copy = Padding(
      padding: EdgeInsets.all(desktop ? 56 : 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Eyebrow(l.homeHeroEyebrow, color: op.onCharcoalMuted),
          const SizedBox(height: OPSpace.lg),
          WordReveal(
            l.homeHeroTitle,
            style: context.pageTitleStyle.copyWith(color: op.onCharcoal),
            delay: const Duration(milliseconds: 120),
          ),
          const SizedBox(height: OPSpace.lg),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Text(
              l.homeHeroBody,
              style: context.text.bodyLarge!.copyWith(
                color: op.onCharcoalMuted,
              ),
            ),
          ),
          const SizedBox(height: OPSpace.xxl),
          Wrap(
            spacing: OPSpace.md,
            runSpacing: OPSpace.md,
            children: [
              OPButton(
                label: l.homeDressTheModel,
                icon: OPIcons.outfit,
                onPressed: () => context.go(Routes.outfit),
              ),
              OPButton(
                label: l.homeBrowseTrending,
                variant: OPButtonVariant.secondaryOnDark,
                onPressed: () => context.go(Routes.search),
              ),
            ],
          ),
          const SizedBox(height: OPSpace.xxl),
          Wrap(
            spacing: OPSpace.sm,
            runSpacing: OPSpace.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                l.homePricesFrom,
                style: context.text.bodySmall!.copyWith(
                  color: op.onCharcoalMuted,
                ),
              ),
              for (final store in Store.values) _DarkPill(store.label),
            ],
          ),
        ],
      ),
    );

    final stage = SizedBox(
      height: stageHeight,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          // The model fills the stage height (minus a 32px top margin) at its
          // aspect ratio.
          final modelWidth = (stageHeight - _modelTop) * modelAspect;

          // The "On the model" card only shows on wide screens, and only when
          // it fits fully beside the model, so it never covers the face.
          final showCard =
              desktop &&
              context.screenWidth >= _lookCardMinScreen &&
              width >= _lookCardWidth + _lookCardGap + modelWidth;

          // Centred normally; pushed towards the end to clear the card when
          // it shows. Measured from the start edge, so RTL mirrors it.
          final centredLeft = (width - modelWidth) / 2;
          final modelLeft = showCard
              ? math.max(centredLeft, _lookCardWidth + _lookCardGap)
              : centredLeft;
          final modelCentre = modelLeft + modelWidth / 2;
          final disc = stageHeight * 0.84;

          return Stack(
            clipBehavior: Clip.none,
            children: [
              // Soft disc behind the model.
              PositionedDirectional(
                start: modelCentre - disc / 2,
                width: disc,
                bottom: -stageHeight * 0.18,
                height: disc,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: op.onCharcoal.withValues(alpha: 0.06),
                  ),
                ),
              ),
              PositionedDirectional(
                start: modelLeft,
                width: modelWidth,
                top: _modelTop,
                bottom: 0,
                child: FashionModel(
                  outfit: outfit,
                  figure: outfit.suggestedFigure,
                  live3d: true,
                ),
              ),
              if (showCard)
                PositionedDirectional(
                  start: 0,
                  top: 56,
                  width: _lookCardWidth,
                  child: FadeSlideIn(
                    delay: const Duration(milliseconds: 200),
                    child: _LookCard(outfit: outfit),
                  ),
                ),
              PositionedDirectional(
                end: desktop ? 32 : 20,
                bottom: 36,
                child: FadeSlideIn(
                  delay: const Duration(milliseconds: 320),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: OPRadius.pillAll,
                      boxShadow: [
                        BoxShadow(
                          color: op.primary.withValues(alpha: 0.35),
                          blurRadius: 24,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: OPButton(
                      label: l.homeBuyTheLook,
                      trailingIcon: OPIcons.forward,
                      semanticLabel: l.homeBuyTheLookSemantic(
                        _lookSummary(l, outfit),
                        OPFormat.price(outfit.total),
                      ),
                      onPressed: () => context.go(Routes.outfitLook(ids)),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: op.charcoal,
        borderRadius: OPRadius.panelLargeAll,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            flex: 11,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: copy,
            ),
          ),
          Expanded(flex: 9, child: stage),
        ],
      ),
    );
  }
}

class _DarkPill extends StatelessWidget {
  const _DarkPill(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    return Container(
      height: 26,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: ShapeDecoration(
        shape: StadiumBorder(
          side: BorderSide(color: op.onCharcoal.withValues(alpha: 0.2)),
        ),
      ),
      child: Center(
        widthFactor: 1,
        child: Text(
          label,
          style: context.text.labelMedium!.copyWith(
            fontSize: OPFontSize.caption,
            color: op.onCharcoal,
          ),
        ),
      ),
    );
  }
}

/// Floating card listing the pieces on the hero model.
class _LookCard extends StatelessWidget {
  const _LookCard({required this.outfit});

  final Outfit outfit;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    final t = context.text;
    return Container(
      padding: const EdgeInsets.all(OPSpace.lg),
      decoration: BoxDecoration(
        color: op.card,
        borderRadius: OPRadius.cardAll,
        boxShadow: OPShadows.floating,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Eyebrow(context.l10n.homeOnTheModel),
          const SizedBox(height: OPSpace.md),
          for (final piece in outfit.pieces)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  SizedBox.square(
                    dimension: 40,
                    child: ProductPhoto(product: piece, radius: 8),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          // "Black Tailored Blazer", not "Women's ...".
                          piece.shortTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: t.bodySmall!.copyWith(
                            color: op.ink,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          piece.store.label,
                          style: t.bodySmall!.copyWith(
                            fontSize: OPFontSize.caption,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    OPFormat.price(piece.price),
                    style: t.labelMedium!.copyWith(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          const Divider(),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(context.l10n.homeTotal, style: t.bodySmall),
              const SizedBox(width: OPSpace.sm),
              // Lira totals run long ("₺12.574,97"): shrink, never overflow.
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerEnd,
                  child: AnimatedCounter(
                    value: outfit.total,
                    style: t.titleSmall,
                    semanticsPrefix: context.l10n.homeTotal,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Mobile hero: compact charcoal card with the model and "Try it".
class MobileHeroCard extends StatelessWidget {
  const MobileHeroCard({super.key, required this.outfit});

  final Outfit outfit;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    final ids = outfit.pieces.map((p) => p.id).toList();
    final l = context.l10n;
    return Container(
      clipBehavior: Clip.antiAlias,
      padding: const EdgeInsetsDirectional.only(
        start: OPSpace.xl,
        end: OPSpace.sm,
      ),
      decoration: BoxDecoration(
        color: op.charcoal,
        borderRadius: OPRadius.panelAll,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: OPSpace.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Eyebrow(l.navOutfitBuilder, color: op.onCharcoalMuted),
                  const SizedBox(height: OPSpace.sm),
                  Semantics(
                    header: true,
                    child: Text(
                      l.homeMobileHeroTitle,
                      style: context.text.headlineSmall!.copyWith(
                        fontSize: OPFontSize.cardTitle,
                        color: op.onCharcoal,
                      ),
                    ),
                  ),
                  const SizedBox(height: OPSpace.sm),
                  Text(
                    '${_lookSummary(l, outfit)} · ${OPFormat.price(outfit.total)}',
                    style: context.text.bodySmall!.copyWith(
                      color: op.onCharcoalMuted,
                    ),
                  ),
                  const SizedBox(height: OPSpace.lg),
                  OPButton(
                    label: l.homeTryIt,
                    trailingIcon: OPIcons.forward,
                    compact: true,
                    onPressed: () => context.go(Routes.outfitLook(ids)),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: OPSpace.lg),
            child: SizedBox(
              width: 96,
              height: 236,
              child: FashionModel(
                outfit: outfit,
                figure: outfit.suggestedFigure,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Categories
// ---------------------------------------------------------------------------

// ---------------------------------------------------------------------------
// Product rails
// ---------------------------------------------------------------------------

/// A row of product cards: swipeable on phones, a fixed row on larger screens.
class ProductRail extends StatelessWidget {
  const ProductRail({super.key, required this.products});

  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    if (context.isMobile) {
      // Cards slide in from the end side: the right, or the left in RTL.
      final rtl = Directionality.of(context) == TextDirection.rtl;
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: context.gutter),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: OPSpace.lg,
          children: [
            for (var i = 0; i < products.length; i++)
              FadeSlideIn(
                delay: StaggeredList.delayFor(i, maxStaggered: 4),
                offset: Offset(
                  rtl ? -OPMotion.slideDistance : OPMotion.slideDistance,
                  0,
                ),
                child: SizedBox(
                  width: 164,
                  child: ProductCard(
                    product: products[i],
                    onTap: () => openProduct(context, products[i]),
                  ),
                ),
              ),
          ],
        ),
      );
    }

    final columns = context.isDesktop ? OPGrid.maxColumns : 3;
    final shown = products.take(columns).toList();
    return PageContainer(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: OPSpace.xl,
        children: [
          for (var i = 0; i < columns; i++)
            Expanded(
              child: i < shown.length
                  ? FadeSlideIn(
                      delay: StaggeredList.delayFor(i),
                      child: ProductCard(
                        product: shown[i],
                        onTap: () => openProduct(context, shown[i]),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Collections
// ---------------------------------------------------------------------------

class CollectionsRow extends StatelessWidget {
  const CollectionsRow({
    super.key,
    required this.collections,
    required this.productsById,
  });

  final List<ProductCollection> collections;
  final Map<String, Product> productsById;

  @override
  Widget build(BuildContext context) {
    final cards = [
      for (var i = 0; i < collections.length; i++)
        FadeSlideIn(
          delay: StaggeredList.delayFor(i),
          child: _CollectionCard(
            collection: collections[i],
            products: [
              for (final id in collections[i].productIds.take(3))
                ?productsById[id],
            ],
          ),
        ),
    ];

    if (context.isMobile) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: context.gutter),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: OPSpace.lg,
          children: [for (final c in cards) SizedBox(width: 280, child: c)],
        ),
      );
    }
    return PageContainer(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: OPSpace.xl,
        children: [for (final c in cards) Expanded(child: c)],
      ),
    );
  }
}

class _CollectionCard extends StatelessWidget {
  const _CollectionCard({required this.collection, required this.products});

  final ProductCollection collection;
  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    const tile = 104.0;
    const step = 52.0;

    return OPCard(
      padding: EdgeInsets.zero,
      semanticLabel: context.l10n.homeCollectionSemantic(
        collection.title,
        collection.subtitle,
      ),
      onTap: () => context.go(Routes.searchFor(collection.title)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ColoredBox(
            color: op.tint,
            child: SizedBox(
              height: 168,
              child: Center(
                child: SizedBox(
                  width: tile + step * (products.length - 1).clamp(0, 2),
                  height: tile + 12,
                  child: Stack(
                    children: [
                      for (var i = 0; i < products.length; i++)
                        PositionedDirectional(
                          start: i * step,
                          top: i.isOdd ? 0 : 12,
                          child: Container(
                            width: tile,
                            height: tile,
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              color: op.card,
                              borderRadius: OPRadius.inputAll,
                              boxShadow: OPShadows.soft,
                            ),
                            child: ProductPhoto(
                              product: products[i],
                              radius: 11,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(OPSpace.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  collection.title,
                  style: context.text.headlineSmall!.copyWith(
                    fontSize: OPFontSize.cardTitle,
                  ),
                ),
                const SizedBox(height: 6),
                Text(collection.subtitle, style: context.text.bodySmall),
                const SizedBox(height: OPSpace.lg),
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        context.l10n.homeShopTheEdit,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.labelLarge!.copyWith(
                          fontSize: OPFontSize.compact,
                          color: op.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Icon(OPIcons.forward, size: 18, color: op.primary),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Price-drop alerts (mobile bell)
// ---------------------------------------------------------------------------

void showPriceDrops(BuildContext context, List<Product> drops) {
  showResponsiveSheet<void>(
    context,
    title: context.l10n.homePriceDrops,
    builder: (sheetContext) {
      if (drops.isEmpty) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: OPSpace.xl),
          child: Text(
            sheetContext.l10n.homeNoPriceDrops,
            style: sheetContext.text.bodyMedium,
          ),
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final p in drops)
            Semantics(
              button: true,
              label: sheetContext.l10n.homePriceDropSemantic(
                p.fullName,
                OPFormat.price(p.price),
                OPFormat.price(p.previousPrice!),
              ),
              excludeSemantics: true,
              child: InkWell(
                borderRadius: OPRadius.cardAll,
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  openProduct(context, p);
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: OPSpace.sm),
                  child: Row(
                    children: [
                      SizedBox.square(
                        dimension: 56,
                        child: ProductPhoto(product: p),
                      ),
                      const SizedBox(width: OPSpace.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              p.title,
                              style: sheetContext.text.bodyMedium!.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 2),
                            PriceText(
                              price: p.price,
                              originalPrice: p.previousPrice,
                              size: PriceSize.small,
                            ),
                          ],
                        ),
                      ),
                      Icon(OPIcons.chevronRight, color: sheetContext.op.muted),
                    ],
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );
}
