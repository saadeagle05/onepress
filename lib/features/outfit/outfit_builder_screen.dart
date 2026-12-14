import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/motion.dart';
import '../../app/router.dart';
import '../../app/theme.dart';
import '../../app/tokens.dart';
import '../../data/models/garment.dart';
import '../../data/models/outfit.dart';
import '../../data/models/product.dart';
import '../../data/outfit_state.dart';
import '../../data/providers.dart';
import '../../data/saved.dart';
import '../../l10n/l10n.dart';
import '../../l10n/labels.dart';
import '../../ui/components/components.dart';
import '../../ui/model/model3d/model3d.dart';
import '../../ui/model/fashion_model.dart';
import '../../ui/model/figure_picker.dart';
import '../../data/model_art.dart';
import '../../ui/model/skin_tone_picker.dart';
import '../../ui/model/styling_picker.dart';
import 'outfit_sections.dart';

/// The Outfit Builder: tap tops, bottoms and shoes to dress the 2D model,
/// see the whole look's price from the cheapest stores, then buy or save it.
///
/// Opens with a piece already on (`?add=p01`) or a whole look
/// (`?look=p01,p05,p09`). The look itself lives in [outfitBuilderProvider],
/// so it survives switching tabs.
class OutfitBuilderScreen extends ConsumerStatefulWidget {
  const OutfitBuilderScreen({
    super.key,
    this.initialPieceId,
    this.initialLookIds = const [],
  });

  /// Piece to put on the model when the screen opens (from `?add=`).
  final String? initialPieceId;

  /// A whole look to put on when the screen opens (from `?look=`).
  final List<String> initialLookIds;

  @override
  ConsumerState<OutfitBuilderScreen> createState() =>
      _OutfitBuilderScreenState();
}

class _OutfitBuilderScreenState extends ConsumerState<OutfitBuilderScreen> {
  final _scroll = _StickyScrollController();
  final _random = math.Random();
  final _pickerKey = GlobalKey();
  final _slotKeys = {for (final slot in outfitSlots) slot: GlobalKey()};

  /// The slot shown in the mobile picker.
  GarmentSlot _slot = GarmentSlot.top;

  /// The `?add=` / `?look=` we've already put on, so it's applied once.
  String? _appliedRoute;
  Timer? _shuffle;

  OutfitBuilderController get _controller =>
      ref.read(outfitBuilderProvider.notifier);

  String get _routeKey =>
      '${widget.initialPieceId}|${widget.initialLookIds.join(',')}';

  @override
  void initState() {
    super.initState();
    // Once the 3D model is up, "Preview coming soon" follows its templates.
    Model3D.active.addListener(_onModel3D);
  }

