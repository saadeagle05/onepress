import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/l10n.dart';
import '../../../ui/components/components.dart';
import '../../core/admin_data.dart';
import '../../core/admin_session.dart';
import '../../core/format.dart';
import '../../core/labels.dart';
import '../../core/roles.dart';
import '../../ui/admin_shell.dart';
import '../../ui/table.dart';
import '../../ui/widgets.dart';

/// Sign-ins (shop and admin) and failed admin sign-ins. After 5 failures in
/// 15 minutes an account is locked for 15 minutes; owners can unlock early.
class LoginsPage extends ConsumerStatefulWidget {
  const LoginsPage({super.key});

  @override
  ConsumerState<LoginsPage> createState() => _LoginsPageState();
}

class _LoginsPageState extends ConsumerState<LoginsPage> {
  bool _failures = false;
  String? _kind;

  Future<void> _unlock() async {
    final l = context.l10n;
    var email = '';
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l.admUnlockAccount),
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.admUnlockHelp),
              gapField,
              PlainField(
                label: l.admEmail,
                ltr: true,
                value: '',
                onChanged: (v) => email = v.trim(),
              ),
            ],
          ),
        ),
        actions: [
          OPButton(
            label: l.admCancel,
            variant: OPButtonVariant.ghost,
            compact: true,
            onPressed: () => Navigator.pop(c, false),
          ),
          OPButton(
            label: l.admUnlock,
            compact: true,
            onPressed: () => Navigator.pop(c, true),
          ),
        ],
      ),
    );
    if (ok == true && email.contains('@') && mounted) {
      await runWithToast(
        context,
        () => callAdmin(ref, 'adminUnlock', {'email': email}),
        success: l.admUnlocked,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = AdminFormat.of(context);
    final isOwner =
        ref.watch(adminSessionProvider).value!.role == AdminRole.owner;
    final history = ref.watch(
      docsProvider(
        const DocsQuery(
          'loginHistory',
          orderBy: 'createdAt',
          descending: true,
          limit: 1000,
        ),
      ),
    );
    final failures = ref.watch(
      docsProvider(
        const DocsQuery(
          'loginFailures',
          orderBy: 'at',
          descending: true,
          limit: 1000,
        ),
      ),
    );
    final dayAgo = DateTime.now().subtract(const Duration(hours: 24));
    final failed24 = (failures.value ?? const <AdminDoc>[])
        .where((d) => (d.date('at') ?? DateTime(2000)).isAfter(dayAgo))
        .length;
    return AdminPage(
      title: l.admNavLogins,
      subtitle: l.admLoginsSubtitle,
      actions: [
        if (isOwner)
          OPButton(
            label: l.admUnlockAccount,
            icon: Icons.lock_open_rounded,
            compact: true,
            variant: OPButtonVariant.secondary,
            onPressed: _unlock,
          ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SlidingToggle(
            options: [l.admSignIns, l.admFailedSignIns(failed24)],
            selectedIndex: _failures ? 1 : 0,
            onChanged: (i) => setState(() => _failures = i == 1),
          ),
          gapSection,
          if (!_failures)
            AsyncBody(
              value: history,
              onRetry: () => ref.invalidate(docsProvider),
              builder: (rows) => AdminTable<AdminDoc>(
                rows: _kind == null
                    ? rows
                    : rows.where((d) => d.str('kind') == _kind).toList(),
                rowKey: (d) => d.id,
                searchText: (d) =>
                    '${d.str('email')} ${d.str('uid')} ${d.str('country')}',
                exportName: 'onepress-sign-ins',
                emptyTitle: l.admNoSignIns,
                emptyMessage: l.admNoSignInsHelp,
                filters: [
                  FilterDropdown<String>(
                    label: l.admWhere,
                    value: _kind,
                    options: [('admin', l.admAdminPanel), ('shop', l.admShop)],
                    onChanged: (v) => setState(() => _kind = v),
                  ),
                ],
                columns: [
                  AdminColumn(
                    id: 'time',
                    label: l.admTime,
                    flex: 2,
                    sort: (d) =>
                        d.date('createdAt')?.millisecondsSinceEpoch ?? 0,
                    csv: (d) => d.date('createdAt')?.toIso8601String(),
                    cell: (d) => Text(
                      d.date('createdAt') == null
                          ? '—'
                          : f.dateTime(d.date('createdAt')!),
                    ),
                  ),
                  AdminColumn(
                    id: 'who',
                    label: l.admAccount,
                    flex: 3,
                    sort: (d) => d.str('email'),
                    cell: (d) => Text(
                      d.str('email').isEmpty ? d.str('uid') : d.str('email'),
                      textDirection: TextDirection.ltr,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  AdminColumn(
                    id: 'kind',
                    label: l.admWhere,
                    sort: (d) => d.str('kind'),
                    cell: (d) => d.str('kind') == 'admin'
                        ? StatusPill(
                            roleLabel(
                              l,
                              AdminRole.parse(d.str('role')) ??
                                  AdminRole.viewer,
                            ),
                            tone: Tone.info,
                          )
                        : Text(l.admShop),
                  ),
                  AdminColumn(
                    id: 'device',
                    label: l.admDevice,
                    sort: (d) => d.str('device'),
                    cell: (d) => Text(deviceLabel(l, d.str('device'))),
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
                ],
              ),
            )
          else
            AsyncBody(
              value: failures,
              onRetry: () => ref.invalidate(docsProvider),
              builder: (rows) => AdminTable<AdminDoc>(
                rows: rows,
                rowKey: (d) => d.id,
                searchText: (d) =>
                    '${d.str('email')} ${d.str('reason')} ${d.str('country')}',
                exportName: 'onepress-failed-sign-ins',
                emptyTitle: l.admNoFailures,
                emptyMessage: l.admNoFailuresHelp,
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
                    id: 'email',
                    label: l.admEmail,
                    flex: 3,
                    sort: (d) => d.str('email'),
                    cell: (d) =>
                        Text(d.str('email'), textDirection: TextDirection.ltr),
                  ),
                  AdminColumn(
                    id: 'kind',
                    label: l.admWhere,
                    sort: (d) => d.str('kind'),
                    cell: (d) => Text(
                      d.str('kind') == 'shop' ? l.admShop : l.admAdminPanel,
                    ),
                  ),
                  AdminColumn(
                    id: 'reason',
                    label: l.admReason,
                    flex: 2,
                    sort: (d) => d.str('reason'),
                    cell: (d) => Text(d.str('reason')),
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
                ],
              ),
            ),
        ],
      ),
    );
  }
}
