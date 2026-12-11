import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../ui/components/components.dart';
import '../../core/admin_data.dart';
import '../../core/csv.dart';
import '../../core/files.dart';
import '../../core/format.dart';
import '../../core/labels.dart';
import '../../core/pdf_export.dart';
import '../../ui/charts.dart';
import '../../ui/date_range.dart';
import '../../ui/table.dart';
import '../../ui/widgets.dart';
import '../products/product_model.dart';
import '../stores/stores_page.dart' show storeKeys;

enum ReportKind { traffic, products, clicks, users, searches }

/// A table in a report: heading, column names, rows (already formatted for
/// the screen; numbers stay numbers for CSV).
typedef ReportTable = (String, List<String>, List<List<Object>>);

/// Reports built from the daily totals (`statsDaily`): traffic, products,
/// clicks and earnings, users, searches. Each one exports to CSV and PDF.
class ReportsPage extends ConsumerStatefulWidget {
  const ReportsPage({super.key});

  @override
  ConsumerState<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends ConsumerState<ReportsPage> {
  DayRange _range = DayRange.last(30);
  ReportKind _kind = ReportKind.traffic;
  String? _store;

  String _kindLabel(AppLocalizations l, ReportKind k) => switch (k) {
    ReportKind.traffic => l.admReportTraffic,
    ReportKind.products => l.admNavProducts,
    ReportKind.clicks => l.admReportClicks,
    ReportKind.users => l.admNavUsers,
    ReportKind.searches => l.admSearches,
  };

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = AdminFormat.of(context);
    final days = ref.watch(statsProvider(_range));
    final products =
        ref.watch(adminProductsProvider).value ?? const <AdminProduct>[];
    final names = {for (final p in products) p.id: p.doc.str('name')};
    final labels = [for (final d in _range.each) f.shortDay(d)];
    final period = '${f.date(_range.from)} – ${f.date(_range.to)}';

    return AdminPage(
      title: l.admNavReports,
      subtitle: l.admReportsSubtitle,
      actions: [
        DateRangeButton(
          value: _range,
          onChanged: (r) => setState(() => _range = r),
        ),
      ],
      child: AsyncBody(
        value: days,
        onRetry: () => ref.invalidate(statsProvider),
        builder: (days) {
          final (chart, tables) = _build(l, f, days, names, labels);
          final title = '${l.admNavReports}: ${_kindLabel(l, _kind)}';
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: OPSpace.sm,
                runSpacing: OPSpace.sm,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  for (final k in ReportKind.values)
                    OPChip(
                      label: _kindLabel(l, k),
                      selected: _kind == k,
                      onTap: () => setState(() => _kind = k),
                    ),
                  if (_kind == ReportKind.clicks)
                    FilterDropdown<String>(
                      label: l.admStore,
                      value: _store,
                      options: [for (final k in storeKeys) (k, storeLabel(k))],
                      onChanged: (v) => setState(() => _store = v),
                    ),
                  OPButton(
                    label: 'CSV',
                    icon: Icons.download_rounded,
                    compact: true,
                    variant: OPButtonVariant.secondary,
                    onPressed: () => runWithToast(
                      context,
                      () => downloadBytes(
                        'onepress-${_kind.name}-${dayKey(_range.from)}-${dayKey(_range.to)}.csv',
                        Csv.encodeBytes([
                          [title, period],
                          for (final (heading, headers, rows) in tables) ...[
                            <Object?>[],
                            [heading],
                            headers,
                            ...rows,
                          ],
                        ]),
                        'text/csv',
                      ),
                      success: l.admDownloaded,
                    ),
                  ),
                  OPButton(
                    label: 'PDF',
                    icon: Icons.picture_as_pdf_outlined,
                    compact: true,
                    variant: OPButtonVariant.secondary,
                    onPressed: () => runWithToast(
                      context,
                      () => exportPdf(
                        fileName: 'onepress-${_kind.name}-${dayKey(_range.to)}',
                        title: title,
                        subtitle: period,
                        rtl: Directionality.of(context) == TextDirection.rtl,
                        tables: [
                          for (final (heading, headers, rows) in tables)
                            (
                              heading,
                              headers,
                              [
                                for (final r in rows)
                                  [
                                    for (final c in r)
                                      c is num ? f.number(c) : '$c',
                                  ],
                              ],
                            ),
                        ],
                      ),
                      success: l.admDownloaded,
                    ),
                  ),
                ],
              ),
              gapSection,
              if (chart != null) ...[chart, gapSection],
              for (final (heading, headers, rows) in tables) ...[
                AdminCard(
                  title: heading,
                  child: _SimpleTable(headers: headers, rows: rows),
                ),
                gapSection,
              ],
              Text(
                l.admReportsNote,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          );
        },
      ),
    );
  }

  (Widget?, List<ReportTable>) _build(
    AppLocalizations l,
    AdminFormat f,
    List<AdminDoc> days,
    Map<String, String> names,
    List<String> labels,
  ) {
    List<List<Object>> top(
      Map<String, num> m,
      String Function(String) name, {
      int max = 50,
    }) => [
      for (final (k, v) in ranked(m, max: max)) [name(k), v],
    ];
    List<double> series(num? Function(AdminDoc) pick) => [
      for (final d in days) (pick(d) ?? 0).toDouble(),
    ];

    switch (_kind) {
      case ReportKind.traffic:
        return (
          AdminCard(
            title: l.admVisitorsPerDay,
            child: LineChart(
              labels: labels,
              series: [
                ChartSeries(l.admVisitors, series((d) => d.numOr('visitors'))),
              ],
            ),
          ),
          [
            (
              l.admVisitorsPerDay,
              [l.admDate, l.admVisitors, l.admBuyClicks],
              [
                for (final d in days)
                  [d.id, d.numOr('visitors') ?? 0, d.numOr('clicks') ?? 0],
              ],
            ),
            (
              l.admCountries,
              [l.admCountry, l.admVisitors],
              top(mergeCounts(days, 'countries'), (k) => countryLabel(l, k)),
            ),
            (
              l.admDevices,
              [l.admDevice, l.admVisitors],
              top(mergeCounts(days, 'devices'), (k) => deviceLabel(l, k)),
            ),
          ],
        );
      case ReportKind.products:
        final last = days.lastWhere(
          (d) => d.data.isNotEmpty,
          orElse: () => days.last,
        );
        return (
          null,
          [
            (
              l.admMostClickedProducts,
              [l.admProduct, l.admBuyClicks],
              top(mergeTop(days, 'topProducts'), (k) => names[k] ?? k),
            ),
            (
              l.admClicksByCategory,
              [l.admCategory, l.admBuyClicks],
              top(
                mergeCounts(days, 'clicksByCategory'),
                (k) => categoryLabel(l, k),
              ),
            ),
            (
              l.admProductsPerStore,
              [l.admStore, l.admNavProducts],
              top(
                Map<String, num>.from(
                  (last['productsPerStore'] as Map?) ?? const {},
                ),
                storeLabel,
              ),
            ),
            (
              l.admCatalogSnapshot,
              [l.admMeasure, l.admValue],
              [
                [l.admNavProducts, last.numOr('products') ?? 0],
                [l.admOutOfStock, last.numOr('outOfStock') ?? 0],
              ],
            ),
          ],
        );
      case ReportKind.clicks:
        final s = _store;
        return (
          AdminCard(
            title: l.admClicksPerDay,
            child: LineChart(
              labels: labels,
              series: [
                ChartSeries(
                  l.admBuyClicks,
                  series(
                    (d) => s == null
                        ? d.numOr('clicks')
                        : d.numOr('clicksByStore.$s'),
                  ),
                ),
              ],
            ),
          ),
          [
            (
              l.admClicksAndEarnings,
              [l.admDate, l.admBuyClicks, l.admEstimatedEarnings],
              [
                for (final d in days)
                  [
                    d.id,
                    (s == null
                            ? d.numOr('clicks')
                            : d.numOr('clicksByStore.$s')) ??
                        0,
                    (s == null
                            ? d.numOr('estimatedEarnings')
                            : d.numOr('estimatedByStore.$s')) ??
                        0,
                  ],
              ],
            ),
            (
              l.admClicksByStore,
              [l.admStore, l.admBuyClicks],
              top(mergeCounts(days, 'clicksByStore'), storeLabel),
            ),
            (
              l.admEstimatedByStore,
              [l.admStore, l.admEstimatedEarnings],
              top(mergeCounts(days, 'estimatedByStore'), storeLabel),
            ),
            (
              l.admClickCountries,
              [l.admCountry, l.admBuyClicks],
              top(
                mergeCounts(days, 'clickCountries'),
                (k) => countryLabel(l, k),
              ),
            ),
          ],
        );
      case ReportKind.users:
        return (
          AdminCard(
            title: l.admSignupsPerDay,
            child: LineChart(
              labels: labels,
              series: [
                ChartSeries(l.admSignups, series((d) => d.numOr('signups'))),
              ],
            ),
          ),
          [
            (
              l.admSignupsPerDay,
              [l.admDate, l.admSignups, l.admUsersTotal],
              [
                for (final d in days)
                  [d.id, d.numOr('signups') ?? 0, d.numOr('users') ?? 0],
              ],
            ),
          ],
        );
      case ReportKind.searches:
        return (
          AdminCard(
            title: l.admSearchesPerDay,
            child: LineChart(
              labels: labels,
              series: [
                ChartSeries(l.admSearches, series((d) => d.numOr('searches'))),
              ],
            ),
          ),
          [
            (
              l.admTopSearches,
              [l.admSearchTerm, l.admSearches],
              top(mergeTop(days, 'topSearches'), (k) => k),
            ),
            (
              l.admNoResultSearches,
              [l.admSearchTerm, l.admSearches],
              top(mergeTop(days, 'noResultSearches'), (k) => k),
            ),
          ],
        );
    }
  }
}

class _SimpleTable extends StatelessWidget {
  const _SimpleTable({required this.headers, required this.rows});
  final List<String> headers;
  final List<List<Object>> rows;

  @override
  Widget build(BuildContext context) {
    final f = AdminFormat.of(context);
    final t = Theme.of(context).textTheme;
    if (rows.isEmpty) {
      return Text(context.l10n.admNoDataYet, style: t.bodySmall);
    }
    return Column(
      children: [
        Row(
          children: [
            for (var i = 0; i < headers.length; i++)
              Expanded(
                flex: i == 0 ? 3 : 2,
                child: Text(
                  headers[i],
                  style: t.labelMedium,
                  textAlign: i == 0 ? TextAlign.start : TextAlign.end,
                ),
              ),
          ],
        ),
        const Divider(),
        for (final r in rows.take(100))
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                for (var i = 0; i < r.length; i++)
                  Expanded(
                    flex: i == 0 ? 3 : 2,
                    child: Text(
                      r[i] is num ? f.number(r[i] as num) : '${r[i]}',
                      textAlign: i == 0 ? TextAlign.start : TextAlign.end,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
