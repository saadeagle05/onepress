import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/motion.dart';
import '../../app/router.dart';
import '../../app/theme.dart';
import '../../app/tokens.dart';
import '../../data/models/product.dart';
import '../../data/providers.dart';
import '../../data/search.dart';
import '../../l10n/l10n.dart';
import '../../ui/art/product_photo.dart';
import '../../ui/components/components.dart';

/// Ticks or unticks [product] for comparison, with a toast when the
/// selection is already full.
void toggleCompare(BuildContext context, WidgetRef ref, Product product) {
  final added = ref.read(compareSelectionProvider.notifier).toggle(product.id);
  if (!added) {
    showOPToast(
      context,
      context.l10n.compareLimitToast(CompareSelectionController.max),
      icon: OPIcons.compare,
    );
  }
}

/// A product card with a round "Compare" tick in the corner of its art.
class ComparableProductCard extends ConsumerWidget {
  const ComparableProductCard({
    super.key,
    required this.product,
    this.trailing,
  });

  final Product product;

  /// Optional extra control under the compare tick (e.g. remove from Saved).
  final Widget? trailing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(compareSelectionProvider).contains(product.id);
    return Stack(
      children: [
        ProductCard(
          product: product,
          onTap: () => openProduct(context, product),
        ),
        PositionedDirectional(
          top: OPSpace.sm,
          end: OPSpace.sm,
          child: Column(
            spacing: OPSpace.xs,
            children: [
              CompareToggle(
                selected: selected,
                productName: product.fullName,
                onPressed: () => toggleCompare(context, ref, product),
              ),
              ?trailing,
            ],
          ),
        ),
      ],
    );
  }
}

/// Round 36px tick: compare arrows when off, a coral check when on.
class CompareToggle extends StatelessWidget {
  const CompareToggle({
    super.key,
    required this.selected,
    required this.productName,
    required this.onPressed,
  });

  final bool selected;
  final String productName;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    return Semantics(
      checked: selected,
      label: context.l10n.compareProductLabel(productName),
      excludeSemantics: true,
      button: true,
      onTap: onPressed,
      child: Tooltip(
        message: selected
            ? context.l10n.compareRemoveFrom
            : context.l10n.compareAddTo,
        child: PressScale(
          child: AnimatedContainer(
            duration: OPMotion.medium,
            curve: OPMotion.enter,
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: selected ? op.primary : op.card.withValues(alpha: 0.94),
              shape: BoxShape.circle,
              border: Border.all(color: selected ? op.primary : op.border),
              boxShadow: OPShadows.soft,
            ),
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onPressed,
                child: AnimatedSwitcher(
                  duration: OPMotion.fast,
                  transitionBuilder: (child, a) => ScaleTransition(
                    scale: CurvedAnimation(parent: a, curve: OPMotion.spring),
                    child: child,
                  ),
                  child: Icon(
                    selected ? OPIcons.check : OPIcons.compare,
                    key: ValueKey(selected),
                    size: 18,
                    color: selected ? op.onPrimary : op.ink,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Floating charcoal bar listing the ticked products, with "Compare".
/// Slides up when the first product is ticked and away when cleared.
class CompareTray extends ConsumerWidget {
  const CompareTray({super.key});

  /// Space to leave under scrolling content so the tray never covers it.
  static double reservedHeightFor(BuildContext context) =>
      context.isMobile ? 150 : 110;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ids = ref.watch(compareSelectionProvider);
    final products = ref.watch(productsProvider).value ?? const <Product>[];
    final byId = {for (final p in products) p.id: p};
    final picked = [for (final id in ids) ?byId[id]];
    final visible = picked.isNotEmpty;

    return IgnorePointer(
      ignoring: !visible,
      child: AnimatedSlide(
        offset: visible ? Offset.zero : const Offset(0, 1.4),
        duration: OPMotion.slow,
        curve: visible ? OPMotion.enter : OPMotion.exit,
        child: AnimatedOpacity(
          opacity: visible ? 1 : 0,
          duration: OPMotion.medium,
          child: visible
              ? _TrayBody(picked: picked)
              : const SizedBox(height: 72),
        ),
      ),
    );
  }
}

class _TrayBody extends ConsumerWidget {
  const _TrayBody({required this.picked});

  final List<Product> picked;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final op = context.op;
    final t = context.text;
    final mobile = context.isMobile;
    final l = context.l10n;
    final ready = picked.length >= 2;
    final remaining = 2 - picked.length;

    final thumbs = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: OPSpace.sm,
      children: [
        for (final p in picked)
          Semantics(
            button: true,
            label: l.compareRemoveNamed(p.fullName),
            excludeSemantics: true,
            child: Tooltip(
              message: l.commonRemoveItem(p.title),
              child: InkWell(
                borderRadius: OPRadius.mediumAll,
                onTap: () =>
                    ref.read(compareSelectionProvider.notifier).toggle(p.id),
                child: SizedBox.square(
                  dimension: mobile ? 40 : 48,
                  child: ProductPhoto(product: p, radius: 12),
                ),
              ),
            ),
          ),
        for (var i = picked.length; i < CompareSelectionController.max; i++)
          ExcludeSemantics(
            child: Container(
              width: mobile ? 40 : 48,
              height: mobile ? 40 : 48,
              decoration: BoxDecoration(
                borderRadius: OPRadius.mediumAll,
                border: Border.all(
                  color: op.onCharcoal.withValues(alpha: 0.22),
                ),
              ),
              child: Icon(OPIcons.add, size: 18, color: op.onCharcoalMuted),
            ),
          ),
      ],
    );

    final label = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l.compareSelectedCount(picked.length, CompareSelectionController.max),
          style: t.titleSmall!.copyWith(color: op.onCharcoal),
        ),
        const SizedBox(height: 2),
        Text(
          ready ? l.compareReady : l.comparePickMore(remaining),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: t.bodySmall!.copyWith(color: op.onCharcoalMuted),
        ),
      ],
    );

    final clear = OPIconButton(
      icon: OPIcons.close,
      tooltip: l.compareClear,
      onDark: true,
      onPressed: () => ref.read(compareSelectionProvider.notifier).clear(),
    );

    final compare = OPButton(
      label: l.commonCompare,
      icon: OPIcons.compare,
      compact: true,
      onPressed: ready
          ? () => context.push(
              Routes.compareIds(picked.map((p) => p.id).toList()),
            )
          : null,
    );

    return Semantics(
      container: true,
      label: l.compareTray,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 680),
        padding: EdgeInsetsDirectional.fromSTEB(mobile ? 12 : 16, 12, 12, 12),
        decoration: BoxDecoration(
          color: op.charcoal,
          borderRadius: OPRadius.panelAll,
          boxShadow: OPShadows.floating,
        ),
        child: mobile
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: OPSpace.md,
                children: [
                  Row(
                    children: [
                      Expanded(child: label),
                      clear,
                    ],
                  ),
                  Row(
                    children: [
                      thumbs,
                      const SizedBox(width: OPSpace.md),
                      Expanded(child: compare),
                    ],
                  ),
                ],
              )
            : Row(
                children: [
                  thumbs,
                  const SizedBox(width: OPSpace.lg),
                  Expanded(child: label),
                  const SizedBox(width: OPSpace.sm),
                  clear,
                  const SizedBox(width: OPSpace.xs),
                  compare,
                ],
              ),
      ),
    );
  }
}
