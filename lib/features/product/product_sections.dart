import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/links.dart';
import '../../app/market.dart';
import '../../app/motion.dart';
import '../../app/router.dart';
import '../../app/theme.dart';
import '../../app/tokens.dart';
import '../../data/models/product.dart';
import '../../data/models/store.dart';
import '../../l10n/l10n.dart';
import '../../l10n/labels.dart';
import '../../ui/art/product_photo.dart';
import '../../ui/model/try_on_gate.dart';
import '../../ui/components/components.dart';
import 'product_screen.dart';

// ---------------------------------------------------------------------------
// Gallery
// ---------------------------------------------------------------------------

/// The product's photos from the backend, or a plain placeholder when it has
/// none. With several pictures, small ones sit under the main one and
/// pressing one shows it. Pressing the main picture opens it full screen,
/// where it can be zoomed (pinch, scroll or double tap) and swiped.
class ProductGallery extends StatefulWidget {
  const ProductGallery({super.key, required this.product, required this.art});

  final Product product;

  /// The art in the currently chosen colour. Not drawn on this page; kept for
  /// callers that pass it.
  final ProductArtSpec art;

  @override
  State<ProductGallery> createState() => _ProductGalleryState();
}

class _ProductGalleryState extends State<ProductGallery> {
  /// How much the main picture is magnified under the mouse.
  static const _hoverZoom = 2.2;
  static const _thumb = 72.0;

  int _index = 0;

  /// Where the mouse is over the main picture (the point that stays put
  /// while it is magnified), or null when it isn't over it.
  Alignment? _hover;

  @override
  void didUpdateWidget(ProductGallery old) {
    super.didUpdateWidget(old);
    if (old.product.id != widget.product.id) _index = 0;
  }

