import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/links.dart';
import '../../app/router.dart';
import '../../app/theme.dart';
import '../../app/tokens.dart';
import '../../data/models/product.dart';
import '../../data/models/store.dart';
import '../../data/providers.dart';
import '../../l10n/l10n.dart';
import '../../l10n/labels.dart';
import '../../ui/art/product_photo.dart';
import '../../ui/model/try_on_gate.dart';
import '../../ui/components/components.dart';

/// Two or three products side by side: every store's price, rating, colours,
/// sizes and specs, with the best value in each row highlighted.
class CompareScreen extends ConsumerWidget {
  const CompareScreen({super.key, required this.productIds});

  /// Up to three product ids (from `?ids=`).
  final List<String> productIds;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(productsProvider);
    final mobile = context.isMobile;

    final Widget body = switch (all) {
      AsyncData(:final value) => _body(context, _pick(value)),
      AsyncError() => EmptyState(
        icon: OPIcons.info,
        title: context.l10n.compareLoadErrorTitle,
        message: context.l10n.compareLoadErrorMessage,
        actionLabel: context.l10n.commonTryAgain,
        onAction: () => ref.invalidate(fetchedProductsProvider),
      ),
      _ => const Center(child: CircularProgressIndicator()),
    };

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            if (mobile)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  OPSpace.sm,
                  OPSpace.xs,
                  OPSpace.sm,
                  0,
                ),
                child: Row(
                  children: [
                    OPIconButton(
                      icon: OPIcons.back,
                      tooltip: context.l10n.commonBack,
                      onPressed: () => context.canPop()
                          ? context.pop()
                          : context.go(Routes.search),
                    ),
                  ],
                ),
              )
            else
              const SiteHeader(),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }

  /// The requested products, in order, unknown and repeated ids dropped.
  List<Product> _pick(List<Product> all) {
    final byId = {for (final p in all) p.id: p};
    return [for (final id in productIds.toSet()) ?byId[id]].take(3).toList();
  }

  Widget _body(BuildContext context, List<Product> products) {
    final mobile = context.isMobile;
    final t = context.text;
    final op = context.op;
    final l = context.l10n;

    if (products.length < 2) {
      return Padding(
        padding: EdgeInsets.all(context.gutter),
        child: EmptyState(
          icon: OPIcons.compare,
          title: l.comparePickTitle,
          message: l.comparePickMessage,
          actionLabel: l.compareGoToSearch,
          onAction: () => context.go(Routes.search),
        ),
      );
    }

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: PageContainer(
            padding: EdgeInsets.symmetric(
              vertical: mobile ? OPSpace.lg : OPSpace.xxl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Eyebrow(l.commonCompare),
                const SizedBox(height: OPSpace.sm),
                Semantics(
                  header: true,
                  child: Text(
                    l.compareSideBySide,
                    style: context.sectionTitleStyle,
                  ),
                ),
                const SizedBox(height: OPSpace.sm),
                Text(
                  l.compareIntro,
                  style: t.bodyMedium!.copyWith(color: op.muted),
                ),
                if (!CompareTable.sameKind(products)) ...[
                  const SizedBox(height: OPSpace.md),
                  _DifferentKindsNote(message: l.compareDifferentTypesNote),
                ],
                const SizedBox(height: OPSpace.xl),
                CompareTable(products: products),
              ],
            ),
          ),
        ),
        if (!mobile) const SliverToBoxAdapter(child: SiteFooter()),
      ],
    );
  }
}

/// The comparison grid. Scrolls sideways when the screen is too narrow.
class CompareTable extends StatelessWidget {
  const CompareTable({super.key, required this.products});

  final List<Product> products;

  /// True when every product is the same kind of thing (all jeans, all
  /// watches...), so their prices can be compared directly. Women's and
  /// men's jeans count as the same kind.
  static bool sameKind(List<Product> products) =>
      products.map((p) => p.subcategory.slug).toSet().length <= 1;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    final t = context.text;
    final mobile = context.isMobile;
    final l = context.l10n;
    final ps = products;

