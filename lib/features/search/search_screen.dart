import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/market.dart';
import '../../app/motion.dart';
import '../../app/router.dart';
import '../../app/theme.dart';
import '../../app/tokens.dart';
import '../../data/site_content.dart';
import '../../data/models/product.dart';
import '../../data/product_list.dart';
import '../../data/providers.dart';
import '../../data/search.dart';
import '../../data/search_history.dart';
import '../../l10n/l10n.dart';
import '../../l10n/labels.dart';
import '../../services/product_service.dart';
import '../../ui/components/components.dart';
import '../compare/compare_tray.dart';
import 'search_filters.dart';

/// Search across Amazon.com.tr, Trendyol and Shein: live results, category /
/// gender / store / deal filters, sorting, and ticking 2–3 products to
/// compare.
///
/// Browsing (nothing typed) reads the database a page at a time, filtered
/// and sorted there. A typed search matches words, which the database
/// can't do, so it runs on the whole catalogue in the app and shows
/// [ProductService.pageSize] results at a time.
///
/// With a [category] it is that section's page ("Women"): a chip row of its
/// subcategories, a "Best sellers" row, then the grid.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({
    super.key,
    required this.query,
    this.category,
    this.subcategory,
  });

  /// The query from `?q=`.
  final String query;

  /// The category from `?category=`. Null shows every category.
  final ProductCategory? category;

  /// The subcategory from `?sub=`. Null shows the whole section.
  final Subcategory? subcategory;

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  late final _controller = TextEditingController(text: widget.query);
  late String _typed = widget.query;
  SearchFilters _filters = const SearchFilters();

  /// How many typed-search results are shown; "Show more" adds a page.
  int _shown = ProductService.pageSize;

  @override
  void initState() {
    super.initState();
    _remember(widget.query);
  }

  /// Every search that opens this screen, from here, the header or a link,
  /// goes into the recent list. Done after the frame so it never changes a
  /// provider mid-build.
  void _remember(String query) {
    if (query.trim().isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(recentSearchesProvider.notifier).add(query);
    });
  }

  @override
  void didUpdateWidget(covariant SearchScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.query != widget.query) _remember(widget.query);
    // A new search from the header or a link replaces what was typed.
    if (oldWidget.query != widget.query && widget.query != _typed) {
      _controller.text = widget.query;
      _typed = widget.query;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit(String q) {
    setState(() {
      _typed = q.trim();
      _shown = ProductService.pageSize;
    });
    // A new search stays inside the chosen section and subcategory.
    context.go(
      Routes.searchFor(
        q,
        category: widget.category,
        subcategory: widget.subcategory,
      ),
    );
  }

  void _searchFor(String q) {
    _controller.text = q;
    _submit(q);
  }

  /// The section and subcategory live in the link, so Back and shared links
  /// keep them. Changing section drops the subcategory.
  void _setFilters(SearchFilters f) {
    final sub = f.category == widget.category ? f.subcategory : null;
    setState(() {
      _filters = f.copyWith(subcategory: () => sub);
      _shown = ProductService.pageSize;
    });
    if (f.category != widget.category || sub != widget.subcategory) {
      context.go(
        Routes.searchFor(_typed, category: f.category, subcategory: sub),
      );
    }
  }

  void _setCategory(ProductCategory? c) =>
      _setFilters(_filters.copyWith(category: () => c));

  void _setSubcategory(Subcategory? s) => _setFilters(
    _filters.copyWith(category: () => widget.category, subcategory: () => s),
  );

  @override
  Widget build(BuildContext context) {
    final filters = _filters.copyWith(
      category: () => widget.category,
      subcategory: () => widget.subcategory,
    );
    final section = widget.category;
    final mobile = context.isMobile;
    final desktop = context.isDesktop;
    final browsing = _typed.isEmpty;

    // Browsing: a page at a time from the database, plus the total.
    final list = browsing ? ref.watch(productListProvider(filters)) : null;
    final total = browsing ? ref.watch(productCountProvider(filters)) : null;
    // Typed search: the whole catalogue, matched here.
    final all = browsing ? null : ref.watch(productsProvider);

    final List<Product>? matched = all?.value == null
        ? null
        : ProductSearch.match(
            all!.value!,
            _typed,
            collections: ref.watch(collectionsProvider).value ?? const [],
          );
    final searchResults = matched == null
        ? const <Product>[]
        : ProductSearch.apply(matched, filters);

    final bool loading;
    final bool failed;
    final List<Product> shown;
    final bool hasMore;
    final bool loadingMore;
    final bool moreFailed;
    final int? count;
    if (list != null) {
      final state = list.value;
      loading = state == null && !list.hasError;
      failed = state == null && list.hasError;
      shown = state?.items ?? const [];
      hasMore = state?.hasMore ?? false;
      loadingMore = state?.loadingMore ?? false;
      moreFailed = state?.moreError != null;
      count = total?.value;
    } else {
      loading = matched == null && !(all?.hasError ?? false);
      failed = matched == null && (all?.hasError ?? false);
      shown = searchResults.take(_shown).toList();
      hasMore = searchResults.length > _shown;
      loadingMore = false;
      moreFailed = false;
      count = matched == null ? null : searchResults.length;
    }
    // What shoppers look for, and what finds nothing (Admin → Reports).
    if (widget.query.trim().isNotEmpty && count != null) {
      final results = count;
      final category = filters.category?.name;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ref
              .read(analyticsProvider)
              .search(widget.query, results, category: category);
        }
      });
    }

    void retry() {
      if (browsing) {
        ref.invalidate(productListProvider(filters));
        ref.invalidate(productCountProvider(filters));
      } else {
        ref.invalidate(fetchedProductsProvider);
      }
    }

    void showMore() {
      if (browsing) {
        ref.read(productListProvider(filters).notifier).loadMore();
      } else {
        setState(() => _shown += ProductService.pageSize);
      }
    }

    final trayVisible = ref.watch(compareSelectionProvider).isNotEmpty;

    // Section pages open with the section's (or subcategory's) best sellers.
    final bestSellers = section != null && browsing
        ? ref
                  .watch(
                    bestSellersProvider(
                      SearchFilters(
                        category: section,
                        subcategory: widget.subcategory,
                      ),
                    ),
                  )
                  .value ??
              const <Product>[]
        : const <Product>[];

    final heading = _Heading(
      query: _typed,
      category: widget.category,
      subcategory: widget.subcategory,
      count: count ?? shown.length,
      loading: loading || (count == null && !failed),
    );

    final toolbar = _Toolbar(
      filters: filters,
      showFilterButton: !desktop,
      onChanged: _setFilters,
      onOpenFilters: () => showSearchFilters(
        context,
        filters: filters,
        matched: matched,
        onApply: _setFilters,
      ),
    );

    final grid = ShimmerReveal(
      loading: loading,
      placeholder: const ProductGridSkeleton(),
      child: failed
          ? _LoadError(onRetry: retry)
          : shown.isEmpty
          ? _NoResults(
              query: _typed,
              filtered: filters.narrowing,
              onClearFilters: () => _setFilters(filters.cleared()),
              onSuggestion: _searchFor,
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ResponsiveGrid(
                  keyPrefix:
                      'search-$_typed-${widget.category?.name}-'
                      '${widget.subcategory?.name}-${_filters.hashCode}',
                  itemCount: shown.length,
                  minTileWidth: mobile
                      ? OPGrid.minTileWidthMobile
                      : OPGrid.minTileWidth,
                  itemBuilder: (context, i) =>
                      ComparableProductCard(product: shown[i]),
                ),
                if (hasMore || moreFailed)
                  _ShowMore(
                    shown: shown.length,
                    total: count,
                    loading: loadingMore,
                    failed: moreFailed,
                    onPressed: showMore,
                  ),
              ],
            ),
    );

    final resultsColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_typed.isEmpty && section == null) ...[
          _Suggestions(onTap: _searchFor),
          SizedBox(height: mobile ? OPSpace.xl : OPSpace.xxl),
        ],
        if (bestSellers.isNotEmpty) ...[
          _BestSellersRow(
            key: ValueKey('best-${section?.name}-${widget.subcategory?.name}'),
            title: context.l10n.searchBestSellersIn(
              widget.subcategory == null
                  ? section!.labelOf(context)
                  : widget.subcategory!.labelOf(context),
            ),
            products: bestSellers,
          ),
          SizedBox(height: mobile ? OPSpace.xl : OPSpace.xxl),
          Text(
            context.l10n.searchAllOf(
              widget.subcategory == null
                  ? section!.labelOf(context)
                  : widget.subcategory!.labelOf(context),
            ),
            style: context.text.titleLarge,
          ),
          const SizedBox(height: OPSpace.md),
        ],
        toolbar,
        const SizedBox(height: OPSpace.xl),
        grid,
        // A search also offers the same words on AliExpress, through
        // OnePress's affiliate link.
        if (_typed.isNotEmpty && !loading && !failed) ...[
          SizedBox(height: mobile ? OPSpace.xl : OPSpace.xxl),
          AliExpressSearchCard(
            key: ValueKey('aliexpress-$_typed'),
            query: _typed,
          ),
        ],
        // The East Africa shop has no Amazon products of its own, so a
        // search also offers the same words on Amazon.com.
        if (currentMarket == Market.eastAfrica &&
            _typed.isNotEmpty &&
            !loading &&
            !failed) ...[
          const SizedBox(height: OPSpace.lg),
          AmazonSearchCard(key: ValueKey('amazon-$_typed'), query: _typed),
        ],
      ],
    );

    final page = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (mobile) ...[
          OPSearchField(
            controller: _controller,
            autofocus: widget.query.isEmpty,
            onChanged: (q) => setState(() {
              _typed = q.trim();
              _shown = ProductService.pageSize;
            }),
            onSubmitted: _submit,
          ),
          const SizedBox(height: OPSpace.xl),
        ],
        heading,
        const SizedBox(height: OPSpace.lg),
        CategoryChips(
          selected: widget.category,
          onChanged: _setCategory,
          scrollable: mobile,
        ),
        if (section != null) ...[
          const SizedBox(height: OPSpace.md),
          FadeSlideIn(
            key: ValueKey('subs-${section.name}'),
            child: SubcategoryChips(
              section: section,
              selected: widget.subcategory,
              onChanged: _setSubcategory,
              scrollable: mobile,
            ),
          ),
        ],
        SizedBox(height: mobile ? OPSpace.lg : OPSpace.xl),
        if (desktop)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 248,
                child: FadeSlideIn(
                  child: SearchFilterPanel(
                    filters: filters,
                    matched: matched,
                    onChanged: _setFilters,
                  ),
                ),
              ),
              const SizedBox(width: OPSpace.xxl),
              Expanded(child: resultsColumn),
            ],
          )
        else
          resultsColumn,
      ],
    );

    final scroll = SingleChildScrollView(
      child: Column(
        children: [
          PageContainer(
            padding: EdgeInsets.only(
              top: mobile ? OPSpace.md : OPSpace.xxl,
              bottom:
                  (mobile ? OPSpace.xl : OPSpace.huge) +
                  (trayVisible ? CompareTray.reservedHeightFor(context) : 0),
            ),
            child: page,
          ),
          if (!mobile) const SiteFooter(),
        ],
      ),
    );

    final body = Stack(
      children: [
        Positioned.fill(child: scroll),
        PositionedDirectional(
          start: context.gutter,
          end: context.gutter,
          bottom: mobile ? OPSpace.md : OPSpace.xl,
          child: const Center(child: CompareTray()),
        ),
      ],
    );

    if (mobile) {
      return Scaffold(body: SafeArea(bottom: false, child: body));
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
}