  Future<void> _open(List<String> photos) async {
    final picked = await showDialog<int>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.92),
      builder: (_) => _PhotoViewer(
        product: widget.product,
        photos: photos,
        initial: _index,
      ),
    );
    if (picked != null && mounted) setState(() => _index = picked);
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final photos = p.photos;
    final index = _index.clamp(0, photos.isEmpty ? 0 : photos.length - 1);
    // Under the mouse the picture is magnified around the pointer, as shop
    // sites do; touch screens zoom in the full-screen view. The mouse is
    // watched from outside the picture's stack: the press layer on top of
    // the photo would otherwise keep the pointer from it.
    final main = AspectRatio(
      aspectRatio: 1,
      child: Hero(
        tag: 'product-art-${p.id}',
        child: ClipRRect(
          borderRadius: OPRadius.panelAll,
          child: LayoutBuilder(
            builder: (context, box) => MouseRegion(
              cursor: photos.isEmpty
                  ? MouseCursor.defer
                  : SystemMouseCursors.zoomIn,
              onHover: photos.isEmpty
                  ? null
                  : (e) => setState(
                      () => _hover = Alignment(
                        (e.localPosition.dx / box.maxWidth * 2 - 1).clamp(
                          -1,
                          1,
                        ),
                        (e.localPosition.dy / box.maxHeight * 2 - 1).clamp(
                          -1,
                          1,
                        ),
                      ),
                    ),
              onExit: (_) => setState(() => _hover = null),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  AnimatedScale(
                    scale: _hover == null ? 1 : _hoverZoom,
                    alignment: _hover ?? Alignment.center,
                    duration: const Duration(milliseconds: 140),
                    curve: Curves.easeOut,
                    child: ProductPhoto(
                      product: p,
                      radius: 0,
                      semanticLabel: p.title,
                      url: photos.isEmpty ? null : photos[index],
                      detail: _hoverZoom,
                    ),
                  ),
                  if (photos.isNotEmpty)
                    Positioned.fill(
                      child: Material(
                        type: MaterialType.transparency,
                        child: InkWell(
                          mouseCursor: SystemMouseCursors.zoomIn,
                          onTap: () => _open(photos),
                        ),
                      ),
                    ),
                  // The badge leaves while the picture is magnified.
                  if (p.priceDropped && _hover == null)
                    PositionedDirectional(
                      top: OPSpace.lg,
                      start: OPSpace.lg,
                      child: OPBadge(
                        label: context.l10n.commonPriceDropped,
                        icon: OPIcons.priceDrop,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    if (photos.length < 2) return main;

    Widget thumbs(Axis axis) => ListView.separated(
      scrollDirection: axis,
      itemCount: photos.length,
      separatorBuilder: (_, _) =>
          const SizedBox(width: OPSpace.sm, height: OPSpace.sm),
      itemBuilder: (context, i) {
        final selected = i == index;
        return Semantics(
          button: true,
          selected: selected,
          label: '${p.title} ${i + 1}/${photos.length}',
          excludeSemantics: true,
          child: MouseRegion(
            // Like shop sites: pointing at a small picture shows it.
            onEnter: (_) => setState(() => _index = i),
            child: InkWell(
              borderRadius: OPRadius.inputAll,
              onTap: () => setState(() => _index = i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: _thumb,
                height: _thumb,
                decoration: BoxDecoration(
                  borderRadius: OPRadius.inputAll,
                  border: Border.all(
                    color: selected ? context.op.primary : context.op.border,
                    width: selected ? 2 : 1,
                  ),
                ),
                padding: const EdgeInsets.all(2),
                child: ProductPhoto(product: p, radius: 6, url: photos[i]),
              ),
            ),
          ),
        );
      },
    );

    // Wide screens: small pictures down the side of the main one. Phones:
    // in a row under it.
    if (context.isDesktop) {
      return LayoutBuilder(
        builder: (context, box) {
          final side = box.maxWidth - _thumb - OPSpace.md;
          return SizedBox(
            height: side,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(width: _thumb, child: thumbs(Axis.vertical)),
                const SizedBox(width: OPSpace.md),
                SizedBox(width: side, child: main),
              ],
            ),
          );
        },
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        main,
        const SizedBox(height: OPSpace.md),
        SizedBox(height: _thumb, child: thumbs(Axis.horizontal)),
      ],
    );
  }
}

/// A product's pictures full screen on a dark backdrop: swipe (or the
/// arrows) between them, pinch, scroll or double tap to zoom. Closing
/// returns the picture that was showing.
class _PhotoViewer extends StatefulWidget {
  const _PhotoViewer({
    required this.product,
    required this.photos,
    required this.initial,
  });

  final Product product;
  final List<String> photos;
  final int initial;

  @override
  State<_PhotoViewer> createState() => _PhotoViewerState();
}

class _PhotoViewerState extends State<_PhotoViewer> {
  late final _pages = PageController(initialPage: widget.initial);
  late int _index = widget.initial;
  final _zoom = TransformationController();

  bool get _zoomed => _zoom.value.getMaxScaleOnAxis() > 1.01;

  @override
  void initState() {
    super.initState();
    // Swiping moves the zoomed picture, not the page.
    _zoom.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _pages.dispose();
    _zoom.dispose();
    super.dispose();
  }

  void _go(int i) {
    _zoom.value = Matrix4.identity();
    _pages.animateToPage(
      i,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
    );
  }

  void _toggleZoom(TapDownDetails at) {
    if (_zoomed) {
      _zoom.value = Matrix4.identity();
      return;
    }
    const scale = 2.5;
    final p = at.localPosition;
    _zoom.value = Matrix4.identity()
      ..translateByDouble(-p.dx * (scale - 1), -p.dy * (scale - 1), 0, 1)
      ..scaleByDouble(scale, scale, 1, 1);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final many = widget.photos.length > 1;
    Widget round(IconData icon, String label, VoidCallback onTap) => Material(
      color: Colors.white.withValues(alpha: 0.14),
      shape: const CircleBorder(),
      child: IconButton(
        icon: Icon(icon, color: Colors.white),
        tooltip: label,
        onPressed: onTap,
      ),
    );
    return Dialog.fullscreen(
      backgroundColor: Colors.transparent,
      child: SafeArea(
        child: Stack(
          children: [
            PageView.builder(
              controller: _pages,
              physics: _zoomed ? const NeverScrollableScrollPhysics() : null,
              itemCount: widget.photos.length,
              onPageChanged: (i) => setState(() {
                _index = i;
                _zoom.value = Matrix4.identity();
              }),
              itemBuilder: (context, i) => GestureDetector(
                onDoubleTapDown: i == _index ? _toggleZoom : null,
                onDoubleTap: () {},
                child: InteractiveViewer(
                  transformationController: i == _index ? _zoom : null,
                  minScale: 1,
                  maxScale: 5,
                  child: Center(
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: ProductPhoto(
                        product: widget.product,
                        radius: 0,
                        semanticLabel: widget.product.title,
                        url: widget.photos[i],
                        fit: BoxFit.contain,
                        detail: 2,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            PositionedDirectional(
              top: OPSpace.md,
              end: OPSpace.md,
              child: round(
                OPIcons.close,
                l.commonClose,
                () => Navigator.of(context).pop(_index),
              ),
            ),
            if (many && _index > 0)
              PositionedDirectional(
                start: OPSpace.md,
                top: 0,
                bottom: 0,
                child: Center(
                  child: round(
                    Directionality.of(context) == TextDirection.rtl
                        ? OPIcons.chevronRight
                        : OPIcons.chevronLeft,
                    l.commonBack,
                    () => _go(_index - 1),
                  ),
                ),
              ),
            if (many && _index < widget.photos.length - 1)
              PositionedDirectional(
                end: OPSpace.md,
                top: 0,
                bottom: 0,
                child: Center(
                  child: round(
                    Directionality.of(context) == TextDirection.rtl
                        ? OPIcons.chevronLeft
                        : OPIcons.chevronRight,
                    '${_index + 2}/${widget.photos.length}',
                    () => _go(_index + 1),
                  ),
                ),
              ),
            if (many)
              Positioned(
                left: 0,
                right: 0,
                bottom: OPSpace.lg,
                child: Center(
                  child: Text(
                    '${_index + 1} / ${widget.photos.length}',
                    style: context.text.bodySmall!.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Buy box
// ---------------------------------------------------------------------------

/// Brand, title, rating, best price, colour and size, and the main actions.
class BuyBox extends StatelessWidget {
  const BuyBox({
    super.key,
    required this.product,
    required this.colourIndex,
    required this.onColour,
    required this.size,
    required this.onSize,
    required this.onRatingTap,
    this.showActions = true,
  });

  final Product product;
  final int colourIndex;
  final ValueChanged<int> onColour;
  final String? size;
  final ValueChanged<String> onSize;
  final VoidCallback onRatingTap;

  /// Phones show the actions in the sticky bar instead.
  final bool showActions;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    final t = context.text;
    final l = context.l10n;
    final p = product;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Eyebrow(p.brand),
        const SizedBox(height: OPSpace.sm),
        Semantics(
          header: true,
          child: Text(
            p.title,
            style: context.isDesktop ? t.headlineLarge : t.headlineMedium,
          ),
        ),
        const SizedBox(height: OPSpace.md),
        Semantics(
          button: true,
          hint: l.productShowReviews,
          child: InkWell(
            onTap: onRatingTap,
            borderRadius: OPRadius.inputAll,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: OPSpace.xs),
              child: RatingStars(rating: p.rating, count: p.reviewCount),
            ),
          ),
        ),
        const SizedBox(height: OPSpace.xl),
        PriceText(
          price: p.price,
          originalPrice: p.originalPrice,
          size: PriceSize.large,
        ),
        if (p.bestOffer.updatedAt != null) ...[
          const SizedBox(height: OPSpace.xs),
          PriceUpdatedText(updatedAt: p.bestOffer.updatedAt),
        ],
        const SizedBox(height: OPSpace.sm),
        Wrap(
          spacing: OPSpace.sm,
          runSpacing: OPSpace.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              p.onMultipleStores ? l.productCheapestAt : l.productSoldBy,
              style: t.bodySmall,
            ),
            StoreBadge(store: p.store.label, highlight: true),
            if (p.onMultipleStores)
              Text(l.productOutOfStores(p.offers.length), style: t.bodySmall),
          ],
        ),
        if (p.priceDropped) ...[
          const SizedBox(height: OPSpace.md),
          Row(
            children: [
              Icon(OPIcons.priceDrop, size: 18, color: op.primary),
              const SizedBox(width: OPSpace.sm),
              Flexible(
                child: Text(
                  l.productPriceDownFrom(
                    OPFormat.price(p.previousPrice! - p.price),
                    OPFormat.price(p.previousPrice!),
                  ),
                  style: t.bodySmall!.copyWith(
                    color: op.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
        if (p.hasDeal) ...[
          const SizedBox(height: OPSpace.lg),
          Wrap(
            spacing: OPSpace.md,
            runSpacing: OPSpace.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                l.productDealEndsIn,
                style: t.labelMedium!.copyWith(color: op.ink),
              ),
              RollingCountdown(endsAt: p.dealEndsAt!),
            ],
          ),
        ],
        if (p.colours.isNotEmpty) ...[
          const SizedBox(height: OPSpace.xl),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(text: l.productColourLabel),
                TextSpan(
                  text: colourName(l, p.colours[colourIndex].name),
                  style: TextStyle(color: op.muted),
                ),
              ],
            ),
            style: t.labelMedium!.copyWith(
              color: op.ink,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: OPSpace.sm),
          Wrap(
            spacing: OPSpace.sm,
            runSpacing: OPSpace.sm,
            children: [
              for (var i = 0; i < p.colours.length; i++)
                _Swatch(
                  colour: p.colours[i].color,
                  name: colourName(l, p.colours[i].name),
                  selected: i == colourIndex,
                  onTap: () => onColour(i),
                ),
            ],
          ),
        ],
        if (p.sizes.isNotEmpty) ...[
          const SizedBox(height: OPSpace.xl),
          Text(
            l.productSize,
            style: t.labelMedium!.copyWith(
              color: op.ink,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: OPSpace.sm),
          Wrap(
            spacing: OPSpace.sm,
            runSpacing: OPSpace.sm,
            children: [
              for (final s in p.sizes)
                OPChip(
                  label: s,
                  dense: true,
                  selected: s == size,
                  semanticLabel: l.productSizeOption(s),
                  onTap: () => onSize(s),
                ),
            ],
          ),
          const SizedBox(height: OPSpace.sm),
          Text(l.productConfirmSize, style: t.bodySmall),
        ],
        if (showActions) ...[
          const SizedBox(height: OPSpace.xl),
          OPButton(
            label: l.commonBuyOn(p.store.label),
            trailingIcon: OPIcons.external,
            expand: true,
            onPressed: () => buyFrom(context, p.bestOffer, product: p),
          ),
          TryOnGate(
            product: p,
            child: Padding(
              padding: const EdgeInsets.only(top: OPSpace.md),
              child: OPButton(
                label: l.productTryOnModel,
                icon: OPIcons.outfit,
                variant: OPButtonVariant.secondary,
                expand: true,
                onPressed: () => context.go(Routes.outfitWith(p.id)),
              ),
            ),
          ),
          const SizedBox(height: OPSpace.md),
          Row(
            children: [
              SaveButton(product: p, filled: true),
              const SizedBox(width: OPSpace.xs),
              Text(l.commonSave, style: t.labelMedium!.copyWith(color: op.ink)),
              const Spacer(),
              OPIconButton(
                icon: OPIcons.share,
                tooltip: l.productCopyLink,
                onPressed: () => copyProductLink(context, p),
              ),
            ],
          ),
        ],
        const SizedBox(height: OPSpace.lg),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(OPIcons.truck, size: 18, color: op.muted),
            const SizedBox(width: OPSpace.sm),
            Expanded(child: Text(l.productDeliveryNote, style: t.bodySmall)),
          ],
        ),
      ],
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.colour,
    required this.name,
    required this.selected,
    required this.onTap,
  });

  final Color colour;
  final String name;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    return Semantics(
      button: true,
      selected: selected,
      label: name,
      excludeSemantics: true,
      child: Tooltip(
        message: name,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: AnimatedContainer(
            duration: OPMotion.medium,
            curve: OPMotion.enter,
            width: OPSize.buttonMin,
            height: OPSize.buttonMin,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? op.primary : Colors.transparent,
                width: 2,
              ),
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colour,
                shape: BoxShape.circle,
                border: Border.all(color: op.border),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Store comparison
// ---------------------------------------------------------------------------

/// Every store's price side by side, cheapest first. Stores that don't sell
/// the product are listed too, so the comparison is complete.
class StoreComparison extends StatelessWidget {
  const StoreComparison({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    final l = context.l10n;
    final p = product;

    // In-stock offers first, each group cheapest first.
    final offers = [...p.offers]
      ..sort((a, b) {
        if (a.inStock != b.inStock) return a.inStock ? -1 : 1;
        return a.price.compareTo(b.price);
      });
    final missing = Store.shown.where((s) => p.offerFrom(s) == null);
    // The saving compares stores you can actually buy from.
    final buyable = offers.where((o) => o.inStock).toList();
    final dearest = buyable.isEmpty ? offers.last : buyable.last;
    final saving = dearest.price - p.price;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          eyebrow: l.productComparePrices,
          title: p.onMultipleStores
              ? l.productSamePiecePrices(offers.length)
              : l.productWhereToBuy,
          subtitle: saving > 0
              ? l.productSavingNote(
                  p.store.label,
                  OPFormat.price(saving),
                  dearest.store.label,
                )
              : l.productPricesNote,
        ),
        const SizedBox(height: OPSpace.xl),
        DecoratedBox(
          decoration: BoxDecoration(
            color: op.card,
            borderRadius: OPRadius.cardAll,
            border: Border.all(color: op.border),
          ),
          child: Column(
            children: [
              for (var i = 0; i < offers.length; i++) ...[
                if (i > 0) const Divider(),
                _OfferRow(
                  product: product,
                  offer: offers[i],
                  cheapest: i == 0 && offers.length > 1 && offers[0].inStock,
                ),
              ],
              for (final store in missing) ...[
                const Divider(),
                _MissingRow(store: store),
              ],
            ],
          ),
        ),
        // The same thing on AliExpress, through OnePress's affiliate link.
        const SizedBox(height: OPSpace.lg),
        AliExpressSearchCard(query: amazonQueryFor(p.title)),
        // The East Africa shop has no Amazon products of its own, so it
        // offers a way to look for the same thing on Amazon.com.
        if (currentMarket == Market.eastAfrica) ...[
          const SizedBox(height: OPSpace.lg),
          AmazonSearchCard(query: amazonQueryFor(p.title)),
        ],
      ],
    );
  }
}

class _OfferRow extends StatelessWidget {
  const _OfferRow({
    required this.product,
    required this.offer,
    required this.cheapest,
  });

  final Product product;
  final StoreOffer offer;
  final bool cheapest;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    final t = context.text;
    final narrow = context.isMobile;

    final name = Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: cheapest ? op.tint : op.background,
            shape: BoxShape.circle,
          ),
          child: Icon(
            OPIcons.store,
            size: 20,
            color: cheapest ? op.primary : op.muted,
          ),
        ),
        const SizedBox(width: OPSpace.md),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(offer.store.label, style: t.titleSmall),
              if (offer.updatedAt != null) ...[
                const SizedBox(height: 2),
                PriceUpdatedText(updatedAt: offer.updatedAt),
              ],
              if (!offer.inStock) ...[
                const SizedBox(height: 4),
                OPBadge(label: context.l10n.productOutOfStock),
              ],
              if (cheapest) ...[
                const SizedBox(height: 4),
                OPBadge(
                  label: context.l10n.productCheapest,
                  tone: OPBadgeTone.tint,
                ),
              ],
            ],
          ),
        ),
      ],
    );

    final price = PriceText(
      price: offer.price,
      originalPrice: offer.originalPrice,
      color: cheapest ? op.primary : null,
    );

    final visit = OPButton(
      label: context.l10n.productVisitStore,
      semanticLabel: context.l10n.commonBuyOnFor(
        offer.store.label,
        OPFormat.price(offer.price),
      ),
      trailingIcon: OPIcons.external,
      variant: cheapest ? OPButtonVariant.primary : OPButtonVariant.secondary,
      compact: true,
      onPressed: () => buyFrom(context, offer, product: product),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: OPSpace.lg,
        vertical: OPSpace.md,
      ),
      child: narrow
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(child: name),
                    const SizedBox(width: OPSpace.sm),
                    Flexible(child: price),
                  ],
                ),
                const SizedBox(height: OPSpace.md),
                visit,
              ],
            )
          : Row(
              children: [
                Expanded(flex: 5, child: name),
                Expanded(flex: 4, child: price),
                visit,
              ],
            ),
    );
  }
}

