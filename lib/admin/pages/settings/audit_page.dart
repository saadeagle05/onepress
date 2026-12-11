import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../app/tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../ui/components/components.dart';
import '../../core/admin_data.dart';
import '../../core/format.dart';
import '../../core/labels.dart';
import '../../ui/table.dart';
import '../../ui/widgets.dart';

/// Every admin change: who, what, before/after, when and from which
/// country. Written only by Cloud Functions; nobody can edit it.
class AuditPage extends ConsumerStatefulWidget {
  const AuditPage({super.key});

  @override
  ConsumerState<AuditPage> createState() => _AuditPageState();
}

class _AuditPageState extends ConsumerState<AuditPage> {
  String? _area;
  String? _kind;
  String? _who;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = AdminFormat.of(context);
    final log = ref.watch(
      docsProvider(
        const DocsQuery('audit', orderBy: 'at', descending: true, limit: 2000),
      ),
    );
    return AdminPage(
      title: l.admNavAudit,
      subtitle: l.admAuditSubtitle,
      child: AsyncBody(
        value: log,
        onRetry: () => ref.invalidate(docsProvider),
        builder: (all) {
          String area(AdminDoc d) => d.str('action').split('.').first;
          String kind(AdminDoc d) =>
              d.str('action').split('.').skip(1).join('.');
          final areas = {for (final d in all) area(d)}.toList()..sort();
          final people = {
            for (final d in all)
              d.str('byEmail').isEmpty ? d.str('by') : d.str('byEmail'),
          }.toList()..sort();
          final rows = all
              .where(
                (d) =>
                    (_area == null || area(d) == _area) &&
                    (_kind == null || kind(d) == _kind) &&
                    (_who == null ||
                        (d.str('byEmail').isEmpty
                                ? d.str('by')
                                : d.str('byEmail')) ==
                            _who),
              )
              .toList();
          return AdminTable<AdminDoc>(
            rows: rows,
            rowKey: (d) => d.id,
            searchText: (d) =>
                '${d.str('action')} ${d.str('target')} ${d.str('byEmail')}',
            exportName: 'onepress-audit',
            emptyTitle: l.admNoAudit,
            emptyMessage: l.admNoAuditHelp,
            onTap: (d) => showDialog<void>(
              context: context,
              builder: (_) => _AuditDialog(entry: d),
            ),
            filters: [
              FilterDropdown<String>(
                label: l.admArea,
                value: _area,
                options: [for (final a in areas) (a, a)],
                onChanged: (v) => setState(() => _area = v),
              ),
              FilterDropdown<String>(
                label: l.admChange,
                value: _kind,
                options: [
                  ('create', l.admCreated),
                  ('update', l.admUpdated),
                  ('delete', l.admDeletedKind),
                ],
                onChanged: (v) => setState(() => _kind = v),
              ),
              FilterDropdown<String>(
                label: l.admWho,
                value: _who,
                options: [for (final p in people) (p, p)],
                onChanged: (v) => setState(() => _who = v),
              ),
            ],
            columns: [
              AdminColumn(
                id: 'time',
                label: l.admTime,
                flex: 2,
                sort: (d) => d.date('at')?.millisecondsSinceEpoch ?? 0,
                csv: (d) => d.date('at')?.toIso8601String(),
                cell: (d) => Text(
                  d.date('at') == null ? '—' : f.dateTime(d.date('at')!),
                ),
              ),
              AdminColumn(
                id: 'who',
                label: l.admWho,
                flex: 2,
                sort: (d) => d.str('byEmail'),
                cell: (d) => Text(
                  d.str('by') == 'system'
                      ? l.admSystem
                      : (d.str('byEmail').isEmpty
                            ? d.str('by')
                            : d.str('byEmail')),
                  textDirection: TextDirection.ltr,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              AdminColumn(
                id: 'action',
                label: l.admChange,
                flex: 2,
                sort: (d) => d.str('action'),
                cell: (d) =>
                    Text(d.str('action'), textDirection: TextDirection.ltr),
              ),
              AdminColumn(
                id: 'target',
                label: l.admItem,
                flex: 3,
                sort: (d) => d.str('target'),
                cell: (d) => Text(
                  d.str('target'),
                  textDirection: TextDirection.ltr,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              AdminColumn(
                id: 'country',
                label: l.admCountry,
                sort: (d) => d.str('country'),
                cell: (d) => Text(
                  d.str('country').isEmpty
                      ? '—'
                      : countryLabel(l, d.str('country')),
                ),
              ),
              AdminColumn(
                id: 'before',
                label: l.admBefore,
                visible: false,
                csv: (d) => jsonEncode(d['before']),
                cell: (d) => const Text('…'),
              ),
              AdminColumn(
                id: 'after',
                label: l.admAfter,
                visible: false,
                csv: (d) => jsonEncode(d['after']),
                cell: (d) => const Text('…'),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _AuditDialog extends StatelessWidget {
  const _AuditDialog({required this.entry});
  final AdminDoc entry;

  static String _pretty(Object? v) =>
      JsonEncoder.withIndent('  ', (o) => '$o').convert(v);

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final before = entry['before'];
    final after = entry['after'];
    // Only show the fields that changed when both sides exist.
    final changed = <String>{
      if (before is Map && after is Map)
        for (final k in {...before.keys, ...after.keys})
          if (jsonEncode(before[k], toEncodable: (o) => '$o') !=
              jsonEncode(after[k], toEncodable: (o) => '$o'))
            '$k',
    };
    Map<Object?, Object?>? only(Object? m) => m is Map && changed.isNotEmpty
        ? {for (final k in changed) k: m[k]}
        : null;
    Widget block(String title, Object? v) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: context.text.titleSmall),
          const SizedBox(height: OPSpace.xs),
          Container(
            padding: const EdgeInsets.all(OPSpace.sm),
            decoration: BoxDecoration(
              color: context.op.tint,
              borderRadius: OPRadius.smallAll,
            ),
            child: SelectableText(
              v == null ? '—' : _pretty(v),
              textDirection: TextDirection.ltr,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
            ),
          ),
        ],
      ),
    );
    return AlertDialog(
      title: Text(entry.str('action'), textDirection: TextDirection.ltr),
      content: SizedBox(
        width: 760,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SelectableText(
                entry.str('target'),
                textDirection: TextDirection.ltr,
              ),
              if (changed.isNotEmpty) ...[
                const SizedBox(height: OPSpace.xs),
                Text(
                  l.admChangedFields(changed.join(', ')),
                  style: context.text.bodySmall,
                ),
              ],
              gapField,
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  block(l.admBefore, only(before) ?? before),
                  const SizedBox(width: OPSpace.md),
                  block(l.admAfter, only(after) ?? after),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        OPButton(
          label: l.admClose,
          compact: true,
          variant: OPButtonVariant.ghost,
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }
}