class _Heading extends StatelessWidget {
  const _Heading({
    required this.query,
    required this.category,
    required this.subcategory,
    required this.count,
    required this.loading,
  });

  final String query;
  final ProductCategory? category;
  final Subcategory? subcategory;
  final int count;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    final l = context.l10n;
    final place = subcategory != null
        ? l.searchPlaceSubcategory(
            category!.labelOf(context),
            subcategory!.labelOf(context),
          )
        : category?.labelOf(context);
    final title = query.isNotEmpty
        ? place == null
              ? l.searchTitleQuery(query)
              : l.searchTitleQueryIn(query, place)
        : place ?? l.searchTitleAll;
    final summary = loading
        ? l.searchSearching
        : query.isEmpty
        ? place == null
              ? l.searchSummaryBrowse(count)
              : l.searchSummaryBrowseIn(count, place)
        : place == null
        ? l.searchSummaryResults(count)
        : l.searchSummaryResultsIn(count, place);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Eyebrow(
          category != null && query.isEmpty ? l.searchEyebrowShop : l.navSearch,
        ),
        const SizedBox(height: OPSpace.sm),
        Semantics(
          header: true,
          child: Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: context.pageTitleStyle,
          ),
        ),
        const SizedBox(height: OPSpace.sm),
        Semantics(
          liveRegion: true,
          child: Text(
            summary,
            style: context.text.bodyMedium!.copyWith(color: op.muted),
          ),
        ),
      ],
    );
  }
}