  void _onModel3D() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    Model3D.active.removeListener(_onModel3D);
    _shuffle?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  /// Puts on whatever the link asked for, once the pieces have loaded.
  void _applyRoute(List<Product> pieces) {
    final key = _routeKey;
    if (_appliedRoute == key) return;
    _appliedRoute = key;
    final addId = widget.initialPieceId;
    final lookIds = widget.initialLookIds;
    if (addId == null && lookIds.isEmpty) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final byId = {for (final p in pieces) p.id: p};
      if (lookIds.isNotEmpty) {
        final look = [for (final id in lookIds) ?byId[id]];
        if (look.isNotEmpty) {
          _controller.dressIn(look);
          return;
        }
      }
      final piece = addId == null ? null : byId[addId];
      if (piece == null || !ref.read(modelArtNowProvider).canShow(piece)) {
        showOPToast(
          context,
          context.l10n.outfitPieceUnavailable,
          icon: OPIcons.info,
        );
        return;
      }
      _controller.wear(piece);
      setState(() => _slot = piece.modelSlot!);
    });
  }

  /// Flicks through six random looks over 600ms, then lands on the last.
  void _shuffleLook(List<Product> pieces) {
    _shuffle?.cancel();
    _controller.shuffled();
    // A random bottom, top and shoes; jacket and accessory stay as chosen.
    Outfit randomLook() {
      var look = _controller.outfit;
      for (final slot in const [
        GarmentSlot.bottom,
        GarmentSlot.top,
        GarmentSlot.shoes,
      ]) {
        final options = pieces.where((p) => p.modelSlot == slot).toList();
        if (options.isEmpty) continue;
        look = look.wear(options[_random.nextInt(options.length)]);
      }
      return look;
    }

    if (OPMotion.reduced(context)) {
      _controller.dress(randomLook());
      return;
    }
    var ticks = 0;
    _shuffle = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (!mounted) return timer.cancel();
      _controller.dress(randomLook());
      if (++ticks >= 6) timer.cancel();
    });
  }

  void _clear() {
    _shuffle?.cancel();
    final controller = _controller;
    final before = controller.outfit;
    if (before.isEmpty) return;
    controller.clear();
    final l = context.l10n;
    showOPToast(
      context,
      l.outfitLookCleared,
      icon: OPIcons.clear,
      actionLabel: l.outfitUndo,
      onAction: () => controller.dress(before),
    );
  }

  void _save(OutfitBuilderState state) {
    if (state.outfit.isEmpty) return;
    final l = context.l10n;
    final existing = ref
        .read(savedLooksProvider)
        .where(
          (l) =>
              l.outfit == state.outfit &&
              l.skinTone == state.skinTone &&
              l.figure == state.figure &&
              l.styling == state.styling,
        )
        .firstOrNull;
    final look =
        existing ??
        ref
            .read(savedLooksProvider.notifier)
            .save(
              state.outfit,
              state.skinTone,
              name: l.outfitLookName,
              figure: state.figure,
              styling: state.styling,
            );
    final router = GoRouter.of(context);
    showOPToast(
      context,
      existing != null
          ? l.outfitLookAlreadySaved(look.name)
          : l.outfitLookSaved(look.name),
      icon: OPIcons.savedFilled,
      actionLabel: l.outfitView,
      onAction: () => router.go(Routes.saved),
    );
  }

  void _toggle(Product piece) {
    _shuffle?.cancel();
    _controller.toggle(piece);
  }

  /// "Add shoes" in the summary: brings that slot's pieces into view.
  void _showSlot(GarmentSlot slot) {
    setState(() => _slot = slot);
    final target = context.isMobile ? _pickerKey : _slotKeys[slot]!;
    final targetContext = target.currentContext;
    if (targetContext == null) return;
    Scrollable.ensureVisible(
      targetContext,
      duration: OPMotion.reduced(context) ? Duration.zero : OPMotion.slow,
      curve: OPMotion.enter,
      alignment: 0.1,
    );
  }

  @override
  Widget build(BuildContext context) {
    final pieces = ref.watch(outfitPiecesProvider);
    final state = ref.watch(outfitBuilderProvider);
    final savedLooks = ref.watch(savedLooksProvider);
    final saved = savedLooks.any(
      (l) =>
          l.outfit == state.outfit &&
          l.skinTone == state.skinTone &&
          l.figure == state.figure,
    );
    final mobile = context.isMobile;

    if (pieces.hasValue) _applyRoute(pieces.value!);

    // What this figure is offered: never women's pieces on the man, and
    // pictured pieces once the figure has pictures.
    final art = ref.watch(modelArtNowProvider);
    final wearable = [
      for (final p in pieces.value ?? const <Product>[])
        if (art.offers(state.figure, p)) p,
    ];

    final Widget body;
    if (pieces.hasError && !pieces.hasValue) {
      body = Padding(
        padding: EdgeInsets.all(context.gutter),
        child: EmptyState(
          icon: OPIcons.outfit,
          title: context.l10n.outfitLoadErrorTitle,
          message: context.l10n.outfitLoadErrorMessage,
          actionLabel: context.l10n.outfitTryAgain,
          onAction: () => ref.invalidate(fetchedProductsProvider),
        ),
      );
    } else {
      body = ShimmerReveal(
        loading: !pieces.hasValue,
        placeholder: _BuilderSkeleton(mobile: mobile),
        child: pieces.hasValue
            ? (mobile
                  ? _mobile(context, wearable, state, saved)
                  : _wide(context, wearable, state, saved))
            : const SizedBox.shrink(),
      );
    }

    if (mobile) {
      return Scaffold(
        body: SafeArea(bottom: false, child: body),
        bottomNavigationBar: pieces.hasValue
            ? _BuyBar(
                outfit: state.outfit,
                onBuy: () => showBuyLookSheet(context, state.outfit),
              )
            : null,
      );
    }
    return Scaffold(
      body: Column(
        children: [
          const SiteHeader(),
          Expanded(child: body),
        ],
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Tablet and desktop
  // -------------------------------------------------------------------------

  Widget _wide(
    BuildContext context,
    List<Product> pieces,
    OutfitBuilderState state,
    bool saved,
  ) {
    final desktop = context.isDesktop;
    final outfit = state.outfit;

    return SingleChildScrollView(
      controller: _scroll,
      child: Column(
        children: [
          PageContainer(
            padding: const EdgeInsets.only(
              top: OPSpace.xxl,
              bottom: OPSpace.huge,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const FadeSlideIn(child: _Intro()),
                const SizedBox(height: OPSpace.xxl),
                _StickySidebar(
                  scroll: _scroll,
                  sidebarWidth: desktop ? 400 : 300,
                  gap: desktop ? OPSpace.huge : OPSpace.xxl,
                  sidebar: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      FadeSlideIn(
                        child: _Stage(
                          state: state,
                          // Keep the total and buy button above the fold.
                          modelHeight: (MediaQuery.sizeOf(context).height - 520)
                              .clamp(320.0, desktop ? 480.0 : 400.0),
                          onShuffle: () => _shuffleLook(pieces),
                          onBuy: () => showBuyLookSheet(context, outfit),
                          onClear: outfit.isEmpty ? null : _clear,
                          onSkinTone: _controller.setSkinTone,
                          onFigure: _controller.setFigure,
                          onStyling: _controller.setStyling,
                        ),
                      ),
                      const SizedBox(height: OPSpace.lg),
                      FadeSlideIn(
                        delay: const Duration(milliseconds: 120),
                        child: LookSummary(
                          outfit: outfit,
                          saved: saved,
                          onRemove: _controller.remove,
                          onOpenPiece: (p) =>
                              context.push(Routes.product(p.id)),
                          onAddSlot: _showSlot,
                          onSave: () => _save(state),
                          notShown: _notShown(state),
                        ),
                      ),
                    ],
                  ),
                  content: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (i, slot) in slotsFor(pieces).indexed) ...[
                        if (i > 0) const SizedBox(height: OPSpace.xxl),
                        FadeSlideIn(
                          key: _slotKeys[slot],
                          delay: StaggeredList.delayFor(i + 1),
                          child: _SlotSection(
                            slot: slot,
                            pieces: pieces
                                .where((p) => p.modelSlot == slot)
                                .toList(),
                            outfit: outfit,
                            onTap: _toggle,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SiteFooter(),
        ],
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Mobile
  // -------------------------------------------------------------------------

  Widget _mobile(
    BuildContext context,
    List<Product> pieces,
    OutfitBuilderState state,
    bool saved,
  ) {
    final gutter = context.gutter;
    final outfit = state.outfit;
    final screenHeight = MediaQuery.sizeOf(context).height;
    // Short enough that the piece rail shows above the buy bar without
    // scrolling on a typical phone.
    final modelHeight = (screenHeight * 0.3).clamp(200.0, 320.0);
    final slots = slotsFor(pieces);
    // The chosen slot may have gone (no jackets for this figure, say).
    final current = slots.contains(_slot) ? _slot : slots.first;
    final slotPieces = pieces.where((p) => p.modelSlot == current).toList();

    return SingleChildScrollView(
      controller: _scroll,
      padding: const EdgeInsets.only(bottom: OPSpace.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              gutter,
              OPSpace.sm,
              gutter - OPSize.iconButtonInset,
              0,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      context.l10n.outfitDressTheModel,
                      style: context.text.headlineSmall!.copyWith(
                        fontSize: OPFontSize.panelTitle,
                      ),
                    ),
                  ),
                ),
                OPIconButton(
                  icon: OPIcons.shuffle,
                  tooltip: context.l10n.outfitShuffle,
                  onPressed: () => _shuffleLook(pieces),
                ),
                OPIconButton(
                  icon: OPIcons.clear,
                  tooltip: context.l10n.outfitClear,
                  onPressed: outfit.isEmpty ? null : _clear,
                ),
              ],
            ),
          ),
          const SizedBox(height: OPSpace.sm),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: gutter),
            child: _MobileStage(
              state: state,
              modelHeight: modelHeight,
              onSkinTone: _controller.setSkinTone,
              onFigure: _controller.setFigure,
            ),
          ),
          const SizedBox(height: OPSpace.lg),
          Padding(
            key: _pickerKey,
            padding: EdgeInsets.symmetric(horizontal: gutter),
            child: SlidingToggle(
              options: [for (final s in slots) s.labelOf(context)],
              selectedIndex: slots.indexOf(current),
              onChanged: (i) => setState(() => _slot = slots[i]),
              height: 44,
            ),
          ),
          const SizedBox(height: OPSpace.md),
          _PieceRail(
            key: ValueKey('rail-${current.name}'),
            pieces: slotPieces,
            outfit: outfit,
            onTap: _toggle,
          ),
          const SizedBox(height: OPSpace.lg),
          // Hair and extras sit under the rail so the pieces stay in the
          // first screen on phones.
          Padding(
            padding: EdgeInsets.symmetric(horizontal: gutter),
            child: ModelStylingPicker(
              figure: state.figure,
              styling: state.styling,
              onChanged: _controller.setStyling,
            ),
          ),
          const SizedBox(height: OPSpace.xl),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: gutter),
            child: LookSummary(
              outfit: outfit,
              saved: saved,
              onSave: () => _save(state),
              onRemove: _controller.remove,
              onOpenPiece: (p) => context.push(Routes.product(p.id)),
              onAddSlot: _showSlot,
              notShown: _notShown(state),
            ),
          ),
        ],
      ),
    );
  }

  /// Pieces worn that the model can't show yet ("Preview coming soon").
  Set<Product> _notShown(OutfitBuilderState state) {
    if (Model3D.active.value &&
        Model3D.supported &&
        Model3D.handles(state.styling, state.figure)) {
      return {
        for (final p in state.outfit.pieces)
          if (!Model3D.shows(p, state.figure)) p,
      };
    }
    return ref
        .watch(modelArtNowProvider)
        .notShown(
          outfit: state.outfit,
          figure: state.figure,
          tone: state.skinTone,
          styling: state.styling,
        )
        .toSet();
  }
}