    // Best values across the compared products. A dress and a watch have no
    // "lowest price" between them, so only crown one for the same kind.
    final lowest = sameKind(ps)
        ? ps.map((p) => p.price).reduce((a, b) => a < b ? a : b)
        : null;
    final topRating = ps.map((p) => p.rating).reduce((a, b) => a > b ? a : b);
    final specKeys = <String>{for (final p in ps) ...p.specs.keys};

    Widget value(String text, {bool best = false}) => Text(
      text,
      style: t.bodyMedium!.copyWith(
        color: best ? op.primary : op.ink,
        fontWeight: best ? FontWeight.w600 : null,
      ),
    );
    Widget dash() => Text('—', style: t.bodyMedium!.copyWith(color: op.muted));

    final rows = <(String, Widget Function(Product))>[
      (
        l.compareRowBestPrice,
        (p) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PriceText(
              price: p.price,
              originalPrice: p.originalPrice,
              color: p.price == lowest ? op.primary : null,
            ),
            if (lowest != null) ...[
              const SizedBox(height: 4),
              if (p.price == lowest)
                OPBadge(label: l.compareLowestPrice, tone: OPBadgeTone.tint)
              else
                Text(
                  // "+" inside the isolate too, so it stays before the ₺.
                  OPFormat.price(p.price - lowest).replaceFirst(
                    OPFormat.currencySymbol,
                    '+${OPFormat.currencySymbol}',
                  ),
                  style: t.bodySmall,
                ),
            ],
          ],
        ),
      ),
      for (final store in Store.values)
        (
          store.label,
          (p) {
            final offer = p.offerFrom(store);
            if (offer == null) return dash();
            return value(
              OPFormat.price(offer.price),
              best: p.onMultipleStores && offer == p.bestOffer,
            );
          },
        ),
      (
        l.compareRowRating,
        (p) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RatingStars(rating: p.rating, showScore: false, size: 14),
            const SizedBox(height: 2),
            value(
              l.compareRatingReviews(
                p.rating.toStringAsFixed(1),
                p.reviewCount,
              ),
              best: p.rating == topRating,
            ),
          ],
        ),
      ),
      (
        l.compareRowCategory,
        (p) => value(
          '${p.category.labelOf(context)} › '
          '${p.subcategory.labelOf(context)}',
        ),
      ),
      (
        l.compareRowColours,
        (p) => p.colours.isEmpty
            ? dash()
            : Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final c in p.colours)
                    Tooltip(
                      message: colourName(l, c.name),
                      child: Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          color: c.color,
                          shape: BoxShape.circle,
                          border: Border.all(color: op.border),
                        ),
                      ),
                    ),
                ],
              ),
      ),
      (
        l.compareRowSizes,
        (p) => p.sizes.isEmpty
            ? dash()
            : value(p.sizes.join(l.outfitListSeparator)),
      ),
      for (final key in specKeys)
        (key, (p) => p.specs[key] == null ? dash() : value(p.specs[key]!)),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final labelW = mobile ? 92.0 : 160.0;
        final slots = ps.length < 3 ? ps.length + 1 : ps.length;
        final colW = ((constraints.maxWidth - labelW) / slots).clamp(
          mobile ? 150.0 : 200.0,
          320.0,
        );
        final width = labelW + colW * slots;

        Widget line(String label, List<Widget> cells, {bool header = false}) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: labelW,
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(end: OPSpace.md),
                  child: Text(
                    label,
                    style: t.labelMedium!.copyWith(color: op.muted),
                  ),
                ),
              ),
              for (final c in cells)
                SizedBox(
                  width: colW,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(end: OPSpace.lg),
                    child: c,
                  ),
                ),
            ],
          );
        }

        final table = SizedBox(
          width: width,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              line('', [
                for (final p in ps) _ProductHead(product: p, all: ps),
                if (ps.length < 3) const _AddSlot(),
              ]),
              const SizedBox(height: OPSpace.lg),
              for (final (label, cell) in rows) ...[
                const Divider(),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: OPSpace.md),
                  child: line(label, [for (final p in ps) cell(p)]),
                ),
              ],
              const Divider(),
              const SizedBox(height: OPSpace.lg),
              line('', [
                for (final p in ps)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      OPButton(
                        label: l.commonBuyOn(p.store.label),
                        semanticLabel: l.compareBuyTitleOnFor(
                          p.title,
                          p.store.label,
                          OPFormat.price(p.price),
                        ),
                        compact: true,
                        variant: p.price == lowest
                            ? OPButtonVariant.primary
                            : OPButtonVariant.secondary,
                        onPressed: () => openStoreLink(
                          context,
                          p.bestOffer,
                          product: p,
                          source: 'compare',
                        ),
                      ),
                      TryOnGate(
                        product: p,
                        child: Padding(
                          padding: const EdgeInsets.only(top: OPSpace.sm),
                          child: OPButton(
                            label: l.commonTryOn,
                            semanticLabel: l.compareTryTitleOnModel(p.title),
                            icon: OPIcons.outfit,
                            variant: OPButtonVariant.ghost,
                            compact: true,
                            onPressed: () =>
                                context.go(Routes.outfitWith(p.id)),
                          ),
                        ),
                      ),
                    ],
                  ),
              ]),
            ],
          ),
        );

        if (width <= constraints.maxWidth) return table;
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: table,
        );
      },
    );
  }
}

