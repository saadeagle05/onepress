import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../app/tokens.dart';
import '../../data/models/store.dart';
import '../../l10n/l10n.dart';
import '../../ui/components/components.dart';
import '../core/admin_data.dart';
import '../core/admin_session.dart';
import '../core/csv.dart';
import '../core/files.dart';
import '../core/format.dart';
import '../core/labels.dart';
import '../core/pdf_export.dart';
import '../core/roles.dart';
import '../ui/charts.dart';
import '../ui/date_range.dart';
import '../ui/widgets.dart';

/// Visitors on the site in the last 5 minutes (sessions with a recent
/// `lastSeen`). Re-counted every minute.
final visitorsNowProvider = StreamProvider.autoDispose<int>((ref) async* {
  final db = ref.watch(firestoreProvider);
  Future<int> count() async {
    try {
      final since = Timestamp.fromDate(
        DateTime.now().subtract(const Duration(minutes: 5)),
      );
      final snap = await db
          .collection('sessions')
          .where('lastSeen', isGreaterThanOrEqualTo: since)
          .count()
          .get();
      return snap.count ?? 0;
    } catch (_) {
      return 0;
    }
  }

  yield await count();
  // Recounted every minute; stops when the dashboard closes.
  yield* Stream<void>.periodic(const Duration(minutes: 1))
      .asyncMap((_) => count());
});

