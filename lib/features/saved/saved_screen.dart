import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/motion.dart';
import '../../app/router.dart';
import '../../app/theme.dart';
import '../../app/tokens.dart';
import '../../data/models/outfit.dart';
import '../../data/models/product.dart';
import '../../data/providers.dart';
import '../../data/saved.dart';
import '../../l10n/l10n.dart';
import '../../ui/components/components.dart';
import '../../ui/model/fashion_model.dart';

/// Saved items (with price-drop badges) and looks saved from the Outfit
/// Builder, under an Items / Looks toggle.
class SavedScreen extends ConsumerStatefulWidget {
  const SavedScreen({super.key});

  @override
  ConsumerState<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends ConsumerState<SavedScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final mobile = context.isMobile;
    final l = context.l10n;
    final ids = ref.watch(savedItemsProvider);
    final looks = ref.watch(savedLooksProvider);
    final products = ref.watch(productsProvider);

    final Widget content = switch (products) {
      AsyncData(:final value) =>
        _tab == 0 ? _Items(items: _byIds(value, ids)) : _Looks(looks: looks),
      AsyncError() => EmptyState(
        icon: OPIcons.info,
        title: l.savedLoadErrorTitle,
        message: l.savedLoadErrorMessage,
        actionLabel: l.savedTryAgain,
        onAction: () => ref.invalidate(fetchedProductsProvider),
      ),
      _ => const Padding(
        padding: EdgeInsets.all(OPSpace.xxxl),
        child: Center(child: CircularProgressIndicator()),
      ),
    };

    final scroll = CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: PageContainer(
            padding: EdgeInsets.symmetric(
              vertical: mobile ? OPSpace.xl : OPSpace.xxl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Eyebrow(l.savedEyebrow),
                const SizedBox(height: OPSpace.sm),
                Semantics(
                  header: true,
                  child: Text(l.savedTitle, style: context.pageTitleStyle),
                ),
                const SizedBox(height: OPSpace.xl),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: SlidingToggle(
                    width: mobile ? null : 320,
                    options: [
                      l.savedItemsTab(ids.length),
                      l.savedLooksTab(looks.length),
                    ],
                    selectedIndex: _tab,
                    onChanged: (i) => setState(() => _tab = i),
                  ),
                ),
                const SizedBox(height: OPSpace.xxl),
                AnimatedSwitcher(
                  duration: OPMotion.medium,
                  switchInCurve: OPMotion.enter,
                  switchOutCurve: OPMotion.exit,
                  layoutBuilder: (current, previous) => Stack(
                    alignment: Alignment.topCenter,
                    children: [...previous, ?current],
                  ),
                  child: KeyedSubtree(key: ValueKey(_tab), child: content),
                ),
              ],
            ),
          ),
        ),
        if (!mobile) const SliverToBoxAdapter(child: SiteFooter()),
      ],
    );

    if (mobile) {
      return Scaffold(body: SafeArea(bottom: false, child: scroll));
    }
    return Scaffold(
      body: Column(
        children: [
          const SiteHeader(),
          Expanded(child: scroll),
        ],
      ),
    );
  }

  static List<Product> _byIds(List<Product> all, List<String> ids) {
    final byId = {for (final p in all) p.id: p};
    return [for (final id in ids) ?byId[id]];
  }
}

int _columns(BuildContext context) =>
    context.isMobile ? 2 : (context.isTablet ? 3 : 4);

/// Lays [children] out in equal-width columns.
class _Grid extends StatelessWidget {
  const _Grid({required this.columns, required this.children});

  final int columns;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = OPSpace.lg;
        final w = (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: OPSpace.xl,
          children: [
            for (var i = 0; i < children.length; i++)
              SizedBox(
                width: w,
                child: FadeSlideIn(
                  delay: StaggeredList.delayFor(i),
                  child: children[i],
                ),
              ),
          ],
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Items
// ---------------------------------------------------------------------------

class _Items extends ConsumerWidget {
  const _Items({required this.items});

  final List<Product> items;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final op = context.op;
    final t = context.text;
    final l = context.l10n;

    if (items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: OPSpace.xxl),
        child: EmptyState(
          icon: OPIcons.saved,
          title: l.savedItemsEmptyTitle,
          message: l.savedItemsEmptyMessage,
          actionLabel: l.savedStartBrowsing,
          onAction: () => context.go(Routes.home),
        ),
      );
    }

