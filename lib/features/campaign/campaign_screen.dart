import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../app/theme.dart';
import '../../app/tokens.dart';
import '../../data/models/product.dart';
import '../../data/preferences.dart';
import '../../data/providers.dart';
import '../../data/site_content.dart';
import '../../l10n/l10n.dart';
import '../../ui/components/components.dart';

/// A campaign landing page (/c/{slug}) from Admin → Campaigns: banner,
/// title, text and its products. Shown only between its dates.
class CampaignScreen extends ConsumerWidget {
  const CampaignScreen({super.key, required this.slug});
  final String slug;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final campaign = ref.watch(campaignProvider(slug));
    final lang = ref.watch(preferencesProvider.select((p) => p.language.code));
    final products = ref.watch(productsProvider).value ?? const <Product>[];
    final mobile = context.isMobile;

    Widget body;
    if (!campaign.hasValue) {
      body = const Center(child: CircularProgressIndicator());
    } else if (campaign.value == null) {
      body = Center(
        child: EmptyState(
          icon: OPIcons.store,
          title: l.siteCampaignEndedTitle,
          message: l.siteCampaignEndedBody,
          actionLabel: l.homeSeeAll,
          onAction: () => context.go(Routes.searchFor('trending')),
        ),
      );
    } else {
      final c = campaign.value!;
      final byId = {for (final p in products) p.id: p};
      final items = [
        for (final id in (c['productIds'] as List?) ?? const []) ?byId['$id'],
      ];
      final banner = '${c['banner'] ?? ''}';
      final subtitle = pick(c['subtitle'], lang);
      body = CustomScrollView(
        slivers: [
          if (banner.startsWith('http'))
            SliverToBoxAdapter(
              child: PageContainer(
                padding: const EdgeInsets.only(top: OPSpace.xl),
                child: ClipRRect(
                  borderRadius: OPRadius.cardAll,
                  child: AspectRatio(
                    aspectRatio: mobile ? 16 / 9 : 3,
                    child: Image.network(
                      banner,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) =>
                          ColoredBox(color: context.op.tint),
                    ),
                  ),
                ),
              ),
            ),
          SliverToBoxAdapter(
            child: PageContainer(
              padding: const EdgeInsets.symmetric(vertical: OPSpace.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      pick(c['title'], lang),
                      style: context.pageTitleStyle,
                    ),
                  ),
                  if (subtitle.isNotEmpty) ...[
                    const SizedBox(height: OPSpace.md),
                    Text(
                      subtitle,
                      style: context.text.bodyLarge!.copyWith(
                        color: context.op.muted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: PageContainer(
              child: LayoutBuilder(
                builder: (context, box) {
                  final columns = OPGrid.columnsFor(box.maxWidth);
                  final width =
                      (box.maxWidth - OPSpace.lg * (columns - 1)) / columns;
                  return Wrap(
                    spacing: OPSpace.lg,
                    runSpacing: OPSpace.xl,
                    children: [
                      for (final p in items)
                        SizedBox(
                          width: width,
                          child: ProductCard(
                            product: p,
                            onTap: () => openProduct(context, p),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: OPSpace.huge)),
          if (!mobile) const SliverToBoxAdapter(child: SiteFooter()),
        ],
      );
    }
    if (mobile) return Scaffold(appBar: AppBar(), body: body);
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
