import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/motion.dart';
import '../../app/theme.dart';
import '../../app/tokens.dart';
import '../../data/models/garment.dart';
import '../../data/models/outfit.dart';
import '../../data/models/product.dart';
import '../../data/providers.dart';
import '../../ui/art/product_art.dart';
import '../../ui/components/components.dart';
import '../../ui/model/fashion_model.dart';
import '../../ui/model/figure_picker.dart';
import '../../ui/model/skin_tone_picker.dart';

/// Gallery playground for the layered 2D model: tap pieces to dress it.
class ModelPlayground extends ConsumerStatefulWidget {
  const ModelPlayground({super.key});

  @override
  ConsumerState<ModelPlayground> createState() => _ModelPlaygroundState();
}

class _ModelPlaygroundState extends ConsumerState<ModelPlayground> {
  Outfit? _outfit;
  SkinTone _skin = SkinTone.medium;
  ModelFigure _figure = ModelFigure.woman;
  Timer? _shuffle;
  final _random = math.Random();

  @override
  void dispose() {
    _shuffle?.cancel();
    super.dispose();
  }

  /// Cycles through 6 random looks over 600ms, then lands.
  void _runShuffle(List<Product> pieces) {
    _shuffle?.cancel();
    var ticks = 0;
    _shuffle = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      ticks++;
      var look = Outfit.empty;
      for (final slot in const [
        GarmentSlot.bottom,
        GarmentSlot.top,
        GarmentSlot.shoes,
      ]) {
        final options = pieces.where((p) => p.modelSlot == slot).toList();
        if (options.isEmpty) continue;
        look = look.wear(options[_random.nextInt(options.length)]);
      }
      setState(() => _outfit = look);
      if (ticks >= 6) timer.cancel();
    });
  }

  @override
  Widget build(BuildContext context) {
    final pieces = ref.watch(outfitPiecesProvider);
    return pieces.when(
      loading: () => const Shimmer(
        child: SkeletonBox(height: 480, radius: OPRadius.panel),
      ),
      error: (e, _) => Text('Could not load pieces: $e'),
      data: (pieces) {
        final outfit =
            _outfit ?? ref.watch(featuredOutfitProvider).value ?? Outfit.empty;
        return LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 720;
            final stage = _stage(context, outfit);
            final controls = _controls(context, pieces, outfit);
            if (wide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: 340, child: stage),
                  const SizedBox(width: OPSpace.xxl),
                  Expanded(child: controls),
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                stage,
                const SizedBox(height: OPSpace.xl),
                controls,
              ],
            );
          },
        );
      },
    );
  }

  Widget _stage(BuildContext context, Outfit outfit) {
    final op = context.op;
    return Container(
      padding: const EdgeInsets.fromLTRB(
        OPSpace.xl,
        OPSpace.xl,
        OPSpace.xl,
        OPSpace.lg,
      ),
      decoration: BoxDecoration(
        color: op.card,
        borderRadius: OPRadius.panelAll,
        border: Border.all(color: op.border),
        boxShadow: OPShadows.soft,
      ),
      child: Column(
        children: [
          FigurePicker(
            selected: _figure,
            onChanged: (f) => setState(() => _figure = f),
          ),
          const SizedBox(height: OPSpace.md),
          SizedBox(
            height: 420,
            child: FashionModel(
              outfit: outfit,
              skinTone: _skin,
              figure: _figure,
            ),
          ),
          const SizedBox(height: OPSpace.md),
          SkinTonePicker(
            selected: _skin,
            onChanged: (t) => setState(() => _skin = t),
          ),
          const SizedBox(height: OPSpace.sm),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '${FormatPieces.count(outfit)} · ',
                style: context.text.bodySmall,
              ),
              AnimatedCounter(
                value: outfit.total,
                semanticsPrefix: 'Total',
                style: context.text.titleMedium,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _controls(BuildContext context, List<Product> pieces, Outfit outfit) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final slot in const [
          GarmentSlot.top,
          GarmentSlot.bottom,
          GarmentSlot.shoes,
        ]) ...[
          Eyebrow(slot.label),
          const SizedBox(height: OPSpace.sm),
          Wrap(
            spacing: OPSpace.sm,
            runSpacing: OPSpace.sm,
            children: [
              for (final piece in pieces.where(
                (p) => p.isGarment && p.modelSlot == slot,
              ))
                OPChip(
                  label: piece.title,
                  selected: outfit.contains(piece),
                  semanticLabel:
                      '${piece.title}, ${OPFormat.price(piece.price)}',
                  onTap: () => setState(() => _outfit = outfit.toggle(piece)),
                ),
            ],
          ),
          const SizedBox(height: OPSpace.xl),
        ],
        Wrap(
          spacing: OPSpace.md,
          runSpacing: OPSpace.md,
          children: [
            OPButton(
              label: 'Shuffle',
              icon: OPIcons.shuffle,
              variant: OPButtonVariant.secondary,
              compact: true,
              onPressed: () => _runShuffle(pieces),
            ),
            OPButton(
              label: 'Clear',
              icon: OPIcons.clear,
              variant: OPButtonVariant.secondary,
              compact: true,
              onPressed: outfit.isEmpty
                  ? null
                  : () => setState(() => _outfit = Outfit.empty),
            ),
          ],
        ),
      ],
    );
  }
}