/// Recent and popular searches, shown before anything is typed.
class _Suggestions extends ConsumerWidget {
  const _Suggestions({required this.onTap});

  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recent = ref.watch(recentSearchesProvider);
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (recent.isNotEmpty) ...[
          Row(
            children: [
              Expanded(child: Eyebrow(l.searchRecent)),
              OPButton(
                label: l.searchClear,
                variant: OPButtonVariant.ghost,
                compact: true,
                semanticLabel: l.searchClearRecent,
                onPressed: () =>
                    ref.read(recentSearchesProvider.notifier).clear(),
              ),
            ],
          ),
          const SizedBox(height: OPSpace.sm),
          Wrap(
            spacing: OPSpace.sm,
            runSpacing: OPSpace.sm,
            children: [
              for (final s in recent)
                OPChip(
                  label: s,
                  icon: OPIcons.history,
                  dense: true,
                  onTap: () => onTap(s),
                  onRemove: () =>
                      ref.read(recentSearchesProvider.notifier).remove(s),
                  semanticLabel: l.searchAgain(s),
                ),
            ],
          ),
          const SizedBox(height: OPSpace.xl),
        ],
        Eyebrow(l.searchPopular),
        const SizedBox(height: OPSpace.md),
        Wrap(
          spacing: OPSpace.sm,
          runSpacing: OPSpace.sm,
          children: [
            for (final s in ProductSearch.popular)
              OPChip(
                label: popularSearchLabel(context, s),
                icon: OPIcons.search,
                dense: true,
                onTap: () => onTap(s),
              ),
          ],
        ),
      ],
    );
  }
}

