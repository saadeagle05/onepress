import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/motion.dart';
import '../../app/router.dart';
import '../../app/theme.dart';
import '../../app/tokens.dart';
import '../../data/models/collection.dart';
import '../../data/models/outfit.dart';
import '../../data/models/product.dart';
import '../../data/preferences.dart';
import '../../data/providers.dart';
import '../../data/site_content.dart';
import '../../l10n/l10n.dart';
import '../../l10n/labels.dart';
import '../../ui/components/components.dart';
import 'home_admin_sections.dart';
import 'home_sections.dart';

/// Home sections in their default order (Admin → Home page can change it).
const homeSectionOrder = [
  'banners',
  'featured',
  'coupons',
  'trending',
  'collections',
  'forYou',
];

/// Home: hero with the dressed model, trending and
/// a short "For you" grid. Desktop and mobile layouts.
///
/// Trending and For you come from [shuffledProductsProvider], so each visit
/// shows a different mix.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  ProductCategory? _category;

  /// How many trending products the rail holds.
  static const _trendingCount = 12;

  void _setCategory(ProductCategory? category) =>
      setState(() => _category = category);

  List<Product> _inCategory(List<Product> products) => _category == null
      ? products
      : products.where((p) => p.category == _category).toList();

  @override
  Widget build(BuildContext context) {
    final products = ref.watch(shuffledProductsProvider);
    final collections = ref.watch(collectionsProvider);
    final featured = ref.watch(featuredOutfitProvider);
    final ready =
        products.hasValue && collections.hasValue && featured.hasValue;
    final mobile = context.isMobile;
    final l = context.l10n;

    // The catalogue couldn't be read (offline, or the database said no):
    // say so, instead of loading forever.
    final failed = !ready && products.hasError;
    final Widget body = failed
        ? Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: OPSpace.xxxl),
              child: EmptyState(
                icon: OPIcons.store,
                title: l.searchLoadErrorTitle,
                message: l.searchLoadErrorMessage,
                actionLabel: l.commonTryAgain,
                onAction: () => ref.invalidate(fetchedProductsProvider),
              ),
            ),
          )
        : ShimmerReveal(
            loading: !ready,
            placeholder: _HomeSkeleton(mobile: mobile),
            child: ready
                ? _content(
                    context,
                    products: products.value!,
                    collections: collections.value!,
                    featured: featured.value!,
                  )
                : const SizedBox.shrink(),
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

  Widget _content(
    BuildContext context, {
    required List<Product> products,
    required List<ProductCollection> collections,
    required Outfit featured,
  }) {
    final mobile = context.isMobile;
    final gap = mobile ? 44.0 : 72.0;
    final l = context.l10n;
    final categoryName = _category?.labelOf(context);

    // [products] is already shuffled for this visit, so these change every
    // time the app opens.
    final trending = _inCategory(products.where((p) => p.trending).toList())
        .take(_trendingCount)
        .toList();
    final drops = products.where((p) => p.priceDropped).toList();
    // Two rows of things not already shown above. "See all" has the rest.
    final shownAbove = {...trending};
    final forYou = _inCategory(products)
        .where((p) => !shownAbove.contains(p))
        .take(_ForYouGrid.columnsFor(context) * 2)
        .toList();
    final home = ref.watch(homeContentProvider).value ?? const {};
    final lang = ref.watch(preferencesProvider.select((p) => p.language.code));
    final banners = [
      for (final b in (home['banners'] as List?) ?? const [])
        if (b is Map && isLive(Map<String, dynamic>.from(b), 'end'))
          Map<String, dynamic>.from(b),
    ];
    final coupons = ref.watch(liveCouponsProvider).value ?? const [];
    final byId = {for (final p in products) p.id: p};
    final featuredProducts = _inCategory([
      for (final id in (home['featuredIds'] as List?) ?? const []) ?byId['$id'],
    ]);
    // Collections stay off until switched on in the admin.
    final hidden = ((home['hiddenSections'] as List?) ?? const ['collections'])
        .toSet();
    final sections = [
      ...((home['sections'] as List?) ?? const [])
          .map((s) => '$s')
          .where(homeSectionOrder.contains),
      ...homeSectionOrder.where(
        (s) => !((home['sections'] as List?) ?? const []).contains(s),
      ),
    ].where((s) => !hidden.contains(s)).toList();
    final seeAll = _category == null
        ? Routes.search
        : Routes.searchCategory(_category!);

    Widget header(
      String title, {
      String? subtitle,
      String? action,
      VoidCallback? onAction,
      Widget? trailing,
    }) => RevealOnScroll(
      child: PageContainer(
        child: SectionHeader(
          title: title,
          subtitle: subtitle,
          actionLabel: action,
          onAction: onAction,
          trailing: trailing,
        ),
      ),
    );

    SliverToBoxAdapter box(Widget child) => SliverToBoxAdapter(child: child);

    return CustomScrollView(
      slivers: [
        if (mobile) ...[
          box(
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                context.gutter,
                OPSpace.sm,
                // Line the bell glyph up with the search bar's end edge.
                context.gutter - OPSize.iconButtonInset,
                0,
              ),
              child: Row(
                children: [
                  // The logo takes the free space, so the buttons sit at the end.
                  const Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: OPLogo(size: 32),
                    ),
                  ),
                  const CountryButton(),
                  const LanguageButton(),
                  OPIconButton(
                    icon: OPIcons.bell,
                    tooltip: drops.isEmpty
                        ? l.homePriceDrops
                        : l.homePriceDropsNew(drops.length),
                    showDot: drops.isNotEmpty,
                    onPressed: () => showPriceDrops(context, drops),
                  ),
                ],
              ),
            ),
          ),
          box(
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                context.gutter,
                OPSpace.sm,
                context.gutter,
                OPSpace.lg,
              ),
              child: OPSearchField(
                readOnly: true,
                onTap: () =>
                    context.go(Routes.searchFor('', category: _category)),
              ),
            ),
          ),
          box(
            CategoryChips(
              selected: _category,
              onChanged: _setCategory,
              scrollable: true,
              padding: EdgeInsets.symmetric(horizontal: context.gutter),
            ),
          ),
          box(
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                context.gutter,
                OPSpace.lg,
                context.gutter,
                0,
              ),
              child: FadeSlideIn(child: MobileHeroCard(outfit: featured)),
            ),
          ),
        ] else ...[
          box(
            PageContainer(
              padding: const EdgeInsets.only(top: OPSpace.xl),
              child: CategoryChips(
                selected: _category,
                onChanged: _setCategory,
              ),
            ),
          ),
          box(
            PageContainer(
              padding: const EdgeInsets.only(top: OPSpace.xl),
              child: FadeSlideIn(child: HomeHero(outfit: featured)),
            ),
          ),
        ],

        // The sections, in the order and visibility set in Admin → Home page.
        for (final section in sections)
          ...switch (section) {
            'banners' when banners.isNotEmpty => [
              box(SizedBox(height: gap)),
              box(
                RevealOnScroll(
                  child: HomeBanners(banners: banners, lang: lang),
                ),
              ),
            ],
            'featured' when featuredProducts.isNotEmpty => [
              box(SizedBox(height: gap)),
              box(
                header(l.siteFeaturedTitle, subtitle: l.siteFeaturedSubtitle),
              ),
              box(const SizedBox(height: OPSpace.xl)),
              box(
                RevealOnScroll(child: ProductRail(products: featuredProducts)),
              ),
            ],
            'coupons' when coupons.isNotEmpty => [
              box(SizedBox(height: gap)),
              box(header(l.siteCouponsTitle, subtitle: l.siteCouponsSubtitle)),
              box(const SizedBox(height: OPSpace.xl)),
              box(CouponsRow(coupons: coupons, lang: lang)),
            ],
            'collections' when collections.isNotEmpty && _category == null => [
              box(SizedBox(height: gap)),
              box(
                CollectionsRow(
                  collections: collections,
                  productsById: {for (final p in products) p.id: p},
                ),
              ),
            ],
            'trending' => [
              box(SizedBox(height: gap)),
              box(
                header(
                  l.homeTrendingTitle,
                  subtitle: categoryName == null
                      ? l.homeTrendingSubtitle
                      : l.homeTrendingInCategory(categoryName),
                  action: l.homeSeeAll,
                  onAction: () => context.go(
                    _category == null
                        ? Routes.searchFor('trending')
                        : Routes.searchCategory(_category!),
                  ),
                ),
              ),
              box(const SizedBox(height: OPSpace.xl)),
              box(
                trending.isEmpty
                    ? PageContainer(
                        child: Text(
                          categoryName == null
                              ? l.homeNothingTrendingYet
                              : l.homeNothingTrending(categoryName),
                          style: context.text.bodyMedium!.copyWith(
                            color: context.op.muted,
                          ),
                        ),
                      )
                    : RevealOnScroll(
                        child: ProductRail(
                          key: ValueKey('trending-${_category?.name}'),
                          products: trending,
                        ),
                      ),
              ),
            ],
            'forYou' when forYou.isNotEmpty => [
              box(SizedBox(height: gap)),
              box(
                header(
                  l.homeForYouTitle,
                  subtitle: categoryName == null
                      ? l.homeForYouSubtitle
                      : l.homeMoreInCategory(categoryName),
                  action: l.homeSeeAll,
                  onAction: () => context.go(seeAll),
                ),
              ),
              box(const SizedBox(height: OPSpace.xl)),
              _ForYouGrid(products: forYou),
            ],
            _ => const <Widget>[],
          },
        box(SizedBox(height: gap)),
        box(const NewsletterBox()),
        box(SizedBox(height: gap)),
        box(const SiteFooter()),
      ],
    );
  }
}