// ---------------------------------------------------------------------------
// Pieces
// ---------------------------------------------------------------------------

class _Intro extends StatelessWidget {
  const _Intro();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Eyebrow(context.l10n.outfitBuilderTitle),
        const SizedBox(height: OPSpace.md),
        Semantics(
          header: true,
          child: Text(
            context.l10n.outfitDressTheModel,
            style: context.pageTitleStyle,
          ),
        ),
        const SizedBox(height: OPSpace.md),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Text(
            context.l10n.outfitIntro,
            style: context.text.bodyLarge!.copyWith(color: context.op.muted),
          ),
        ),
      ],
    );
  }
}

/// Desktop stage: the model, skin tones, shuffle and clear, with the total
/// and "Buy the look" underneath so they're always in view.
class _Stage extends StatelessWidget {
  const _Stage({
    required this.state,
    required this.modelHeight,
    required this.onShuffle,
    required this.onClear,
    required this.onSkinTone,
    required this.onFigure,
    required this.onStyling,
    required this.onBuy,
  });

  final OutfitBuilderState state;
  final double modelHeight;
  final VoidCallback onShuffle;
  final VoidCallback? onClear;
  final ValueChanged<SkinTone> onSkinTone;
  final ValueChanged<ModelFigure> onFigure;
  final ValueChanged<ModelStyling> onStyling;
  final VoidCallback onBuy;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    final l = context.l10n;
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(
        OPSpace.xl,
        OPSpace.lg,
        OPSpace.md,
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
          Row(
            children: [
              Expanded(child: Eyebrow(l.outfitOnTheModel)),
              OPIconButton(
                icon: OPIcons.shuffle,
                tooltip: l.outfitShuffle,
                onPressed: onShuffle,
              ),
              OPIconButton(
                icon: OPIcons.clear,
                tooltip: l.outfitClear,
                onPressed: onClear,
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: OPSpace.md - 4),
            child: FigurePicker(selected: state.figure, onChanged: onFigure),
          ),
          const SizedBox(height: OPSpace.sm),
          SizedBox(
            height: modelHeight,
            child: Padding(
              padding: const EdgeInsetsDirectional.only(end: OPSpace.md - 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: _ModelWithFloor(state: state)),
                  const SizedBox(width: OPSpace.md),
                  // The same look as real product photos.
                  SizedBox(
                    width: context.isDesktop ? 104 : 80,
                    child: LookPhotoColumn(
                      outfit: state.outfit,
                      onOpenPiece: (p) => context.push(Routes.product(p.id)),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: OPSpace.md),
          SkinTonePicker(selected: state.skinTone, onChanged: onSkinTone),
          const SizedBox(height: OPSpace.sm),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: OPSpace.md - 4),
            child: ModelStylingPicker(
              figure: state.figure,
              styling: state.styling,
              onChanged: onStyling,
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: OPSpace.md - 4),
            child: Column(
              children: [
                const SizedBox(height: OPSpace.md),
                const Divider(),
                const SizedBox(height: OPSpace.md),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            state.outfit.isEmpty
                                ? l.outfitNothingOnYet
                                : FormatLook.count(state.outfit, l),
                            style: context.text.bodySmall,
                          ),
                          AnimatedCounter(
                            value: state.outfit.total,
                            semanticsPrefix: l.outfitWholeLook,
                            style: context.text.titleLarge!.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    OPButton(
                      label: l.outfitBuyTheLook,
                      trailingIcon: OPIcons.forward,
                      compact: true,
                      onPressed: state.outfit.isEmpty ? null : onBuy,
                    ),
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

/// Mobile stage: the model with the skin tones floating at its side.
class _MobileStage extends StatelessWidget {
  const _MobileStage({
    required this.state,
    required this.modelHeight,
    required this.onSkinTone,
    required this.onFigure,
  });

  final OutfitBuilderState state;
  final double modelHeight;
  final ValueChanged<SkinTone> onSkinTone;
  final ValueChanged<ModelFigure> onFigure;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    return Container(
      height: modelHeight + OPSpace.xl * 2,
      decoration: BoxDecoration(
        color: op.card,
        borderRadius: OPRadius.panelAll,
        border: Border.all(color: op.border),
        boxShadow: OPShadows.soft,
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                0,
                OPSpace.xl,
                OPSpace.sm,
                OPSpace.sm,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: _ModelWithFloor(state: state)),
                  const SizedBox(width: OPSpace.sm),
                  // The same look as real product photos.
                  Padding(
                    padding: const EdgeInsets.only(top: OPSpace.xs),
                    child: SizedBox(
                      width: 72,
                      child: LookPhotoColumn(
                        outfit: state.outfit,
                        spacing: OPSpace.xs + 2,
                        onOpenPiece: (p) => context.push(Routes.product(p.id)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Below the Woman / Man toggle, centred in the space left.
          PositionedDirectional(
            start: OPSpace.sm,
            top: OPSpace.md + 34 + OPSpace.sm,
            bottom: OPSpace.sm,
            child: Center(
              child: SkinTonePicker(
                selected: state.skinTone,
                onChanged: onSkinTone,
                direction: Axis.vertical,
                swatchSize: 22,
                floating: true,
              ),
            ),
          ),
          PositionedDirectional(
            start: OPSpace.md,
            top: OPSpace.md,
            child: FigurePicker(
              selected: state.figure,
              onChanged: onFigure,
              width: 140,
              height: 34,
            ),
          ),
          if (state.outfit.isEmpty)
            PositionedDirectional(
              start: OPSpace.lg,
              bottom: OPSpace.md,
              child: OPBadge(
                label: context.l10n.outfitTapAPiece,
                tone: OPBadgeTone.outline,
                icon: OPIcons.outfit,
              ),
            ),
        ],
      ),
    );
  }
}

/// The model on a soft disc, so it doesn't float on the white card.
class _ModelWithFloor extends StatelessWidget {
  const _ModelWithFloor({required this.state});

  final OutfitBuilderState state;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    return LayoutBuilder(
      builder: (context, constraints) {
        final disc = constraints.maxHeight * 0.78;
        return Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: disc,
              height: disc,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: op.tint.withValues(alpha: 0.6),
              ),
            ),
            FashionModel(
              outfit: state.outfit,
              skinTone: state.skinTone,
              figure: state.figure,
              styling: state.styling,
              bounce: state.shuffles,
              live3d: true,
            ),
          ],
        );
      },
    );
  }
}

/// One slot's pieces as a grid, for tablet and desktop.
class _SlotSection extends StatelessWidget {
  const _SlotSection({
    required this.slot,
    required this.pieces,
    required this.outfit,
    required this.onTap,
  });

  final GarmentSlot slot;
  final List<Product> pieces;
  final Outfit outfit;
  final ValueChanged<Product> onTap;

  @override
  Widget build(BuildContext context) {
    final wearing = outfit[slot];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            // The title can wrap ("Tops & dresses") in narrow columns.
            Flexible(
              flex: 3,
              child: Semantics(
                header: true,
                child: Text(
                  slot.labelOf(context),
                  style: context.sectionTitleStyle,
                ),
              ),
            ),
            const SizedBox(width: OPSpace.md),
            // Takes the rest of the row so the text sits at its right edge.
            Expanded(
              flex: 2,
              child: Text(
                wearing == null
                    ? context.l10n.outfitNoneOn
                    : context.l10n.outfitWearing(wearing.title),
                textAlign: TextAlign.end,
                style: context.text.bodySmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: OPSpace.lg),
        if (pieces.isEmpty)
          Text(
            context.l10n.outfitNoPieces,
            style: context.text.bodyMedium?.copyWith(color: context.op.muted),
          ),
        LayoutBuilder(
          builder: (context, constraints) {
            const gap = OPSpace.lg;
            final columns = (constraints.maxWidth / 170).floor().clamp(2, 4);
            final width =
                (constraints.maxWidth - gap * (columns - 1)) / columns;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final piece in pieces)
                  SizedBox(
                    width: width,
                    child: PieceTile(
                      piece: piece,
                      selected: outfit.contains(piece),
                      onTap: () => onTap(piece),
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

/// One slot's pieces in a sideways row, for phones.
class _PieceRail extends StatelessWidget {
  const _PieceRail({
    super.key,
    required this.pieces,
    required this.outfit,
    required this.onTap,
  });

  final List<Product> pieces;
  final Outfit outfit;
  final ValueChanged<Product> onTap;

  static const double tileWidth = 124;

  @override
  Widget build(BuildContext context) {
    // Art is square; leave room below it for two lines of text at any scale.
    final textHeight = MediaQuery.textScalerOf(context).scale(56);
    final height = tileWidth + textHeight + 8;
    return SizedBox(
      height: height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: context.gutter),
        itemCount: pieces.length,
        separatorBuilder: (_, _) => const SizedBox(width: OPSpace.md),
        itemBuilder: (context, i) => FadeSlideIn(
          delay: StaggeredList.delayFor(i),
          // Slides in from the end side.
          offset: Offset(
            Directionality.of(context) == TextDirection.rtl
                ? -OPMotion.slideDistance
                : OPMotion.slideDistance,
            0,
          ),
          child: SizedBox(
            width: tileWidth,
            child: PieceTile(
              piece: pieces[i],
              selected: outfit.contains(pieces[i]),
              onTap: () => onTap(pieces[i]),
            ),
          ),
        ),
      ),
    );
  }
}

/// Sticky bar above the bottom navigation: total and "Buy the look".
class _BuyBar extends StatelessWidget {
  const _BuyBar({required this.outfit, required this.onBuy});

  final Outfit outfit;
  final VoidCallback onBuy;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    final t = context.text;
    final l = context.l10n;
    return Container(
      padding: EdgeInsetsDirectional.fromSTEB(
        context.gutter,
        OPSpace.md,
        context.gutter,
        OPSpace.md,
      ),
      decoration: BoxDecoration(
        color: op.card,
        border: Border(top: BorderSide(color: op.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  outfit.isEmpty
                      ? l.outfitNothingOnYet
                      : FormatLook.count(outfit, l),
                  style: t.bodySmall,
                ),
                AnimatedCounter(
                  value: outfit.total,
                  semanticsPrefix: l.outfitWholeLook,
                  style: t.titleLarge!.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          OPButton(
            label: l.outfitBuyTheLook,
            trailingIcon: OPIcons.forward,
            compact: true,
            onPressed: outfit.isEmpty ? null : onBuy,
          ),
        ],
      ),
    );
  }
}

/// First-load placeholder shaped like the page.
class _BuilderSkeleton extends StatelessWidget {
  const _BuilderSkeleton({required this.mobile});

  final bool mobile;

  @override
  Widget build(BuildContext context) {
    if (mobile) {
      return SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.all(context.gutter),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SkeletonBox(width: 200, height: 26),
            SizedBox(height: OPSpace.lg),
            SkeletonBox(height: 360, radius: OPRadius.panel),
            SizedBox(height: OPSpace.lg),
            SkeletonBox(height: 44, radius: 22),
            SizedBox(height: OPSpace.md),
            Row(
              spacing: OPSpace.md,
              children: [
                SkeletonBox(width: 136, height: 190, radius: OPRadius.card),
                SkeletonBox(width: 136, height: 190, radius: OPRadius.card),
              ],
            ),
          ],
        ),
      );
    }
    final desktop = context.isDesktop;
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: PageContainer(
        padding: const EdgeInsets.symmetric(vertical: OPSpace.xxl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SkeletonBox(width: 120, height: 12),
            const SizedBox(height: OPSpace.md),
            const SkeletonBox(width: 360, height: 40),
            const SizedBox(height: OPSpace.xxl),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBox(
                  width: desktop ? 400 : 300,
                  height: desktop ? 600 : 520,
                  radius: OPRadius.panel,
                ),
                SizedBox(width: desktop ? OPSpace.huge : OPSpace.xxl),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonBox(width: 120, height: 24),
                      SizedBox(height: OPSpace.lg),
                      SkeletonBox(height: 220, radius: OPRadius.card),
                      SizedBox(height: OPSpace.xxl),
                      SkeletonBox(width: 120, height: 24),
                      SizedBox(height: OPSpace.lg),
                      SkeletonBox(height: 220, radius: OPRadius.card),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Sticky model panel (tablet and desktop)
// ---------------------------------------------------------------------------

/// Lays out [sidebar] beside [content] and keeps the sidebar in view while
/// the page scrolls, like CSS `position: sticky; top: 24px;
/// max-height: 100vh; overflow-y: auto`.
///
/// The sidebar pins [top] pixels below the top of the scroll view, so the
/// model never leaves the screen. It is never taller than the visible area:
/// anything that doesn't fit (the look summary on short windows) scrolls
/// inside the sidebar. It never moves past the end of [content].
class _StickySidebar extends StatefulWidget {
  const _StickySidebar({
    required this.scroll,
    required this.sidebar,
    required this.content,
    required this.sidebarWidth,
    required this.gap,
  });

  final _StickyScrollController scroll;
  final Widget sidebar;
  final Widget content;
  final double sidebarWidth;
  final double gap;

  /// Space kept above and below the pinned panel.
  static const double top = OPSpace.xl;
  static const double bottom = OPSpace.xl;

  @override
  State<_StickySidebar> createState() => _StickySidebarState();
}

class _StickySidebarState extends State<_StickySidebar>
    with WidgetsBindingObserver {
  final _rowKey = GlobalKey();
  final _sidebarKey = GlobalKey();
  final _shift = ValueNotifier<double>(0);

  /// Height of the page's scroll view, measured after layout.
  double? _viewportHeight;

  @override
  void initState() {
    super.initState();
    widget.scroll.addListener(_update);
    widget.scroll.sticky = this;
    WidgetsBinding.instance.addObserver(this);
    _updateAfterLayout();
  }

  @override
  void didUpdateWidget(covariant _StickySidebar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scroll != widget.scroll) {
      oldWidget.scroll.removeListener(_update);
      if (oldWidget.scroll.sticky == this) oldWidget.scroll.sticky = null;
      widget.scroll.addListener(_update);
      widget.scroll.sticky = this;
    }
    // Pieces added or removed change the panel and list heights.
    _updateAfterLayout();
  }

  @override
  void didChangeMetrics() => _updateAfterLayout();

  void _updateAfterLayout() {
    WidgetsBinding.instance.addPostFrameCallback((_) => _update());
  }

  void _update() {
    if (!mounted || !widget.scroll.hasClients) return;
    final viewport = widget.scroll.position.context.notificationContext
        ?.findRenderObject();
    final row = _rowKey.currentContext?.findRenderObject();
    final panel = _sidebarKey.currentContext?.findRenderObject();
    if (viewport is! RenderBox ||
        row is! RenderBox ||
        panel is! RenderBox ||
        !viewport.hasSize ||
        !row.hasSize ||
        !panel.hasSize ||
        !row.attached) {
      return;
    }

    // Cap the sidebar at the visible height (only changes on resize).
    final height = viewport.size.height;
    if (_viewportHeight != height) {
      setState(() => _viewportHeight = height);
      _updateAfterLayout();
      return;
    }

    // Where the top of the row is, relative to the top of the scroll view.
    // The panel's own translation is not included: the row is its parent.
    final rowTop = row.localToGlobal(Offset.zero, ancestor: viewport).dy;
    final travel = math.max(0.0, row.size.height - panel.size.height);
    final shift = (_StickySidebar.top - rowTop).clamp(0.0, travel);
    if ((shift - _shift.value).abs() > 0.1) _shift.value = shift;
  }

  /// Page scroll offset that reveals [object], if it is inside the sidebar.
  ///
  /// The sidebar is pinned and never taller than the visible area, so the
  /// whole of it is on screen whenever it is pinned. To reveal something in
  /// it, scroll just far enough for the sidebar to pin. Returns null for
  /// anything outside the sidebar (normal scrolling applies).
  double? revealOffsetFor(RenderObject object) {
    final panel = _sidebarKey.currentContext?.findRenderObject();
    if (panel is! RenderBox || !panel.attached || !widget.scroll.hasClients) {
      return null;
    }
    RenderObject? node = object;
    while (node != null && node != panel) {
      node = node.parent;
    }
    if (node == null) return null;

    final position = widget.scroll.position;
    final viewport = position.context.notificationContext?.findRenderObject();
    if (viewport is! RenderBox || !viewport.hasSize) return null;
    final panelTop = panel.localToGlobal(Offset.zero, ancestor: viewport).dy;
    return position.pixels + (panelTop - _StickySidebar.top);
  }

  @override
  void dispose() {
    widget.scroll.removeListener(_update);
    if (widget.scroll.sticky == this) widget.scroll.sticky = null;
    WidgetsBinding.instance.removeObserver(this);
    _shift.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Same structure every frame (only the limit changes once the visible
    // height is known), so nothing inside the sidebar is rebuilt from scratch.
    final viewportHeight = _viewportHeight;
    final sidebar = ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: viewportHeight == null
            ? double.infinity
            : math.max(
                240.0,
                viewportHeight - _StickySidebar.top - _StickySidebar.bottom,
              ),
      ),
      child: SingleChildScrollView(primary: false, child: widget.sidebar),
    );

    return Row(
      key: _rowKey,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: widget.sidebarWidth,
          child: ValueListenableBuilder<double>(
            valueListenable: _shift,
            child: KeyedSubtree(key: _sidebarKey, child: sidebar),
            builder: (context, shift, child) =>
                Transform.translate(offset: Offset(0, shift), child: child),
          ),
        ),
        SizedBox(width: widget.gap),
        Expanded(child: widget.content),
      ],
    );
  }
}

/// The Outfit Builder's page scroll controller. While a [_StickySidebar] is
/// on the page, revealing something inside the pinned sidebar (for example
/// when keyboard focus moves to "Save look") scrolls so the sidebar pins,
/// instead of assuming the sidebar scrolls with the page.
class _StickyScrollController extends ScrollController {
  _StickySidebarState? sticky;

  @override
  ScrollPosition createScrollPosition(
    ScrollPhysics physics,
    ScrollContext context,
    ScrollPosition? oldPosition,
  ) => _StickyScrollPosition(
    this,
    physics: physics,
    context: context,
    initialPixels: initialScrollOffset,
    keepScrollOffset: keepScrollOffset,
    oldPosition: oldPosition,
    debugLabel: debugLabel,
  );
}

class _StickyScrollPosition extends ScrollPositionWithSingleContext {
  _StickyScrollPosition(
    this.owner, {
    required super.physics,
    required super.context,
    super.initialPixels,
    super.keepScrollOffset,
    super.oldPosition,
    super.debugLabel,
  });

  final _StickyScrollController owner;

  @override
  Future<void> ensureVisible(
    RenderObject object, {
    double alignment = 0.0,
    Duration duration = Duration.zero,
    Curve curve = Curves.ease,
    ScrollPositionAlignmentPolicy alignmentPolicy =
        ScrollPositionAlignmentPolicy.explicit,
    RenderObject? targetRenderObject,
  }) {
    final target = owner.sticky?.revealOffsetFor(targetRenderObject ?? object);
    if (target == null) {
      return super.ensureVisible(
        object,
        alignment: alignment,
        duration: duration,
        curve: curve,
        alignmentPolicy: alignmentPolicy,
        targetRenderObject: targetRenderObject,
      );
    }
    final offset = target.clamp(minScrollExtent, maxScrollExtent);
    if ((offset - pixels).abs() < 0.5) return Future<void>.value();
    if (duration == Duration.zero) {
      jumpTo(offset);
      return Future<void>.value();
    }
    return animateTo(offset, duration: duration, curve: curve);
  }
}