class _MissingRow extends StatelessWidget {
  const _MissingRow({required this.store});

  final Store store;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    final t = context.text;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: OPSpace.lg,
        vertical: OPSpace.lg,
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: op.background,
              shape: BoxShape.circle,
            ),
            child: Icon(OPIcons.store, size: 20, color: op.inputBorder),
          ),
          const SizedBox(width: OPSpace.md),
          Expanded(
            child: Text(
              store.label,
              style: t.titleSmall!.copyWith(color: op.muted),
            ),
          ),
          Text(context.l10n.productNotSoldHere, style: t.bodySmall),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Details / Reviews / Specs
// ---------------------------------------------------------------------------

class ProductTabs extends StatelessWidget {
  const ProductTabs({
    super.key,
    required this.product,
    required this.index,
    required this.onChanged,
  });

  final Product product;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final Widget body = switch (index) {
      1 => _Reviews(product: product),
      2 => _Specs(product: product),
      _ => _Details(product: product),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: UnderlineTabs(
            tabs: [
              context.l10n.productTabDetails,
              context.l10n.productTabReviews,
              context.l10n.productTabSpecs,
            ],
            selectedIndex: index,
            onChanged: onChanged,
          ),
        ),
        const SizedBox(height: OPSpace.xl),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: AnimatedSwitcher(
            duration: OPMotion.medium,
            switchInCurve: OPMotion.enter,
            switchOutCurve: OPMotion.exit,
            layoutBuilder: (current, previous) => Stack(
              alignment: AlignmentDirectional.topStart,
              children: [...previous, ?current],
            ),
            child: KeyedSubtree(key: ValueKey(index), child: body),
          ),
        ),
      ],
    );
  }
}