/// Filters button (phones and tablets), active filter chips, and sort.
class _Toolbar extends StatelessWidget {
  const _Toolbar({
    required this.filters,
    required this.showFilterButton,
    required this.onChanged,
    required this.onOpenFilters,
  });

  final SearchFilters filters;
  final bool showFilterButton;
  final ValueChanged<SearchFilters> onChanged;
  final VoidCallback onOpenFilters;

  @override
  Widget build(BuildContext context) {
    final f = filters;
    final l = context.l10n;
    final active = <Widget>[
      if (f.category != null)
        OPChip(
          label: f.category!.labelOf(context),
          selected: true,
          dense: true,
          semanticLabel: l.searchCategoryChip(f.category!.labelOf(context)),
          onRemove: () => onChanged(f.copyWith(category: () => null)),
        ),
      if (f.subcategory != null)
        OPChip(
          label: f.subcategory!.labelOf(context),
          selected: true,
          dense: true,
          semanticLabel: l.searchSubcategoryChip(
            f.subcategory!.labelOf(context),
          ),
          onRemove: () => onChanged(f.copyWith(subcategory: () => null)),
        ),
      for (final s in f.stores)
        OPChip(
          label: s.label,
          selected: true,
          dense: true,
          semanticLabel: l.searchStoreChip(s.label),
          onRemove: () =>
              onChanged(f.copyWith(stores: {...f.stores}..remove(s))),
        ),
      if (f.onSaleOnly)
        OPChip(
          label: l.searchOnSale,
          selected: true,
          dense: true,
          onRemove: () => onChanged(f.copyWith(onSaleOnly: false)),
        ),
    ];

    final filterButton = OPChip(
      label: f.activeCount == 0
          ? l.searchFilters
          : l.searchFiltersCount(f.activeCount),
      icon: OPIcons.filter,
      dense: true,
      onTap: onOpenFilters,
    );

    final sort = SortMenu(
      value: f.sort,
      onChanged: (s) => onChanged(f.copyWith(sort: s)),
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Wrap(
            spacing: OPSpace.sm,
            runSpacing: OPSpace.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (showFilterButton) filterButton,
              ...active,
              if (active.length > 1)
                OPButton(
                  label: l.searchClearAll,
                  variant: OPButtonVariant.ghost,
                  compact: true,
                  onPressed: () => onChanged(f.cleared()),
                ),
            ],
          ),
        ),
        const SizedBox(width: OPSpace.sm),
        sort,
      ],
    );
  }
}

class _NoResults extends StatelessWidget {
  const _NoResults({
    required this.query,
    required this.filtered,
    required this.onClearFilters,
    required this.onSuggestion,
  });