class DashboardPage extends ConsumerStatefulWidget {
  const DashboardPage({super.key});

  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage> {
  DayRange _range = DayRange.last(30);
  bool _refreshing = false;

  Future<void> _refresh() async {
    setState(() => _refreshing = true);
    await runWithToast(
      context,
      () => callAdmin(ref, 'adminRefreshStats', {
        'days': _range.days.clamp(1, 90),
      }),
      success: context.l10n.admRefreshed,
    );
    if (mounted) setState(() => _refreshing = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = AdminFormat.of(context);
    final session = ref.watch(adminSessionProvider).value!;
    final stats = ref.watch(statsProvider(_range));
    final month = ref.watch(statsProvider(DayRange.last(30)));
    final products = ref.watch(docsProvider(const DocsQuery('products')));
    final status = ref.watch(docsProvider(const DocsQuery('storeStatus')));
    final now = ref.watch(visitorsNowProvider).value;

    final days = stats.value ?? const <AdminDoc>[];
    final last30 = month.value ?? const <AdminDoc>[];
    final last7 = last30.length >= 7
        ? last30.sublist(last30.length - 7)
        : last30;
    final today = last30.isEmpty ? const AdminDoc('', {}) : last30.last;
    final latest = last30.lastWhere(
      (d) => d.data.isNotEmpty,
      orElse: () => const AdminDoc('', {}),
    );
    final productDocs = products.value ?? const <AdminDoc>[];
    final names = {for (final p in productDocs) p.id: p.str('name')};

    final perStore = <String, int>{};
    var outOfStock = 0;
    for (final p in productDocs) {
      final prices = p['prices'];
      if (prices is! Map) continue;
      for (final k in prices.keys) {
        perStore['$k'] = (perStore['$k'] ?? 0) + 1;
      }
      if (prices.isNotEmpty &&
          prices.values.every((o) => o is Map && o['inStock'] == false)) {
        outOfStock++;
      }
    }

    DateTime? lastSync;
    final syncErrors = <String>[];
    for (final s in status.value ?? const <AdminDoc>[]) {
      final t = s.date('lastSync');
      if (t != null && (lastSync == null || t.isAfter(lastSync))) lastSync = t;
      if (s.str('lastError').isNotEmpty) syncErrors.add(storeLabel(s.id));
    }

    final cards = <Widget>[
      StatTile(
        icon: Icons.sensors_rounded,
        label: l.admVisitorsNow,
        value: fmt.number(now),
        note: l.admVisitorsNowNote,
      ),
      StatTile(
        icon: Icons.people_alt_outlined,
        label: l.admVisitorsTodayWeekMonth,
        value: fmt.number(today.numOr('visitors') ?? 0),
        note: l.admWeekMonth(
          fmt.number(sumOf(last7, 'visitors')),
          fmt.number(sumOf(last30, 'visitors')),
        ),
      ),
      StatTile(
        icon: Icons.person_add_alt_outlined,
        label: l.admTotalUsers,
        value: fmt.number(latest.numOr('users')),
        note: l.admNewThisWeek(fmt.number(sumOf(last7, 'signups'))),
        onTap: session.canRead(AdminArea.users)
            ? () => context.go('/admin/users')
            : null,
      ),
      StatTile(
        icon: Icons.inventory_2_outlined,
        label: l.admTotalProducts,
        value: fmt.number(productDocs.length),
        note: [
          for (final s in Store.values)
            '${s.label} ${fmt.number(perStore[s.key] ?? 0)}',
        ].join(' · '),
        onTap: () => context.go('/admin/products'),
      ),
      StatTile(
        icon: Icons.remove_shopping_cart_outlined,
        label: l.admOutOfStock,
        value: fmt.number(outOfStock),
        onTap: () => context.go('/admin/products?stock=out'),
      ),
      StatTile(
        icon: Icons.ads_click_rounded,
        label: l.admBuyClicks,
        value: fmt.number(today.numOr('clicks') ?? 0),
        note: l.admLast7And30(
          fmt.number(sumOf(last7, 'clicks')),
          fmt.number(sumOf(last30, 'clicks')),
        ),
      ),
      if (session.canRead(AdminArea.earnings))
        StatTile(
          icon: Icons.payments_outlined,
          label: l.admEstimatedEarnings,
          value: fmt.price(sumOf(days, 'estimatedEarnings')),
          note: l.admForSelectedRange,
          onTap: () => context.go('/admin/earnings'),
        ),
      StatTile(
        icon: syncErrors.isEmpty
            ? Icons.sync_rounded
            : Icons.sync_problem_rounded,
        label: l.admLastPriceSync,
        value: lastSync == null ? l.admNever : fmt.dateTime(lastSync),
        note: syncErrors.isEmpty
            ? l.admNoSyncErrors
            : l.admSyncErrorsIn(syncErrors.join(', ')),
        onTap: () => context.go('/admin/stores'),
      ),
    ];

    final labels = [for (final d in _range.each) fmt.shortDay(d)];
    final rtl = Directionality.of(context) == TextDirection.rtl;

    Future<void> exportCsv() async {
      final rows = <List<Object?>>[
        [
          l.admDate,
          l.admVisitors,
          l.admSignups,
          l.admBuyClicks,
          l.admSearches,
          l.admEstimatedEarnings,
        ],
        for (final d in days)
          [
            d.id,
            d.numOr('visitors') ?? 0,
            d.numOr('signups') ?? 0,
            d.numOr('clicks') ?? 0,
            d.numOr('searches') ?? 0,
            d.numOr('estimatedEarnings') ?? 0,
          ],
      ];
      await downloadBytes(
        'onepress-dashboard-${dayKey(DateTime.now())}.csv',
        Csv.encodeBytes(rows),
        'text/csv',
      );
    }

    Future<void> exportAsPdf() => exportPdf(
      fileName: 'onepress-dashboard',
      title: l.admNavDashboard,
      subtitle: '${fmt.date(_range.from)} – ${fmt.date(_range.to)}',
      rtl: rtl,
      tables: [
        (
          l.admSummary,
          [l.admMetric, l.admValue],
          [
            [l.admVisitors, fmt.number(sumOf(days, 'visitors'))],
            [l.admSignups, fmt.number(sumOf(days, 'signups'))],
            [l.admBuyClicks, fmt.number(sumOf(days, 'clicks'))],
            [l.admSearches, fmt.number(sumOf(days, 'searches'))],
            [
              l.admEstimatedEarnings,
              fmt.price(sumOf(days, 'estimatedEarnings')),
            ],
            [l.admTotalProducts, fmt.number(productDocs.length)],
            [l.admOutOfStock, fmt.number(outOfStock)],
          ],
        ),
        (
          l.admClicksPerStore,
          [l.admStore, l.admBuyClicks],
          [
            for (final (k, v) in ranked(mergeCounts(days, 'clicksByStore')))
              [storeLabel(k), fmt.number(v)],
          ],
        ),
        (
          l.admTopProducts,
          [l.admProduct, l.admBuyClicks],
          [
            for (final (k, v) in ranked(mergeTop(days, 'topProducts')))
              [names[k] ?? k, fmt.number(v)],
          ],
        ),
        (
          l.admTopSearches,
          [l.admSearch, l.admCount],
          [
            for (final (k, v) in ranked(mergeTop(days, 'topSearches')))
              [k, fmt.number(v)],
          ],
        ),
      ],
    );

    Widget chartCard(String title, Widget child) =>
        AdminCard(title: title, child: child);

    return AdminPage(
      title: l.admNavDashboard,
      subtitle: l.admDashboardSubtitle,
      actions: [
        DateRangeButton(
          value: _range,
          onChanged: (r) => setState(() => _range = r),
        ),
        OPButton(
          label: l.admRefresh,
          icon: Icons.refresh_rounded,
          variant: OPButtonVariant.secondary,
          compact: true,
          state: _refreshing ? OPButtonState.loading : OPButtonState.idle,
          onPressed: _refreshing ? null : _refresh,
        ),
        PopupMenuButton<String>(
          tooltip: l.admExport,
          onSelected: (v) => v == 'csv' ? exportCsv() : exportAsPdf(),
          itemBuilder: (_) => [
            PopupMenuItem(value: 'csv', child: Text(l.admExportCsv)),
            PopupMenuItem(value: 'pdf', child: Text(l.admExportPdf)),
          ],
          child: IgnorePointer(
            child: OPButton(
              label: l.admExport,
              icon: Icons.download_rounded,
              variant: OPButtonVariant.secondary,
              compact: true,
              onPressed: () {},
            ),
          ),
        ),
      ],
      child: stats.hasError
          ? ErrorBox(
              error: stats.error!,
              onRetry: () => ref.invalidate(statsProvider(_range)),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                StatGrid(children: cards),
                gapSection,
                _NeedsAttention(
                  products: productDocs,
                  syncErrors: syncErrors,
                  session: session,
                ),
                gapSection,
                if (stats.isLoading && days.isEmpty)
                  const LoadingBox()
                else ...[
                  chartCard(
                    l.admVisitorsAndSignups,
                    LineChart(
                      labels: labels,
                      semanticLabel: l.admVisitorsAndSignups,
                      format: (v) => fmt.compact(v),
                      series: [
                        ChartSeries(l.admVisitors, [
                          for (final d in days)
                            (d.numOr('visitors') ?? 0).toDouble(),
                        ]),
                        ChartSeries(l.admSignups, [
                          for (final d in days)
                            (d.numOr('signups') ?? 0).toDouble(),
                        ]),
                      ],
                    ),
                  ),
                  gapSection,
                  _Grid(
                    children: [
                      chartCard(
                        l.admClicksPerStore,
                        BarList(
                          emptyText: l.admNoDataYet,
                          format: (v) => fmt.number(v),
                          items: [
                            for (final (k, v) in ranked(
                              mergeCounts(days, 'clicksByStore'),
                            ))
                              (storeLabel(k), v),
                          ],
                        ),
                      ),
                      chartCard(
                        l.admTopProducts,
                        BarList(
                          emptyText: l.admNoDataYet,
                          format: (v) => fmt.number(v),
                          items: [
                            for (final (k, v) in ranked(
                              mergeTop(days, 'topProducts'),
                            ))
                              (names[k] ?? k, v),
                          ],
                        ),
                      ),
                      chartCard(
                        l.admTopSearches,
                        BarList(
                          emptyText: l.admNoDataYet,
                          format: (v) => fmt.number(v),
                          items: ranked(mergeTop(days, 'topSearches')),
                        ),
                      ),
                      chartCard(
                        l.admTopCategories,
                        BarList(
                          emptyText: l.admNoDataYet,
                          format: (v) => fmt.number(v),
                          items: [
                            for (final (k, v) in ranked(
                              mergeCounts(days, 'clicksByCategory'),
                            ))
                              (categoryLabel(l, k), v),
                          ],
                        ),
                      ),
                      chartCard(
                        l.admVisitsByCountry,
                        BarList(
                          emptyText: l.admNoDataYet,
                          format: (v) => fmt.number(v),
                          items: [
                            for (final (k, v) in ranked(
                              mergeCounts(days, 'countries'),
                            ))
                              (countryLabel(l, k), v),
                          ],
                        ),
                      ),
                      chartCard(
                        l.admVisitsByDevice,
                        BarList(
                          emptyText: l.admNoDataYet,
                          format: (v) => fmt.number(v),
                          items: [
                            for (final (k, v) in ranked(
                              mergeCounts(days, 'devices'),
                            ))
                              (deviceLabel(l, k), v),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
    );
  }
}

/// Two columns of cards on wide screens.
class _Grid extends StatelessWidget {
  const _Grid({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final two = c.maxWidth > 760;
      final w = two ? (c.maxWidth - OPSpace.lg) / 2 : c.maxWidth;
      return Wrap(
        spacing: OPSpace.lg,
        runSpacing: OPSpace.lg,
        children: [for (final ch in children) SizedBox(width: w, child: ch)],
      );
    },
  );
}

/// Things to fix, each linking to where it's fixed.
class _NeedsAttention extends ConsumerWidget {
  const _NeedsAttention({
    required this.products,
    required this.syncErrors,
    required this.session,
  });

  final List<AdminDoc> products;
  final List<String> syncErrors;
  final AdminSession session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final fmt = AdminFormat.of(context);
    final broken = ref
        .watch(
          docsProvider(
            const DocsQuery(
              'linkChecks',
              whereField: 'state',
              whereValue: 'broken',
            ),
          ),
        )
        .value;
    final support = session.canRead(AdminArea.support)
        ? ref
              .watch(
                docsProvider(
                  const DocsQuery(
                    'supportMessages',
                    whereField: 'status',
                    whereValue: 'new',
                  ),
                ),
              )
              .value
        : null;

    final noImage = products.where(missingImage).length;
    final noTranslation = products.where(missingTranslation).length;
    final featuredOut = products.where((p) {
      final prices = p['prices'];
      return p.flag('featured') &&
          prices is Map &&
          prices.isNotEmpty &&
          prices.values.every((o) => o is Map && o['inStock'] == false);
    }).length;

    final items = <(Tone, String, String)>[
      if (syncErrors.isNotEmpty)
        (Tone.bad, l.admAttnSyncErrors(syncErrors.join(', ')), '/admin/sync'),
      if (noImage > 0)
        (
          Tone.warning,
          l.admAttnNoImages(fmt.number(noImage)),
          '/admin/products?missing=image',
        ),
      if (noTranslation > 0)
        (
          Tone.warning,
          l.admAttnNoTranslations(fmt.number(noTranslation)),
          '/admin/products?missing=translation',
        ),
      if ((broken?.length ?? 0) > 0)
        (
          Tone.bad,
          l.admAttnBrokenLinks(fmt.number(broken!.length)),
          '/admin/products/links',
        ),
      if (featuredOut > 0)
        (
          Tone.warning,
          l.admAttnFeaturedOut(fmt.number(featuredOut)),
          '/admin/products?featured=1&stock=out',
        ),
      if ((support?.length ?? 0) > 0)
        (
          Tone.info,
          l.admAttnSupport(fmt.number(support!.length)),
          '/admin/support',
        ),
    ];

    return AdminCard(
      title: l.admNeedsAttention,
      child: items.isEmpty
          ? Row(
              children: [
                StatusPill(l.admAllGood, tone: Tone.good),
                const SizedBox(width: OPSpace.sm),
                Expanded(
                  child: Text(
                    l.admNothingToFix,
                    style: context.text.bodyMedium,
                  ),
                ),
              ],
            )
          : Column(
              children: [
                for (final (tone, text, path) in items)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      toneIcon(tone),
                      color: toneColor(context, tone),
                    ),
                    title: Text(text),
                    trailing: Icon(
                      Directionality.of(context) == TextDirection.rtl
                          ? OPIcons.chevronLeft
                          : OPIcons.chevronRight,
                      color: context.op.muted,
                    ),
                    onTap: () => context.go(path),
                  ),
              ],
            ),
    );
  }
}

/// A product without any picture.
bool missingImage(AdminDoc p) {
  final images = p['images'];
  return p.str('imageUrl').isEmpty && (images is! List || images.isEmpty);
}

/// A product whose name or description is missing in any of the four
/// other languages.
bool missingTranslation(AdminDoc p) {
  final i18n = p['i18n'];
  for (final lang in const ['tr', 'fa', 'ps', 'ar']) {
    final t = i18n is Map ? i18n[lang] : null;
    if (t is! Map || '${t['name'] ?? ''}'.trim().isEmpty) return true;
  }
  return false;
}
