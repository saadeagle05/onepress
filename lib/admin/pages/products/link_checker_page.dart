import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../l10n/l10n.dart';
import '../../../ui/components/components.dart';
import '../../core/admin_data.dart';
import '../../core/admin_session.dart';
import '../../core/format.dart';
import '../../core/labels.dart';
import '../../core/roles.dart';
import '../../ui/table.dart';
import '../../ui/widgets.dart';

/// Checks every store link from the server and lists the results.
class LinkCheckerPage extends ConsumerStatefulWidget {
  const LinkCheckerPage({super.key});

  @override
  ConsumerState<LinkCheckerPage> createState() => _LinkCheckerPageState();
}

class _LinkCheckerPageState extends ConsumerState<LinkCheckerPage> {
  bool _busy = false;
  String? _state = 'broken';

  Future<void> _run() async {
    final l = context.l10n;
    setState(() => _busy = true);
    try {
      final r = await callAdmin(ref, 'adminCheckLinks');
      if (mounted) {
        showOPToast(
          context,
          l.admLinksChecked(
            r['checked'] as int? ?? 0,
            r['broken'] as int? ?? 0,
            r['blocked'] as int? ?? 0,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        showOPToast(context, l.admErrorWithDetail('$e'), icon: OPIcons.info);
      }
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = AdminFormat.of(context);
    final canEdit = ref
        .watch(adminSessionProvider)
        .value!
        .canWrite(AdminArea.products);
    final checks = ref.watch(docsProvider(const DocsQuery('linkChecks')));
    return AdminPage(
      title: l.admLinkChecker,
      subtitle: l.admLinkCheckerSubtitle,
      actions: [
        OPButton(
          label: l.admBack,
          icon: OPIcons.back,
          variant: OPButtonVariant.ghost,
          compact: true,
          onPressed: () => context.go('/admin/products'),
        ),
        if (canEdit)
          OPButton(
            label: l.admCheckAllLinks,
            icon: Icons.link_rounded,
            compact: true,
            state: _busy ? OPButtonState.loading : OPButtonState.idle,
            onPressed: _busy ? null : _run,
          ),
      ],
      child: AsyncBody(
        value: checks,
        builder: (all) => AdminTable<AdminDoc>(
          rows: [
            for (final c in all)
              if (_state == null || c.str('state') == _state) c,
          ],
          rowKey: (c) => c.id,
          exportName: 'onepress-link-checks',
          searchText: (c) => '${c.str('productId')} ${c.str('url')}',
          emptyTitle: l.admNoLinkProblems,
          emptyMessage: l.admNoLinkProblemsMessage,
          onTap: (c) => context.go(
            '/admin/products/${Uri.encodeComponent(c.str('productId'))}',
          ),
          filters: [
            FilterDropdown<String>(
              label: l.admStatus,
              value: _state,
              options: [
                ('broken', l.admLinkBroken),
                ('blocked', l.admLinkBlocked),
                ('ok', l.admLinkOk),
              ],
              onChanged: (v) => setState(() => _state = v),
            ),
          ],
          columns: [
            AdminColumn(
              id: 'product',
              label: l.admProduct,
              sort: (c) => c.str('productId'),
              cell: (c) => Text(c.str('productId')),
            ),
            AdminColumn(
              id: 'store',
              label: l.admStore,
              sort: (c) => c.str('store'),
              cell: (c) => Text(storeLabel(c.str('store'))),
            ),
            AdminColumn(
              id: 'state',
              label: l.admStatus,
              sort: (c) => c.str('state'),
              cell: (c) => StatusPill(
                switch (c.str('state')) {
                  'ok' => l.admLinkOk,
                  'blocked' => l.admLinkBlocked,
                  _ => l.admLinkBroken,
                },
                tone: switch (c.str('state')) {
                  'ok' => Tone.good,
                  'blocked' => Tone.warning,
                  _ => Tone.bad,
                },
              ),
            ),
            AdminColumn(
              id: 'code',
              label: l.admHttpCode,
              numeric: true,
              flex: 1,
              sort: (c) => c.numOr('status'),
              cell: (c) => Text('${c.numOr('status') ?? '—'}'),
            ),
            AdminColumn(
              id: 'url',
              label: l.admLink,
              flex: 4,
              csv: (c) => c.str('url'),
              cell: (c) => InkWell(
                onTap: () => launchUrl(
                  Uri.parse(c.str('url')),
                  webOnlyWindowName: '_blank',
                ),
                child: Text(
                  c.str('url'),
                  textDirection: TextDirection.ltr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            AdminColumn(
              id: 'checked',
              label: l.admChecked,
              sort: (c) => c.date('checkedAt'),
              cell: (c) => Text(fmt.dateTime(c.date('checkedAt'))),
            ),
          ],
        ),
      ),
    );
  }
}