  final String query;
  final bool filtered;
  final VoidCallback onClearFilters;
  final ValueChanged<String> onSuggestion;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: OPSpace.xxxl),
      child: Column(
        children: [
          EmptyState(
            icon: OPIcons.search,
            title: filtered
                ? l.searchNoMatchTitle
                : l.searchNoResultsTitle(query),
            message: filtered
                ? l.searchNoMatchMessage
                : l.searchNoResultsMessage,
            actionLabel: filtered
                ? l.searchClearFilters
                : l.searchBrowseEverything,
            onAction: filtered ? onClearFilters : () => onSuggestion(''),
          ),
          if (!filtered) ...[
            const SizedBox(height: OPSpace.xl),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: OPSpace.sm,
              runSpacing: OPSpace.sm,
              children: [
                for (final s in ProductSearch.popular.take(4))
                  OPChip(
                    label: popularSearchLabel(context, s),
                    dense: true,
                    onTap: () => onSuggestion(s),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// A sideways row of the section's most-bought products, shown above the
/// grid on every section page.
class _BestSellersRow extends StatelessWidget {
  const _BestSellersRow({
    super.key,
    required this.title,
    required this.products,
  });

  final String title;
  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    final mobile = context.isMobile;
    final cardWidth = mobile ? 164.0 : 200.0;
    // Cards slide in from the end side: the right, or the left in RTL.
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FadeSlideIn(
          child: SectionHeader(
            title: title,
            subtitle: context.l10n.searchBestSellersSubtitle,
          ),
        ),
        const SizedBox(height: OPSpace.lg),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: mobile ? OPSpace.lg : OPSpace.xl,
            children: [
              for (var i = 0; i < products.length; i++)
                FadeSlideIn(
                  key: ValueKey('best-${products[i].id}'),
                  delay: StaggeredList.delayFor(i, maxStaggered: 5),
                  offset: Offset(
                    rtl ? -OPMotion.slideDistance : OPMotion.slideDistance,
                    0,
                  ),
                  child: SizedBox(
                    width: cardWidth,
                    child: ProductCard(
                      product: products[i],
                      rank: i + 1,
                      onTap: () => openProduct(context, products[i]),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The list couldn't be read (offline, or the database said no).
class _LoadError extends StatelessWidget {
  const _LoadError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: OPSpace.xxxl),
      child: EmptyState(
        icon: OPIcons.store,
        title: l.searchLoadErrorTitle,
        message: l.searchLoadErrorMessage,
        actionLabel: l.commonTryAgain,
        onAction: onRetry,
      ),
    );
  }
}

/// "Showing 20 of 48" and the button that loads the next page. The next
/// page also loads by itself as the shopper scrolls near it, so a list
/// shows everything without pressing anything; the button stays for
/// keyboards, screen readers and a failed load.
class _ShowMore extends StatefulWidget {
  const _ShowMore({
    required this.shown,
    required this.total,
    required this.loading,
    required this.failed,
    required this.onPressed,
  });

  final int shown;

  /// Null while the total is still being counted.
  final int? total;
  final bool loading;
  final bool failed;
  final VoidCallback onPressed;

  @override
  State<_ShowMore> createState() => _ShowMoreState();
}

class _ShowMoreState extends State<_ShowMore> {
  /// How far below the window's bottom edge the button may be when the next
  /// page starts loading.
  static const _lead = 900.0;

  ScrollPosition? _position;

  /// [_ShowMore.shown] when the next page was last asked for by scrolling:
  /// each page is asked for once.
  int? _askedAt;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final position = Scrollable.maybeOf(context)?.position;
    if (position != _position) {
      _position?.removeListener(_check);
      _position = position?..addListener(_check);
    }
    _checkAfterLayout();
  }

  @override
  void didUpdateWidget(_ShowMore old) {
    super.didUpdateWidget(old);
    _checkAfterLayout();
  }

  @override
  void dispose() {
    _position?.removeListener(_check);
    super.dispose();
  }

  void _checkAfterLayout() =>
      WidgetsBinding.instance.addPostFrameCallback((_) => _check());

  /// Loads the next page once the button is within [_lead] of the window.
  void _check() {
    if (!mounted || widget.loading || widget.failed) return;
    if (_askedAt == widget.shown) return;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return;
    final top = box.localToGlobal(Offset.zero).dy;
    if (top > MediaQuery.sizeOf(context).height + _lead) return;
    _askedAt = widget.shown;
    // Not during the scroll's own notification: loading rebuilds the page.
    Future.microtask(() {
      if (mounted) widget.onPressed();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final muted = context.text.bodySmall!.copyWith(color: context.op.muted);
    return Padding(
      padding: const EdgeInsets.only(top: OPSpace.xxl),
      child: Column(
        children: [
          if (widget.failed)
            Semantics(
              liveRegion: true,
              child: Text(l.searchLoadMoreError, style: muted),
            )
          else if (widget.total != null)
            Text(l.searchShowingOf(widget.shown, widget.total!), style: muted),
          const SizedBox(height: OPSpace.md),
          OPButton(
            label: widget.failed ? l.commonTryAgain : l.searchShowMore,
            variant: OPButtonVariant.secondary,
            state: widget.loading ? OPButtonState.loading : OPButtonState.idle,
            onPressed: widget.loading ? null : widget.onPressed,
          ),
        ],
      ),
    );
  }
}
