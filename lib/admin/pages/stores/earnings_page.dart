import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../app/tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../ui/components/components.dart';
import '../../core/admin_data.dart';
import '../../core/admin_session.dart';
import '../../core/csv.dart';
import '../../core/files.dart';
import '../../core/format.dart';
import '../../core/labels.dart';
import '../../core/roles.dart';
import '../../ui/charts.dart';
import '../../ui/date_range.dart';
import '../../ui/table.dart';
import '../../ui/widgets.dart';
import 'stores_page.dart';

/// Clicks to the stores, the estimated earnings from them, and the real
/// commission reports imported from each store's partner panel (CSV).
class EarningsPage extends ConsumerStatefulWidget {
  const EarningsPage({super.key});

  @override
  ConsumerState<EarningsPage> createState() => _EarningsPageState();
}

/// Column names accepted in an imported report (lower case).
const _aliases = {
  'date': ['date', 'day', 'tarih', 'gün'],
  'store': ['store', 'mağaza', 'magaza', 'program'],
  'orders': ['orders', 'sipariş', 'siparis', 'items', 'ordered items'],
  'sales': ['sales', 'revenue', 'satış', 'satis', 'ciro'],
  'commission': ['commission', 'earnings', 'komisyon', 'kazanç', 'kazanc'],
};

class _EarningsPageState extends ConsumerState<EarningsPage> {
  DayRange _range = DayRange.last(30);
  String? _store;

  Future<void> _import() async {
    final l = context.l10n;
    final files = await pickFiles(accept: '.csv,text/csv');
    if (files.isEmpty || !mounted) return;
    final records = Csv.records(Csv.decodeBytes(files.first.bytes));
    String? pick(Map<String, String> r, String field) {
      for (final e in r.entries) {
        if (_aliases[field]!.contains(e.key.toLowerCase())) return e.value;
      }
      return null;
    }

    num? number(String? s) {
      if (s == null) return null;
      var t = s.replaceAll(RegExp(r'[^0-9,.\-]'), '');
      if (t.contains(',') && t.contains('.')) {
        t = t.lastIndexOf(',') > t.lastIndexOf('.')
            ? t.replaceAll('.', '').replaceAll(',', '.')
            : t.replaceAll(',', '');
      } else {
        t = t.replaceAll(',', '.');
      }
      return num.tryParse(t);
    }

    final rows = <Map<String, dynamic>>[];
    var skipped = 0;
    for (final r in records) {
      final date =
          DateTime.tryParse(pick(r, 'date') ?? '') ?? _dmy(pick(r, 'date'));
      final store = (pick(r, 'store') ?? _store ?? '').toLowerCase();
      final commission = number(pick(r, 'commission'));
      if (date == null ||
          commission == null ||
          !storeKeys.any(store.contains)) {
        skipped++;
        continue;
      }
      rows.add({
        'date': DateTime(date.year, date.month, date.day, 12),
        'store': storeKeys.firstWhere(store.contains),
        'orders': number(pick(r, 'orders')) ?? 0,
        'sales': number(pick(r, 'sales')) ?? 0,
        'commission': commission,
        'source': files.first.name,
      });
    }
    if (rows.isEmpty) {
      if (mounted) showOPToast(context, l.admImportNothing, icon: OPIcons.info);
      return;
    }
    if (!mounted) return;
    if (!await confirmAction(
      context,
      title: l.admImportRowsTitle(rows.length),
      message: skipped > 0
          ? l.admImportSkipped(skipped)
          : l.admImportRowsMessage,
    )) {
      return;
    }
    if (!mounted) return;
    await runWithToast(context, () async {
      for (final r in rows) {
        // One entry per store and day: importing the same report again replaces it.
        final id = '${r['store']}-${dayKey(r['date'] as DateTime)}';
        await saveDoc(ref, 'earnings/$id', r, merge: false);
      }
    }, success: l.admImported(rows.length));
  }