/// The grid, built row by row so every card keeps its natural height.
class _ForYouGrid extends StatelessWidget {
  const _ForYouGrid({required this.products});

  final List<Product> products;

  static int columnsFor(BuildContext context) {
    final width = math.min(
      context.screenWidth - context.gutter * 2,
      OPBreakpoints.maxContent,
    );
    return OPGrid.columnsFor(width);
  }

  @override
  Widget build(BuildContext context) {
    final columns = columnsFor(context);
    final rows = (products.length / columns).ceil();
    final gap = context.isMobile ? OPSpace.lg : OPSpace.xl;

    return SliverList.builder(
      itemCount: rows,
      itemBuilder: (context, row) => PageContainer(
        padding: EdgeInsets.only(
          bottom: context.isMobile ? OPSpace.xl : OPSpace.xxl,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: gap,
          children: [
            for (var col = 0; col < columns; col++)
              Expanded(
                child: Builder(
                  builder: (context) {
                    final index = row * columns + col;
                    if (index >= products.length) {
                      return const SizedBox.shrink();
                    }
                    final product = products[index];
                    return FadeSlideIn(
                      key: ValueKey('for-you-$index-${product.id}'),
                      delay: StaggeredList.delayFor(col, maxStaggered: 5),
                      child: ProductCard(
                        product: product,
                        onTap: () => openProduct(context, product),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AspectRatio(aspectRatio: 1, child: SkeletonBox(radius: OPRadius.card)),
        SizedBox(height: 10),
        SkeletonBox(width: 60, height: 10),
        SizedBox(height: 8),
        SkeletonBox(height: 14),
        SizedBox(height: 8),
        SkeletonBox(width: 80),
      ],
    );
  }
}

/// First-load placeholder shaped like the page.
class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton({required this.mobile});

  final bool mobile;

  @override
  Widget build(BuildContext context) {
    final columns = mobile
        ? 2
        : OPGrid.columnsFor(
            math.min(
              context.screenWidth - context.gutter * 2,
              OPBreakpoints.maxContent,
            ),
          );
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: PageContainer(
        padding: const EdgeInsets.symmetric(vertical: OPSpace.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (mobile) ...[
              const SkeletonBox(width: 110, height: 22),
              const SizedBox(height: OPSpace.lg),
              const SkeletonBox(height: 48, radius: 24),
              const SizedBox(height: OPSpace.lg),
            ],
            Row(
              spacing: OPSpace.sm,
              children: [
                for (var i = 0; i < (mobile ? 4 : 8); i++)
                  const Flexible(
                    child: SkeletonBox(width: 76, height: 40, radius: 20),
                  ),
              ],
            ),
            const SizedBox(height: OPSpace.xl),
            SkeletonBox(
              height: mobile ? 260 : 500,
              radius: mobile ? OPRadius.panel : OPRadius.panelLarge,
            ),
            const SizedBox(height: OPSpace.xxxl),
            const SkeletonBox(width: 220, height: 28),
            const SizedBox(height: OPSpace.xl),
            Row(
              spacing: OPSpace.lg,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < columns; i++)
                  const Expanded(child: _SkeletonCard()),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