/// "3 pieces · 2 stores".
abstract final class FormatPieces {
  static String count(Outfit outfit) {
    final pieces = OPFormat.plural(outfit.pieces.length, 'piece');
    final stores = OPFormat.plural(outfit.stores.length, 'store');
    return '$pieces · $stores';
  }
}

/// All 30 products as drawn art, loading with a shimmer.
class ProductArtGrid extends ConsumerWidget {
  const ProductArtGrid({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(productsProvider);
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = OPSpace.lg;
        final columns = math.max(2, (constraints.maxWidth / 190).floor());
        final tileWidth =
            (constraints.maxWidth - gap * (columns - 1)) / columns;

        final skeleton = Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (var i = 0; i < columns * 2; i++)
              SizedBox(
                width: tileWidth,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonBox(height: tileWidth, radius: OPRadius.card),
                    const SizedBox(height: 10),
                    SkeletonBox(width: tileWidth * 0.8),
                    const SizedBox(height: 6),
                    SkeletonBox(width: tileWidth * 0.5),
                  ],
                ),
              ),
          ],
        );

        return ShimmerReveal(
          loading: products.isLoading,
          placeholder: skeleton,
          child: products.hasValue
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _views(context, products.value!.first),
                    const SizedBox(height: OPSpace.xxl),
                    Wrap(
                      spacing: gap,
                      runSpacing: OPSpace.xl,
                      children: [
                        for (var i = 0; i < products.value!.length; i++)
                          FadeSlideIn(
                            delay: StaggeredList.delayFor(
                              i,
                              maxStaggered: 16,
                              step: const Duration(milliseconds: 25),
                            ),
                            child: SizedBox(
                              width: tileWidth,
                              child: _ArtTile(product: products.value![i]),
                            ),
                          ),
                      ],
                    ),
                  ],
                )
              : const SizedBox.shrink(),
        );
      },
    );
  }

  /// The three gallery shots the product page will use.
  Widget _views(BuildContext context, Product product) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Eyebrow('Product page views: front, detail, angle'),
        const SizedBox(height: OPSpace.md),
        Wrap(
          spacing: OPSpace.md,
          runSpacing: OPSpace.md,
          children: [
            for (var view = 0; view < 3; view++)
              SizedBox.square(
                dimension: 120,
                child: ProductArt(art: product.art, view: view),
              ),
          ],
        ),
      ],
    );
  }
}

class _ArtTile extends StatelessWidget {
  const _ArtTile({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    return Semantics(
      container: true,
      label: '${product.brand} ${product.title}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: ProductArt(art: product.art, radius: OPRadius.card),
          ),
          const SizedBox(height: 10),
          Text(
            product.brand.toUpperCase(),
            style: context.text.labelSmall!.copyWith(
              fontSize: OPFontSize.micro,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            product.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: context.text.bodyMedium!.copyWith(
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
                  label: '${product.offers.length} stores',
                  tone: OPBadgeTone.outline,
                ),
              if (product.priceDropped)
                const OPBadge(label: 'Price dropped', icon: OPIcons.priceDrop),
            ],
          ),
          if (product.onMultipleStores) ...[
            const SizedBox(height: 4),
            Text(
              'Cheapest on ${product.store.label}',
              style: context.text.bodySmall!.copyWith(color: op.primary),
            ),
          ],
        ],
      ),
    );
  }
}
