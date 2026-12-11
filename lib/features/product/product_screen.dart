import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/links.dart';
import '../../app/motion.dart';
import '../../app/router.dart';
import '../../app/theme.dart';
import '../../app/tokens.dart';
import '../../data/models/product.dart';
import '../../data/providers.dart';
import '../../data/saved.dart';
import '../../l10n/l10n.dart';
import '../../l10n/labels.dart';
import '../../services/product_service.dart';
import '../../ui/components/components.dart';
import 'product_sections.dart';

/// Wide screens show the gallery and the buy box side by side.
const double _twoColumnBreakpoint = 900;

/// The product page: gallery, cheapest lira price, every store's price side
/// by side, "Try it on the model", details / reviews / specs and related
/// products. On phones the price and Buy button stay pinned to the bottom.
class ProductScreen extends ConsumerWidget {
  const ProductScreen({super.key, required this.productId});

  final String productId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final product = ref.watch(productProvider(productId));
    final mobile = context.isMobile;

    final Widget content = switch (product) {
      AsyncData(value: final p?) => _ProductView(
        key: ValueKey(p.id),
        product: p,
      ),
      AsyncData() => const _NotFound(),
      // Riverpod retries a failed read by itself; show the error meanwhile.
      _ when product.hasError && !product.hasValue => _LoadError(
        onRetry: () => ref.invalidate(productProvider(productId)),
      ),
      _ => const ProductSkeleton(),
    };

    return Scaffold(
      bottomNavigationBar: mobile && product.value != null
          ? StickyBuyBar(product: product.value!)
          : null,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            if (mobile)
              _MobileTopBar(product: product.value)
            else
              const SiteHeader(),
            Expanded(child: content),
          ],
        ),
      ),
    );
  }
}

/// Back, share and save, for phones (which have no site header here).
class _MobileTopBar extends ConsumerWidget {
  const _MobileTopBar({required this.product});

  final Product? product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = product;
    return Padding(
      padding: const EdgeInsets.fromLTRB(OPSpace.sm, OPSpace.xs, OPSpace.sm, 0),
      child: Row(
        children: [
          OPIconButton(
            icon: OPIcons.back,
            tooltip: context.l10n.commonBack,
            onPressed: () => goBack(context),
          ),
          const Spacer(),
          if (p != null) ...[
            OPIconButton(
              icon: OPIcons.share,
              tooltip: context.l10n.productCopyLink,
              onPressed: () => copyProductLink(context, p),
            ),
            SaveButton(product: p),
          ],
        ],
      ),
    );
  }
}

/// Pops when there is somewhere to go back to, otherwise goes home.
void goBack(BuildContext context) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(Routes.home);
  }
}

Future<void> copyProductLink(BuildContext context, Product product) async {
  final link = Uri.base.resolve(Routes.product(product.id)).toString();
  await Clipboard.setData(ClipboardData(text: link));
  if (context.mounted) {
    showOPToast(context, context.l10n.productLinkCopied, icon: OPIcons.share);
  }
}

/// The heart. Toggles the product in Saved and confirms with a toast.
class SaveButton extends ConsumerWidget {
  const SaveButton({super.key, required this.product, this.filled = false});

