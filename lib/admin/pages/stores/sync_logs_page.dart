import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../app/tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../ui/components/components.dart';
import '../../core/admin_data.dart';
import '../../core/admin_session.dart';
import '../../core/format.dart';
import '../../core/labels.dart';
import '../../core/roles.dart';
import '../../ui/table.dart';
import '../../ui/widgets.dart';

/// Every price update (scheduled or "Sync now"), newest first; failed runs
/// can be run again.
class SyncLogsPage extends ConsumerStatefulWidget {
  const SyncLogsPage({super.key});

  @override
  ConsumerState<SyncLogsPage> createState() => _SyncLogsPageState();
}

class _SyncLogsPageState extends ConsumerState<SyncLogsPage> {
  bool? _ok;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = AdminFormat.of(context);
    final logs = ref.watch(
      docsProvider(
        const DocsQuery(
          'syncLogs',
          orderBy: 'startedAt',
          descending: true,
          limit: 300,
        ),
      ),
    );
    String stores(AdminDoc d) => ((d['stores'] as List?) ?? const [])
        .map((s) => storeLabel('$s'))
        .join(', ');
    return AdminPage(
      title: l.admNavSyncLogs,
      subtitle: l.admSyncSubtitle,
      child: AsyncBody(
        value: logs,
        onRetry: () => ref.invalidate(docsProvider),
        builder: (all) => AdminTable<AdminDoc>(
          rows: _ok == null
              ? all
              : all.where((d) => d.flag('ok') == _ok).toList(),
          rowKey: (d) => d.id,
          searchText: (d) =>
              '${stores(d)} ${((d['errors'] as List?) ?? const []).join(' ')}',
          exportName: 'onepress-sync-logs',
          emptyTitle: l.admNoSyncs,
          emptyMessage: l.admNoSyncsHelp,
          onTap: (d) => showDialog<void>(
            context: context,
            builder: (_) => _LogDialog(log: d),
          ),
          filters: [
            FilterDropdown<bool>(
              label: l.admResult,
              value: _ok,
              options: [(true, l.admSucceeded), (false, l.admFailed)],
              onChanged: (v) => setState(() => _ok = v),
            ),
          ],
          columns: [
            AdminColumn(
              id: 'time',
              label: l.admTime,
              flex: 2,
              sort: (d) => d.date('startedAt')?.millisecondsSinceEpoch ?? 0,
              csv: (d) => d.date('startedAt')?.toIso8601String(),
              cell: (d) => Text(
                d.date('startedAt') == null
                    ? '—'
                    : f.dateTime(d.date('startedAt')!),
              ),
            ),
            AdminColumn(
              id: 'trigger',
              label: l.admTrigger,
              sort: (d) => d.str('trigger'),
              cell: (d) => Text(
                d.str('trigger') == 'manual'
                    ? l.admTriggerManual
                    : l.admTriggerSchedule,
              ),
            ),
            AdminColumn(
              id: 'stores',
              label: l.admNavStores,
              flex: 2,
              cell: (d) => Text(stores(d)),
              csv: stores,
            ),
            AdminColumn(
              id: 'updated',
              label: l.admUpdated,
              numeric: true,
              sort: (d) => d.numOr('stats.updated') ?? 0,
              cell: (d) => Text(f.number(d.numOr('stats.updated') ?? 0)),
            ),
            AdminColumn(
              id: 'ms',
              label: l.admDuration,
              numeric: true,
              sort: (d) => d.numOr('ms') ?? 0,
              cell: (d) => Text(
                l.admSeconds(f.number(((d.numOr('ms') ?? 0) / 1000).round())),
              ),
            ),
            AdminColumn(
              id: 'ok',
              label: l.admResult,
              sort: (d) => d.flag('ok') ? 1 : 0,
              csv: (d) => d.flag('ok') ? 'ok' : 'failed',
              cell: (d) => d.flag('ok')
                  ? StatusPill(l.admSucceeded, tone: Tone.good)
                  : StatusPill(l.admFailed, tone: Tone.bad),
            ),
          ],
        ),
      ),
    );
  }
}

class _LogDialog extends ConsumerWidget {
  const _LogDialog({required this.log});
  final AdminDoc log;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final f = AdminFormat.of(context);
    final canRetry = ref
        .watch(adminSessionProvider)
        .value!
        .canWrite(AdminArea.stores);
    final stats = log['stats'] is Map
        ? Map<String, dynamic>.from(log['stats'] as Map)
        : const <String, dynamic>{};
    final errors = ((log['errors'] as List?) ?? const [])
        .map((e) => '$e')
        .toList();
    final stores = ((log['stores'] as List?) ?? const [])
        .map((s) => '$s')
        .toList();
    return AlertDialog(
      title: Text(
        log.date('startedAt') == null
            ? l.admNavSyncLogs
            : f.dateTime(log.date('startedAt')!),
      ),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              log.flag('ok')
                  ? StatusPill(l.admSucceeded, tone: Tone.good)
                  : StatusPill(l.admFailed, tone: Tone.bad),
              gapField,
              for (final e in stats.entries.where((e) => e.value is num))
                Padding(
                  padding: const EdgeInsets.only(bottom: OPSpace.xs),
                  child: Row(
                    children: [
                      Expanded(child: Text(e.key)),
                      Text(f.number(e.value as num)),
                    ],
                  ),
                ),
              if (errors.isNotEmpty) ...[
                gapField,
                Text(l.admErrors, style: context.text.titleSmall),
                const SizedBox(height: OPSpace.xs),
                for (final e in errors)
                  Padding(
                    padding: const EdgeInsets.only(bottom: OPSpace.xs),
                    child: SelectableText(
                      e,
                      textDirection: TextDirection.ltr,
                      style: context.text.bodySmall,
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        OPButton(
          label: l.admClose,
          variant: OPButtonVariant.ghost,
          compact: true,
          onPressed: () => Navigator.pop(context),
        ),
        if (canRetry && !log.flag('ok'))
          OPButton(
            label: l.admRetry,
            icon: Icons.refresh_rounded,
            compact: true,
            onPressed: () async {
              await runWithToast(
                context,
                () => callAdmin(ref, 'adminSyncNow', {
                  if (stores.length == 1) 'store': stores.first,
                }),
                success: l.admSyncDone,
              );
              if (context.mounted) Navigator.pop(context);
            },
          ),
      ],
    );
  }
}
