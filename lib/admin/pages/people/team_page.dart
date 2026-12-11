import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../app/tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../ui/components/components.dart';
import '../../core/admin_data.dart';
import '../../core/admin_session.dart';
import '../../core/format.dart';
import '../../core/roles.dart';
import '../../ui/admin_shell.dart';
import '../../ui/table.dart';
import '../../ui/widgets.dart';

String roleHelp(AppLocalizations l, AdminRole r) => switch (r) {
  AdminRole.owner => l.admRoleOwnerHelp,
  AdminRole.manager => l.admRoleManagerHelp,
  AdminRole.editor => l.admRoleEditorHelp,
  AdminRole.support => l.admRoleSupportHelp,
  AdminRole.viewer => l.admRoleViewerHelp,
};

/// The admin team (owners only): invite by email, change roles, remove.
/// Roles are set by Cloud Functions; nobody can give themselves a role.
class TeamPage extends ConsumerWidget {
  const TeamPage({super.key});

  Future<void> _invite(BuildContext context, WidgetRef ref) async {
    final l = context.l10n;
    var email = '';
    var role = AdminRole.editor;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, setState) => AlertDialog(
          title: Text(l.admInviteAdmin),
          content: SizedBox(
            width: 460,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PlainField(
                  label: l.admEmail,
                  ltr: true,
                  value: '',
                  onChanged: (v) => email = v.trim(),
                ),
                gapField,
                SelectField<AdminRole>(
                  label: l.admRole,
                  value: role,
                  options: [
                    for (final r in AdminRole.values) (r, roleLabel(l, r)),
                  ],
                  onChanged: (v) => setState(() => role = v ?? role),
                ),
                const SizedBox(height: OPSpace.sm),
                Text(roleHelp(l, role), style: context.text.bodySmall),
                gapField,
                Text(
                  l.admInviteHelp,
                  style: context.text.bodySmall!.copyWith(
                    color: context.op.muted,
                  ),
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
              label: l.admInvite,
              compact: true,
              onPressed: () => Navigator.pop(c, true),
            ),
          ],
        ),
      ),
    );
    if (ok != true || !context.mounted) return;
    Map<String, dynamic>? res;
    await runWithToast(context, () async {
      res = await callAdmin(ref, 'adminInvite', {
        'email': email,
        'role': role.name,
      });
    }, success: l.admInvited);
    final link = res?['link'] as String?;
    if (link == null || !context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l.admInviteLinkTitle),
        content: SizedBox(
          width: 520,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.admInviteLinkHelp(email)),
              gapField,
              SelectableText(
                link,
                textDirection: TextDirection.ltr,
                style: context.text.bodySmall,
              ),
            ],
          ),
        ),
        actions: [
          OPButton(
            label: l.admCopy,
            icon: Icons.copy_rounded,
            compact: true,
            variant: OPButtonVariant.secondary,
            onPressed: () {
              Clipboard.setData(ClipboardData(text: link));
              showOPToast(c, l.admCopied);
            },
          ),
          OPButton(
            label: l.admDone,
            compact: true,
            onPressed: () => Navigator.pop(c),
          ),
        ],
      ),
    );
  }

  Future<void> _changeRole(
    BuildContext context,
    WidgetRef ref,
    AdminDoc d,
  ) async {
    final l = context.l10n;
    var role = AdminRole.parse(d.str('role')) ?? AdminRole.viewer;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, setState) => AlertDialog(
          title: Text(d.str('email')),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SelectField<AdminRole>(
                  label: l.admRole,
                  value: role,
                  options: [
                    for (final r in AdminRole.values) (r, roleLabel(l, r)),
                  ],
                  onChanged: (v) => setState(() => role = v ?? role),
                ),
                const SizedBox(height: OPSpace.sm),
                Text(roleHelp(l, role), style: context.text.bodySmall),
              ],
            ),
          ),
          actions: [
            OPButton(
              label: l.admRemoveFromTeam,
              variant: OPButtonVariant.ghost,
              compact: true,
              onPressed: () async {
                if (!await confirmAction(
                  c,
                  title: l.admRemoveFromTeamTitle,
                  message: l.admRemoveFromTeamMessage,
                )) {
                  return;
                }
                if (!c.mounted) return;
                Navigator.pop(c, false);
                if (context.mounted) {
                  await runWithToast(
                    context,
                    () => callAdmin(ref, 'adminRemove', {'uid': d.id}),
                    success: l.admRemoved,
                  );
                }
              },
            ),
            OPButton(
              label: l.admCancel,
              variant: OPButtonVariant.secondary,
              compact: true,
              onPressed: () => Navigator.pop(c, false),
            ),
            OPButton(
              label: l.admSave,
              compact: true,
              onPressed: () => Navigator.pop(c, true),
            ),
          ],
        ),
      ),
    );
    if (ok == true && context.mounted) {
      await runWithToast(
        context,
        () => callAdmin(ref, 'adminSetRole', {'uid': d.id, 'role': role.name}),
        success: l.admSaved,
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final f = AdminFormat.of(context);
    final me = ref.watch(adminSessionProvider).value!;
    final team = ref.watch(
      docsProvider(const DocsQuery('admins', orderBy: 'email')),
    );
    return AdminPage(
      title: l.admNavTeam,
      subtitle: l.admTeamSubtitle,
      actions: [
        OPButton(
          label: l.admInviteAdmin,
          icon: OPIcons.add,
          compact: true,
          onPressed: () => _invite(context, ref),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AsyncBody(
            value: team,
            onRetry: () => ref.invalidate(docsProvider),
            builder: (rows) => AdminTable<AdminDoc>(
              rows: rows.where((d) => d.str('role').isNotEmpty).toList(),
              rowKey: (d) => d.id,
              searchText: (d) => '${d.str('email')} ${d.str('name')}',
              exportName: 'onepress-team',
              onTap: (d) => d.id == me.uid
                  ? showOPToast(
                      context,
                      l.admCantChangeOwnRole,
                      icon: OPIcons.info,
                    )
                  : _changeRole(context, ref, d),
              columns: [
                AdminColumn(
                  id: 'email',
                  label: l.admEmail,
                  flex: 3,
                  sort: (d) => d.str('email'),
                  cell: (d) => Text(
                    d.id == me.uid
                        ? '${d.str('email')} (${l.admYou})'
                        : d.str('email'),
                    textDirection: TextDirection.ltr,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                AdminColumn(
                  id: 'role',
                  label: l.admRole,
                  sort: (d) => AdminRole.parse(d.str('role'))?.index ?? 9,
                  cell: (d) => StatusPill(
                    roleLabel(
                      l,
                      AdminRole.parse(d.str('role')) ?? AdminRole.viewer,
                    ),
                    tone: Tone.info,
                  ),
                ),
                AdminColumn(
                  id: 'last',
                  label: l.admLastSignIn,
                  flex: 2,
                  sort: (d) => d.date('lastLogin')?.millisecondsSinceEpoch ?? 0,
                  csv: (d) => d.date('lastLogin')?.toIso8601String(),
                  cell: (d) => Text(
                    d.date('lastLogin') == null
                        ? l.admNeverSignedIn
                        : f.dateTime(d.date('lastLogin')!),
                  ),
                ),
                AdminColumn(
                  id: 'invited',
                  label: l.admInvitedOn,
                  visible: false,
                  sort: (d) => d.date('invitedAt')?.millisecondsSinceEpoch ?? 0,
                  cell: (d) => Text(
                    d.date('invitedAt') == null
                        ? '—'
                        : f.date(d.date('invitedAt')!),
                  ),
                ),
              ],
            ),
          ),
          gapSection,
          AdminCard(
            title: l.admRolesExplained,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final r in AdminRole.values)
                  Padding(
                    padding: const EdgeInsets.only(bottom: OPSpace.sm),
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '${roleLabel(l, r)}: ',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          TextSpan(text: roleHelp(l, r)),
                        ],
                      ),
                    ),
                  ),
                Text(
                  l.admMfaRule,
                  style: context.text.bodySmall!.copyWith(
                    color: context.op.muted,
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