class _ProductHead extends StatelessWidget {
  const _ProductHead({required this.product, required this.all});

  final Product product;
  final List<Product> all;

  @override
  Widget build(BuildContext context) {
    final t = context.text;
    final p = product;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: InkWell(
                onTap: () => openProduct(context, p),
                borderRadius: OPRadius.cardAll,
                child: ProductPhoto(product: p, radius: OPRadius.card),
              ),
            ),
            PositionedDirectional(
              top: OPSpace.xs,
              end: OPSpace.xs,
              child: OPIconButton(
                icon: OPIcons.close,
                tooltip: context.l10n.commonRemoveItem(p.title),
                filled: true,
                size: 36,
                onPressed: () => context.replace(
                  Routes.compareIds([
                    for (final o in all)
                      if (o.id != p.id) o.id,
                  ]),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: OPSpace.md),
        Text(
          p.brand.toUpperCase(),
          style: t.labelSmall!.copyWith(fontSize: OPFontSize.micro),
        ),
        const SizedBox(height: 2),
        Text(
          p.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: t.titleSmall,
        ),
      ],
    );
  }
}

/// Empty column inviting a third product.
class _AddSlot extends StatelessWidget {
  const _AddSlot();

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    return AspectRatio(
      aspectRatio: 1,
      child: Semantics(
        button: true,
        label: context.l10n.compareAddProductHint,
        excludeSemantics: true,
        child: InkWell(
          onTap: () => context.go(Routes.search),
          borderRadius: OPRadius.cardAll,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: OPRadius.cardAll,
              border: Border.all(color: op.inputBorder),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(OPIcons.add, color: op.muted),
                const SizedBox(height: OPSpace.sm),
                Text(
                  context.l10n.compareAddProduct,
                  textAlign: TextAlign.center,
                  style: context.text.labelMedium!.copyWith(color: op.muted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Shown when the compared products are different kinds of things.
class _DifferentKindsNote extends StatelessWidget {
  const _DifferentKindsNote({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    return Semantics(
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: op.tint,
          borderRadius: OPRadius.mediumAll,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: OPSpace.lg,
            vertical: OPSpace.md,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: OPSpace.md,
            children: [
              ExcludeSemantics(
                child: Icon(
                  OPIcons.info,
                  size: OPSize.iconSmall,
                  color: op.ink,
                ),
              ),
              Expanded(
                child: Text(
                  message,
                  style: context.text.bodyMedium!.copyWith(color: op.ink),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