class _Details extends StatelessWidget {
  const _Details({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    final t = context.text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(product.description, style: t.bodyLarge),
        if (product.highlights.isNotEmpty) ...[
          const SizedBox(height: OPSpace.xl),
          for (final h in product.highlights)
            Padding(
              padding: const EdgeInsets.only(bottom: OPSpace.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: op.tint,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(OPIcons.check, size: 14, color: op.primary),
                  ),
                  const SizedBox(width: OPSpace.md),
                  Expanded(child: Text(h, style: t.bodyMedium)),
                ],
              ),
            ),
        ],
      ],
    );
  }
}

class _Specs extends StatelessWidget {
  const _Specs({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final t = context.text;
    final op = context.op;
    final l = context.l10n;
    final rows = <(String, String)>[
      (l.productSpecBrand, product.brand),
      (
        l.productSpecCategory,
        '${product.category.labelOf(context)} › '
            '${product.subcategory.labelOf(context)}',
      ),
      for (final e in product.specs.entries) (e.key, e.value),
      (
        l.productSpecSoldAt,
        product.offers.map((o) => o.store.label).join(l.outfitListSeparator),
      ),
    ];
    return Column(
      children: [
        for (var i = 0; i < rows.length; i++) ...[
          if (i > 0) const Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: OPSpace.md),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: context.isMobile ? 110 : 180,
                  child: Text(
                    rows[i].$1,
                    style: t.bodyMedium!.copyWith(color: op.muted),
                  ),
                ),
                Expanded(child: Text(rows[i].$2, style: t.bodyMedium)),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// The rating summary. Reviews are written on the stores' own sites, so we
/// show the combined score and link to each store's reviews rather than
/// quoting reviews ourselves.
class _Reviews extends StatelessWidget {
  const _Reviews({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    final t = context.text;

    final summary = Row(
      children: [
        Text(
          product.rating.toStringAsFixed(1),
          style: t.displaySmall!.copyWith(fontSize: OPFontSize.display),
        ),
        const SizedBox(width: OPSpace.lg),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RatingStars(rating: product.rating, size: 18, showScore: false),
            const SizedBox(height: OPSpace.xs),
            Text(
              context.l10n.productReviewsAcrossStores(product.reviewCount),
              style: t.bodySmall,
            ),
          ],
        ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        summary,
        const SizedBox(height: OPSpace.xl),
        Text(
          context.l10n.productReviewsNote,
          style: t.bodyMedium!.copyWith(color: op.muted),
        ),
        const SizedBox(height: OPSpace.lg),
        Wrap(
          spacing: OPSpace.sm,
          runSpacing: OPSpace.sm,
          children: [
            for (final offer in product.offers)
              OPButton(
                label: context.l10n.productReviewsOn(offer.store.label),
                variant: OPButtonVariant.secondary,
                trailingIcon: OPIcons.external,
                compact: true,
                onPressed: () =>
                    openStoreLink(context, offer, product: product),
              ),
          ],
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Related products
// ---------------------------------------------------------------------------

class RelatedProducts extends StatelessWidget {
  const RelatedProducts({
    super.key,
    required this.product,
    required this.items,
  });

  final Product product;
  final List<Product> items;

  @override
  Widget build(BuildContext context) {
    final columns = context.isMobile ? 2 : (context.isTablet ? 3 : 4);
    final shown = items.take(columns == 3 ? 3 : 4).toList();
    final similar = items
        .where((p) => p.subcategory == product.subcategory)
        .take(2)
        .map((p) => p.id);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          eyebrow: product.isGarment
              ? context.l10n.productStyleIt
              : context.l10n.productMoreLikeThis,
          title: product.isGarment
              ? context.l10n.productCompleteTheLook
              : context.l10n.productYouMightLike,
          actionLabel: similar.isNotEmpty ? context.l10n.commonCompare : null,
          onAction: similar.isEmpty
              ? null
              : () => context.push(Routes.compareIds([product.id, ...similar])),
        ),
        const SizedBox(height: OPSpace.xl),
        LayoutBuilder(
          builder: (context, constraints) {
            const gap = OPSpace.lg;
            final w = (constraints.maxWidth - gap * (columns - 1)) / columns;
            return Wrap(
              spacing: gap,
              runSpacing: OPSpace.xl,
              children: [
                for (final p in shown)
                  SizedBox(
                    width: w,
                    child: ProductCard(
                      product: p,
                      onTap: () => openProduct(context, p),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Mobile sticky bar
// ---------------------------------------------------------------------------

/// Pinned to the bottom on phones: best price, "Try on" for wearable
/// pieces, and Buy.
class StickyBuyBar extends StatelessWidget {
  const StickyBuyBar({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    final t = context.text;
    final l = context.l10n;
    final p = product;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: op.card,
        border: Border(top: BorderSide(color: op.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            OPSpace.gutterMobile,
            OPSpace.md,
            OPSpace.gutterMobile,
            OPSpace.md,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    PriceText(price: p.price, size: PriceSize.medium),
                    Text(
                      l.productAtStore(p.store.label),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.bodySmall,
                    ),
                  ],
                ),
              ),
              TryOnGate(
                product: p,
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(end: OPSpace.sm),
                  child: OPButton(
                    label: l.commonTryOn,
                    semanticLabel: l.productTryOnModel,
                    variant: OPButtonVariant.secondary,
                    compact: true,
                    onPressed: () => context.go(Routes.outfitWith(p.id)),
                  ),
                ),
              ),
              OPButton(
                label: l.productBuy,
                semanticLabel: l.commonBuyOn(p.store.label),
                trailingIcon: OPIcons.external,
                compact: true,
                onPressed: () => buyFrom(context, p.bestOffer, product: p),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Loading
// ---------------------------------------------------------------------------

class ProductSkeleton extends StatelessWidget {
  const ProductSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final twoColumns = context.screenWidth >= 900;
    final image = AspectRatio(
      aspectRatio: 1,
      child: SkeletonBox(radius: OPRadius.panel, height: double.infinity),
    );
    const info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SkeletonBox(width: 80, height: 12),
        SizedBox(height: OPSpace.md),
        SkeletonBox(width: 280, height: 30),
        SizedBox(height: OPSpace.md),
        SkeletonBox(width: 140),
        SizedBox(height: OPSpace.xl),
        SkeletonBox(width: 120, height: 26),
        SizedBox(height: OPSpace.xl),
        SkeletonBox(height: 52, radius: 26),
      ],
    );
    return SingleChildScrollView(
      child: PageContainer(
        padding: const EdgeInsets.symmetric(vertical: OPSpace.xl),
        child: Shimmer(
          child: twoColumns
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 6, child: image),
                    const SizedBox(width: OPSpace.xxxl),
                    const Expanded(flex: 5, child: info),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    image,
                    const SizedBox(height: OPSpace.xl),
                    info,
                  ],
                ),
        ),
      ),
    );
  }
}