  static DateTime? _dmy(String? s) {
    final m = RegExp(r'^(\d{1,2})[./](\d{1,2})[./](\d{4})').firstMatch(s ?? '');
    if (m == null) return null;
    return DateTime(int.parse(m[3]!), int.parse(m[2]!), int.parse(m[1]!));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = AdminFormat.of(context);
    final canEdit = ref
        .watch(adminSessionProvider)
        .value!
        .canWrite(AdminArea.earnings);
    final days = ref.watch(statsProvider(_range));
    final entries = ref.watch(
      docsProvider(
        const DocsQuery(
          'earnings',
          orderBy: 'date',
          descending: true,
          limit: 2000,
        ),
      ),
    );
    final end = _range.to.add(const Duration(days: 1));
    return AdminPage(
      title: l.admNavEarnings,
      subtitle: l.admEarningsSubtitle,
      actions: [
        DateRangeButton(
          value: _range,
          onChanged: (r) => setState(() => _range = r),
        ),
        if (canEdit)
          OPButton(
            label: l.admImportReport,
            icon: Icons.upload_file_rounded,
            compact: true,
            variant: OPButtonVariant.secondary,
            onPressed: _import,
          ),
      ],
      child: AsyncBody(
        value: days,
        onRetry: () => ref.invalidate(statsProvider),
        builder: (days) {
          final real = (entries.value ?? const <AdminDoc>[]).where((e) {
            final d = e.date('date');
            return d != null &&
                !d.isBefore(_range.from) &&
                d.isBefore(end) &&
                (_store == null || e.str('store') == _store);
          }).toList();
          final clicks = _store == null
              ? sumOf(days, 'clicks')
              : (mergeCounts(days, 'clicksByStore')[_store] ?? 0);
          final estimated = _store == null
              ? sumOf(days, 'estimatedEarnings')
              : (mergeCounts(days, 'estimatedByStore')[_store] ?? 0);
          final reported = real.fold<num>(
            0,
            (t, e) => t + (e.numOr('commission') ?? 0),
          );
          final orders = real.fold<num>(
            0,
            (t, e) => t + (e.numOr('orders') ?? 0),
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: OPSpace.sm,
                children: [
                  FilterDropdown<String>(
                    label: l.admStore,
                    value: _store,
                    options: [for (final k in storeKeys) (k, storeLabel(k))],
                    onChanged: (v) => setState(() => _store = v),
                  ),
                ],
              ),
              gapField,
              StatGrid(
                children: [
                  StatTile(
                    label: l.admClicksToStores,
                    value: f.number(clicks),
                    icon: Icons.ads_click_rounded,
                  ),
                  StatTile(
                    label: l.admEstimatedEarnings,
                    value: f.price(estimated),
                    note: l.admEstimatedNote,
                    icon: Icons.calculate_outlined,
                  ),
                  StatTile(
                    label: l.admReportedEarnings,
                    value: f.price(reported),
                    note: real.isEmpty
                        ? l.admNoReportsYet
                        : l.admOrdersCount(orders.toInt()),
                    icon: Icons.receipt_long_outlined,
                  ),
                  StatTile(
                    label: l.admEarningsPerClick,
                    value: clicks == 0
                        ? '—'
                        : f.price(
                            (real.isEmpty ? estimated : reported) / clicks,
                          ),
                    icon: Icons.trending_up_rounded,
                  ),
                ],
              ),
              gapSection,
              AdminCard(
                title: l.admClicksPerDay,
                child: LineChart(
                  labels: [for (final d in _range.each) f.shortDay(d)],
                  series: [
                    ChartSeries(l.admClicksToStores, [
                      for (final d in days)
                        (_store == null
                                ? (d.numOr('clicks') ?? 0)
                                : (d.numOr('clicksByStore.$_store') ?? 0))
                            .toDouble(),
                    ]),
                  ],
                  format: (v) => f.number(v),
                ),
              ),
              gapSection,
              AdminCard(
                title: l.admEstimatedByStore,
                child: BarList(
                  items: [
                    for (final k in storeKeys)
                      (
                        storeLabel(k),
                        (mergeCounts(days, 'estimatedByStore')[k] ?? 0)
                            .toDouble(),
                      ),
                  ],
                  format: (v) => f.price(v),
                ),
              ),
              gapSection,
              AdminCard(
                title: l.admReportedEntries,
                child: AdminTable<AdminDoc>(
                  rows: real,
                  rowKey: (d) => d.id,
                  exportName: 'onepress-earnings',
                  emptyTitle: l.admNoReportsYet,
                  emptyMessage: l.admNoReportsHelp,
                  bulkActions: canEdit
                      ? (sel, clear) => [
                          OPButton(
                            label: l.admDelete,
                            compact: true,
                            variant: OPButtonVariant.ghost,
                            onPressed: () async {
                              if (!await confirmAction(
                                context,
                                title: l.admDeleteItemTitle,
                                message: l.admDeleteItemMessage,
                              )) {
                                return;
                              }
                              if (!context.mounted) return;
                              if (await runWithToast(context, () async {
                                for (final d in sel) {
                                  await deleteDoc(ref, 'earnings/${d.id}');
                                }
                              }, success: l.admDeleted)) {
                                clear();
                              }
                            },
                          ),
                        ]
                      : null,
                  columns: [
                    AdminColumn(
                      id: 'date',
                      label: l.admDate,
                      sort: (d) => d.date('date')?.millisecondsSinceEpoch ?? 0,
                      csv: (d) => dayKey(d.date('date')!),
                      cell: (d) => Text(f.date(d.date('date')!)),
                    ),
                    AdminColumn(
                      id: 'store',
                      label: l.admStore,
                      sort: (d) => d.str('store'),
                      cell: (d) => Text(storeLabel(d.str('store'))),
                    ),
                    AdminColumn(
                      id: 'orders',
                      label: l.admOrders,
                      numeric: true,
                      sort: (d) => d.numOr('orders') ?? 0,
                      cell: (d) => Text(f.number(d.numOr('orders') ?? 0)),
                    ),
                    AdminColumn(
                      id: 'sales',
                      label: l.admSales,
                      numeric: true,
                      sort: (d) => d.numOr('sales') ?? 0,
                      cell: (d) => Text(f.price(d.numOr('sales') ?? 0)),
                    ),
                    AdminColumn(
                      id: 'commission',
                      label: l.admCommission,
                      numeric: true,
                      sort: (d) => d.numOr('commission') ?? 0,
                      cell: (d) => Text(f.price(d.numOr('commission') ?? 0)),
                    ),
                    AdminColumn(
                      id: 'source',
                      label: l.admSource,
                      visible: false,
                      cell: (d) => Text(d.str('source')),
                    ),
                  ],
                ),
              ),
              gapField,
              Text(
                l.admImportFormatHelp,
                style: context.text.bodySmall!.copyWith(
                  color: context.op.muted,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
