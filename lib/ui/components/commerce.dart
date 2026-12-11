import 'package:flutter/material.dart';

import '../../app/motion.dart';
import '../../app/theme.dart';
import '../../app/tokens.dart';
import '../../l10n/l10n.dart';
import 'op_icons.dart';

/// Small pill naming the store a product comes from ("Amazon.com.tr").
class StoreBadge extends StatelessWidget {
  const StoreBadge({super.key, required this.store, this.highlight = false});

  final String store;

  /// Coral tint, e.g. for the cheapest store.
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    return Semantics(
      label: context.l10n.commonFromStore(store),
      excludeSemantics: true,
      child: Container(
        height: 24,
        padding: const EdgeInsets.symmetric(horizontal: 9),
        decoration: ShapeDecoration(
          color: highlight ? op.tint : op.background,
          shape: StadiumBorder(
            side: BorderSide(color: highlight ? op.tint : op.border),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              OPIcons.store,
              size: 13,
              color: highlight ? op.primary : op.muted,
            ),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                store,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.labelMedium!.copyWith(
                  fontSize: OPFontSize.caption,
                  fontWeight: FontWeight.w600,
                  color: highlight ? op.primary : op.ink,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum PriceSize { small, medium, large }

/// Dollar price, with the old price struck through and the saving when on sale.
class PriceText extends StatelessWidget {
  const PriceText({
    super.key,
    required this.price,
    this.originalPrice,
    this.size = PriceSize.medium,
    this.color,
  });

  final double price;
  final double? originalPrice;
  final PriceSize size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    final t = context.text;
    const tabular = [FontFeature.tabularFigures()];

    final main = switch (size) {
      PriceSize.small => t.titleSmall!,
      PriceSize.medium => t.titleMedium!,
      PriceSize.large => t.titleLarge!.copyWith(
        fontSize: OPFontSize.panelTitle,
        letterSpacing: -0.5,
      ),
    }.copyWith(color: color ?? op.ink, fontFeatures: tabular);
    final minor = (size == PriceSize.large ? t.bodyMedium! : t.bodySmall!)
        .copyWith(fontFeatures: tabular);

    final onSale = originalPrice != null && originalPrice! > price;
    final pct = onSale
        ? ((originalPrice! - price) / originalPrice! * 100).round()
        : 0;

    return Semantics(
      label: onSale
          ? context.l10n.commonPriceOnSaleLabel(
              OPFormat.price(price),
              OPFormat.price(originalPrice!),
              pct,
            )
          : context.l10n.commonPriceLabel(OPFormat.price(price)),
      excludeSemantics: true,
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: OPFormat.price(price), style: main),
            if (onSale) ...[
              const TextSpan(text: '  '),
              TextSpan(
                text: OPFormat.price(originalPrice!),
                style: minor.copyWith(
                  color: op.muted,
                  decoration: TextDecoration.lineThrough,
                  decorationColor: op.muted,
                ),
              ),
              const TextSpan(text: '  '),
              TextSpan(
                text: context.l10n.commonPercentOff(pct),
                style: minor.copyWith(
                  color: op.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Five stars in amber, plus the score and review count.
class RatingStars extends StatelessWidget {
  const RatingStars({
    super.key,
    required this.rating,
    this.count,
    this.size = 15,
    this.showScore = true,
  });

  final double rating;
  final int? count;
  final double size;
  final bool showScore;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    final l = context.l10n;
    final score = rating.toStringAsFixed(1);
    final countText = count == null ? '' : ' (${_compact(l, count!)})';

    return Semantics(
      label: count == null
          ? l.commonRatedOutOf5(score)
          : l.commonRatedOutOf5WithReviews(score, count!),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 5; i++)
            Icon(
              rating >= i + 0.75
                  ? OPIcons.star
                  : rating >= i + 0.25
                  ? OPIcons.starHalf
                  : OPIcons.starEmpty,
              size: size,
              color: op.star,
            ),
          if (showScore) ...[
            const SizedBox(width: 6),
            Text(
              '$score$countText',
              style: context.text.bodySmall!.copyWith(fontSize: size * 0.85),
            ),
          ],
        ],
      ),
    );
  }

  static String _compact(AppLocalizations l, int n) {
    if (n >= 1000) {
      final k = n / 1000;
      return l.commonThousands(k.toStringAsFixed(k >= 10 ? 0 : 1));
    }
    return '$n';
  }
}

enum OPBadgeTone { charcoal, coral, tint, outline }

/// Small pill label: "Price dropped", "-20%", "New".
class OPBadge extends StatelessWidget {
  const OPBadge({
    super.key,
    required this.label,
    this.tone = OPBadgeTone.charcoal,
    this.icon,
  });

  final String label;
  final OPBadgeTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    final (bg, fg, border) = switch (tone) {
      OPBadgeTone.charcoal => (op.charcoal, op.onCharcoal, op.charcoal),
      OPBadgeTone.coral => (op.primary, op.onPrimary, op.primary),
      OPBadgeTone.tint => (op.tint, op.primary, op.tint),
      OPBadgeTone.outline => (op.card, op.ink, op.border),
    };

    return Container(
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: 9),
      decoration: ShapeDecoration(
        color: bg,
        shape: StadiumBorder(side: BorderSide(color: border)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: fg),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.labelMedium!.copyWith(
                fontSize: OPFontSize.caption,
                fontWeight: FontWeight.w600,
                color: fg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Coral circle with a tick that springs in when [visible].
/// Decorative: the parent carries the selected state for screen readers.
class SelectedTick extends StatelessWidget {
  const SelectedTick({super.key, required this.visible, this.size = 24});

  final bool visible;
  final double size;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    final reduced = OPMotion.reduced(context);
    return ExcludeSemantics(
      child: AnimatedOpacity(
        opacity: visible ? 1 : 0,
        duration: OPMotion.fast,
        child: AnimatedScale(
          scale: visible || reduced ? 1 : 0.4,
          duration: reduced ? Duration.zero : OPMotion.springDuration,
          curve: OPMotion.spring,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: op.primary,
              shape: BoxShape.circle,
              border: Border.all(color: op.card, width: 2),
            ),
            child: Icon(OPIcons.check, size: size * 0.6, color: op.onPrimary),
          ),
        ),
      ),
    );
  }
}

/// "Updated 3 Dec, 14:05": when a store's price was last checked, in the
/// shopper's language. Shows nothing when the time isn't known.
class PriceUpdatedText extends StatelessWidget {
  const PriceUpdatedText({super.key, required this.updatedAt});

  final DateTime? updatedAt;

  /// [at] as a short date and time in the app's language.
  static String format(BuildContext context, DateTime at) {
    final m = MaterialLocalizations.of(context);
    final local = at.toLocal();
    final time = m.formatTimeOfDay(
      TimeOfDay.fromDateTime(local),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
    return '${m.formatShortMonthDay(local)}, $time';
  }

  @override
  Widget build(BuildContext context) {
    final at = updatedAt;
    if (at == null) return const SizedBox.shrink();
    return Text(
      context.l10n.productPriceUpdated(format(context, at)),
      style: context.text.bodySmall!.copyWith(color: context.op.muted),
    );
  }
}