  final Product product;
  final bool filled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(savedItemsProvider).contains(product.id);
    final l = context.l10n;
    return OPIconButton(
      icon: OPIcons.saved,
      selectedIcon: OPIcons.savedFilled,
      selected: saved,
      filled: filled,
      tooltip: saved ? l.productRemoveFromSaved : l.commonSave,
      onPressed: () {
        final now = ref.read(savedItemsProvider.notifier).toggle(product.id);
        showOPToast(
          context,
          now ? l.productSavedToast : l.productRemovedToast,
          icon: now ? OPIcons.savedFilled : OPIcons.saved,
          actionLabel: now ? l.commonView : null,
          onAction: now ? () => context.go(Routes.saved) : null,
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Page body
// ---------------------------------------------------------------------------

class _ProductView extends ConsumerStatefulWidget {
  const _ProductView({super.key, required this.product});

  final Product product;

  @override
  ConsumerState<_ProductView> createState() => _ProductViewState();
}

class _ProductViewState extends ConsumerState<_ProductView> {
  int _colour = 0;
  String? _size;
  int _tab = 0;
  final _tabsKey = GlobalKey();

  Product get product => widget.product;

  /// The art, recoloured to the chosen colour.
  ProductArtSpec get _art {
    if (product.colours.isEmpty || _colour == 0) return product.art;
    return ProductArtSpec(
      product.art.kind,
      product.colours[_colour].color,
      accent: product.art.accent,
    );
  }

  void _showReviews() {
    setState(() => _tab = 1);
    final target = _tabsKey.currentContext;
    if (target != null) {
      Scrollable.ensureVisible(
        target,
        duration: OPMotion.slow,
        curve: OPMotion.enter,
        alignment: 0.05,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final mobile = context.isMobile;
    final twoColumns = context.screenWidth >= _twoColumnBreakpoint;
    final related = ref.watch(_relatedProvider(product.id));

    final gallery = ProductGallery(product: product, art: _art);
    final buyBox = BuyBox(
      product: product,
      colourIndex: _colour,
      onColour: (i) => setState(() => _colour = i),
      size: _size,
      onSize: (s) => setState(() => _size = s == _size ? null : s),
      onRatingTap: _showReviews,
      showActions: !mobile,
    );

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: PageContainer(
            padding: EdgeInsets.only(
              top: mobile ? OPSpace.sm : OPSpace.xl,
              bottom: OPSpace.xxl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!mobile) ...[
                  _Breadcrumb(product: product),
                  const SizedBox(height: OPSpace.xl),
                ],
                if (twoColumns)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 6, child: FadeSlideIn(child: gallery)),
                      const SizedBox(width: OPSpace.xxxl),
                      Expanded(
                        flex: 5,
                        child: FadeSlideIn(
                          delay: OPMotion.stagger * 2,
                          child: buyBox,
                        ),
                      ),
                    ],
                  )
                else ...[
                  FadeSlideIn(child: gallery),
                  const SizedBox(height: OPSpace.xl),
                  FadeSlideIn(delay: OPMotion.stagger * 2, child: buyBox),
                ],
                const SizedBox(height: OPSpace.xxxl),
                StoreComparison(product: product),
                const SizedBox(height: OPSpace.xxxl),
                KeyedSubtree(
                  key: _tabsKey,
                  child: ProductTabs(
                    product: product,
                    index: _tab,
                    onChanged: (i) => setState(() => _tab = i),
                  ),
                ),
                if (related.value case final items? when items.isNotEmpty) ...[
                  const SizedBox(height: OPSpace.huge),
                  RelatedProducts(product: product, items: items),
                ],
              ],
            ),
          ),
        ),
        if (!mobile) const SliverToBoxAdapter(child: SiteFooter()),
      ],
    );
  }
}

/// "Home / Women / Linen camp-collar shirt", with a back arrow.
class _Breadcrumb extends StatelessWidget {
  const _Breadcrumb({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final t = context.text;
    final op = context.op;
    return Row(
      children: [
        OPButton(
          label: context.l10n.commonBack,
          icon: OPIcons.back,
          variant: OPButtonVariant.ghost,
          compact: true,
          onPressed: () => goBack(context),
        ),
        const SizedBox(width: OPSpace.sm),
        Flexible(
          child: Text(
            context.l10n.productBreadcrumb(
              product.category.labelOf(context),
              product.subcategory.labelOf(context),
              product.title,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: t.bodySmall!.copyWith(color: op.muted),
          ),
        ),
      ],
    );
  }
}

class _NotFound extends StatelessWidget {
  const _NotFound();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(context.gutter),
      child: EmptyState(
        icon: OPIcons.search,
        title: context.l10n.productNotFoundTitle,
        message: context.l10n.productNotFoundMessage,
        actionLabel: context.l10n.productBackToHome,
        onAction: () => context.go(Routes.home),
      ),
    );
  }
}

/// The product couldn't be read (offline, or the database said no).
class _LoadError extends StatelessWidget {
  const _LoadError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: EdgeInsets.all(context.gutter),
      child: EmptyState(
        icon: OPIcons.store,
        title: l.productLoadErrorTitle,
        message: l.deferredLoadErrorMessage,
        actionLabel: l.commonTryAgain,
        onAction: onRetry,
      ),
    );
  }
}

/// Up to four products to show under the page. Wearable pieces get the
/// other slots ("Complete the look"); everything else gets same-category
/// picks, topped up with trending ones.
final _relatedProvider = FutureProvider.family<List<Product>, String>((
  ref,
  id,
) async {
  final self = await ref.watch(productProvider(id).future);
  if (self == null) return const [];
  // Same section and shopper, read from the database (not the whole
  // catalogue).
  final all = await ref.watch(productServiceProvider).fetchSimilar(self);

  // Women's and men's products never suggest each other.
  bool forSameShopper(Product p) =>
      p.id != id && p.category == self.category && p.gender == self.gender;

  if (self.isGarment) {
    return all
        .where(
          (p) =>
              forSameShopper(p) && p.isGarment && p.modelSlot != self.modelSlot,
        )
        .take(4)
        .toList();
  }
  // Same subcategory first, then the rest of the section.
  final same = all.where(
    (p) => forSameShopper(p) && p.subcategory == self.subcategory,
  );
  final section = all.where(
    (p) => forSameShopper(p) && p.subcategory != self.subcategory,
  );
  return [...same, ...section].take(4).toList();
});

/// Opens a store offer. Exposed so the sticky bar and buy box share it.
Future<void> buyFrom(
  BuildContext context,
  StoreOffer offer, {
  Product? product,
}) => openStoreLink(context, offer, product: product);