    final dropped = items.where((p) => p.priceDropped).toList();
    final savings = dropped.fold<double>(
      0,
      (sum, p) => sum + (p.previousPrice! - p.price),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (dropped.isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.all(OPSpace.lg),
            decoration: BoxDecoration(
              color: op.tint,
              borderRadius: OPRadius.cardAll,
            ),
            child: Row(
              children: [
                Icon(OPIcons.priceDrop, color: op.primary),
                const SizedBox(width: OPSpace.md),
                Expanded(
                  child: Text(
                    l.savedPriceDropBanner(
                      dropped.length,
                      OPFormat.price(savings),
                    ),
                    style: t.bodyMedium!.copyWith(
                      color: op.ink,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: OPSpace.xl),
        ],
        Row(
          children: [
            Expanded(
              child: Text(
                l.savedItemsSummary(
                  items.length,
                  OPFormat.price(items.fold<double>(0, (s, p) => s + p.price)),
                ),
                style: t.bodyMedium!.copyWith(color: op.muted),
              ),
            ),
            if (items.length >= 2)
              OPButton(
                label: l.savedCompare,
                icon: OPIcons.compare,
                variant: OPButtonVariant.ghost,
                compact: true,
                onPressed: () => context.push(
                  Routes.compareIds(items.take(3).map((p) => p.id).toList()),
                ),
              ),
          ],
        ),
        const SizedBox(height: OPSpace.lg),
        _Grid(
          columns: _columns(context),
          children: [
            for (final p in items)
              _SavedItemCard(key: ValueKey(p.id), product: p),
          ],
        ),
      ],
    );
  }
}

class _SavedItemCard extends ConsumerWidget {
  const _SavedItemCard({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final op = context.op;
    return Stack(
      children: [
        ProductCard(
          product: product,
          onTap: () => openProduct(context, product),
        ),
        PositionedDirectional(
          top: OPSpace.xs,
          end: OPSpace.xs,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: op.card,
              shape: BoxShape.circle,
              boxShadow: OPShadows.soft,
            ),
            child: OPIconButton(
              icon: OPIcons.savedFilled,
              selected: true,
              tooltip: context.l10n.savedRemoveItem(product.title),
              onPressed: () {
                final saved = ref.read(savedItemsProvider.notifier);
                saved.remove(product.id);
                showOPToast(
                  context,
                  context.l10n.savedRemovedToast,
                  icon: OPIcons.saved,
                  actionLabel: context.l10n.savedUndo,
                  onAction: () {
                    if (!saved.contains(product.id)) saved.toggle(product.id);
                  },
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Looks
// ---------------------------------------------------------------------------

class _Looks extends StatelessWidget {
  const _Looks({required this.looks});

  final List<SavedLook> looks;

  @override
  Widget build(BuildContext context) {
    if (looks.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: OPSpace.xxl),
        child: EmptyState(
          icon: OPIcons.outfit,
          title: context.l10n.savedLooksEmptyTitle,
          message: context.l10n.savedLooksEmptyMessage,
          actionLabel: context.l10n.savedOpenOutfitBuilder,
          onAction: () => context.go(Routes.outfit),
        ),
      );
    }
    final columns = context.isMobile ? 1 : (context.isTablet ? 2 : 3);
    return _Grid(
      columns: columns,
      children: [
        for (final look in looks) _LookCard(key: ValueKey(look.id), look: look),
      ],
    );
  }
}

class _LookCard extends ConsumerWidget {
  const _LookCard({super.key, required this.look});

  final SavedLook look;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final op = context.op;
    final t = context.text;
    final l = context.l10n;
    final outfit = look.outfit;
    void open() =>
        context.go(Routes.outfitLook(outfit.pieces.map((p) => p.id).toList()));

    return OPCard(
      padding: EdgeInsets.zero,
      onTap: open,
      semanticLabel: '${look.name}, ${outfit.describe(l)}',
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            width: 120,
            height: 220,
            color: op.tint,
            padding: const EdgeInsets.all(OPSpace.md),
            child: FashionModel(
              outfit: outfit,
              skinTone: look.skinTone,
              figure: look.figure,
              styling: look.styling,
              idle: false,
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(OPSpace.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          look.name,
                          style: t.titleMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      OPIconButton(
                        icon: OPIcons.clear,
                        tooltip: l.savedDeleteLook(look.name),
                        onPressed: () {
                          ref.read(savedLooksProvider.notifier).remove(look.id);
                          showOPToast(
                            context,
                            l.savedLookDeleted(look.name),
                            icon: OPIcons.clear,
                          );
                        },
                      ),
                    ],
                  ),
                  for (final p in outfit.pieces)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(bottom: 2),
                      child: Text(
                        p.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.bodySmall,
                      ),
                    ),
                  const Spacer(),
                  PriceText(price: outfit.total, size: PriceSize.small),
                  Text(
                    l.savedLookFromStores(
                      outfit.stores
                          .map((s) => s.label)
                          .join(l.outfitListSeparator),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.bodySmall,
                  ),
                  const SizedBox(height: OPSpace.sm),
                  OPButton(
                    label: l.savedOpenLook,
                    trailingIcon: OPIcons.forward,
                    variant: OPButtonVariant.ghost,
                    compact: true,
                    onPressed: open,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
