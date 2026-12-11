import 'package:flutter/material.dart';

import '../../app/motion.dart';
import '../../app/theme.dart';
import '../../app/tokens.dart';
import '../../l10n/l10n.dart';
import '../../data/models/product.dart';
import '../art/product_photo.dart';
import 'commerce.dart';
import 'op_icons.dart';

/// Product tile: photo (or drawn art), brand, title, cheapest lira price and
/// the store it comes from. Lifts on hover and scales on press when [onTap]
/// is set.
class ProductCard extends StatefulWidget {
  const ProductCard({super.key, required this.product, this.onTap, this.rank});

  final Product product;
  final VoidCallback? onTap;

  /// Position in a best-seller list. Shows a "#1" badge when set.
  final int? rank;

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final onTap = widget.onTap;
    final zoom = _hovered && !OPMotion.reduced(context) ? 1.06 : 1.0;
    final t = context.text;
    final l = context.l10n;
    final shape = BorderRadius.circular(OPRadius.card);

    final art = Stack(
      children: [
        AspectRatio(
          aspectRatio: 1,
          child: ClipRRect(
            borderRadius: shape,
            child: AnimatedScale(
              scale: zoom,
              duration: OPMotion.slow,
              curve: OPMotion.enter,
              child: ProductPhoto(product: product, radius: OPRadius.card),
            ),
          ),
        ),
        if (product.priceDropped || product.originalPrice != null)
          PositionedDirectional(
            top: OPSpace.sm,
            start: OPSpace.sm,
            child: product.priceDropped
                ? OPBadge(label: l.commonPriceDropped, icon: OPIcons.priceDrop)
                : OPBadge(label: l.commonSale, tone: OPBadgeTone.coral),
          ),
        if (widget.rank != null)
          PositionedDirectional(
            top: OPSpace.sm,
            end: OPSpace.sm,
            child: Semantics(
              label: l.commonBestSellerNumber(widget.rank!),
              excludeSemantics: true,
              child: OPBadge(label: '#${widget.rank}'),
            ),
          ),
      ],
    );

    Widget card = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        HoverLift(
          borderRadius: shape,
          onHoverChanged: (h) => setState(() => _hovered = h),
          child: art,
        ),
        const SizedBox(height: 10),
        Text(
          product.brand.toUpperCase(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: t.labelSmall!.copyWith(fontSize: OPFontSize.micro),
        ),
        const SizedBox(height: 2),
        Text(
          product.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: t.bodyMedium!.copyWith(
            fontWeight: FontWeight.w500,
            height: 1.3,
          ),
        ),
        const SizedBox(height: 6),
        PriceText(
          price: product.price,
          originalPrice: product.originalPrice,
          size: PriceSize.small,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            StoreBadge(
              store: product.store.label,
              highlight: product.onMultipleStores,
            ),
            if (product.onMultipleStores)
              OPBadge(
                label: l.commonStoreCount(product.offers.length),
                tone: OPBadgeTone.outline,
              ),
          ],
        ),
      ],
    );

    if (onTap != null) {
      card = PressScale(
        scale: 0.985,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: shape,
            hoverColor: Colors.transparent,
            child: card,
          ),
        ),
      );
    }

    return Semantics(
      button: onTap != null,
      label: product.priceDropped
          ? l.commonProductCardLabelDropped(
              product.fullName,
              OPFormat.price(product.price),
              product.store.label,
            )
          : l.commonProductCardLabel(
              product.fullName,
              OPFormat.price(product.price),
              product.store.label,
            ),
      excludeSemantics: true,
      child: card,
    );
  }
}
