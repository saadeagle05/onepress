import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/theme.dart';
import '../../../app/tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../ui/components/components.dart';
import '../../core/admin_data.dart';
import '../../core/admin_session.dart';
import '../../core/format.dart';
import '../../core/roles.dart';
import '../../ui/widgets.dart';

const supportStatuses = ['new', 'open', 'done'];

String supportStatusLabel(AppLocalizations l, String s) => switch (s) {
  'new' => l.admStatusNew,
  'open' => l.admStatusOpen,
  'done' => l.admStatusDone,
  _ => s,
};

Tone supportTone(String s) => switch (s) {
  'new' => Tone.bad,
  'open' => Tone.warning,
  'done' => Tone.good,
  _ => Tone.neutral,
};

/// Messages from the shop's contact form (`supportMessages`). Each has a
/// status (new → in progress → done), can be given to a team member, and is
/// answered by email from the admin's own mail app.
class SupportPage extends ConsumerStatefulWidget {
  const SupportPage({super.key, this.openId});
  final String? openId;

  @override
  ConsumerState<SupportPage> createState() => _SupportPageState();
}

class _SupportPageState extends ConsumerState<SupportPage> {
  String? _status = 'active';
  bool _mine = false;
  String _q = '';
  late String? _open = widget.openId;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final me = ref.watch(adminSessionProvider).value!;
    final all = ref.watch(
      docsProvider(
        const DocsQuery(
          'supportMessages',
          orderBy: 'createdAt',
          descending: true,
          limit: 1000,
        ),
      ),
    );
    final wide = !context.isMobile && !context.isTablet;
    return AdminPage(
      title: l.admNavSupport,
      subtitle: l.admSupportSubtitle,
      scroll: !wide,
      child: AsyncBody(
        value: all,
        onRetry: () => ref.invalidate(docsProvider),
        builder: (msgs) {
          final q = _q.toLowerCase();
          final rows = msgs.where((d) {
            final s = d.str('status').isEmpty ? 'new' : d.str('status');
            if (_status == 'active' && s == 'done') return false;
            if (_status != null && _status != 'active' && s != _status) {
              return false;
            }
            if (_mine && d.str('assignedTo') != me.uid) return false;
            return q.isEmpty ||
                '${d.str('name')} ${d.str('email')} ${d.str('subject')} ${d.str('message')}'
                    .toLowerCase()
                    .contains(q);
          }).toList();
          final open = msgs.where((d) => d.id == _open).firstOrNull;
          final list = _List(
            rows: rows,
            selected: _open,
            onTap: (d) {
              setState(() => _open = d.id);
              if (!wide) {
                showDialog<void>(
                  context: context,
                  builder: (_) => Dialog.fullscreen(
                    child: SafeArea(
                      child: _Detail(
                        id: d.id,
                        onClose: () => Navigator.pop(context),
                      ),
                    ),
                  ),
                );
              }
            },
          );
          final filters = Wrap(
            spacing: OPSpace.sm,
            runSpacing: OPSpace.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 260,
                child: OPSearchField(
                  hint: l.admSearchMessages,
                  height: 44,
                  onChanged: (v) => setState(() => _q = v),
                ),
              ),
              for (final (value, label) in [
                ('active', l.admNotDone),
                ('new', l.admStatusNew),
                ('open', l.admStatusOpen),
                ('done', l.admStatusDone),
                (null, l.admAll),
              ])
                OPChip(
                  label: label,
                  selected: _status == value,
                  onTap: () => setState(() => _status = value),
                ),
              OPChip(
                label: l.admAssignedToMe,
                selected: _mine,
                onTap: () => setState(() => _mine = !_mine),
              ),
            ],
          );
          if (!wide) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [filters, gapField, list],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              filters,
              gapField,
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 380,
                      child: SingleChildScrollView(child: list),
                    ),
                    const SizedBox(width: OPSpace.lg),
                    Expanded(
                      child: open == null
                          ? EmptyBox(
                              icon: Icons.mark_email_unread_outlined,
                              title: l.admPickMessage,
                              message: l.admPickMessageHelp,
                            )
                          : AdminCard(
                              child: _Detail(
                                key: ValueKey(open.id),
                                id: open.id,
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _List extends StatelessWidget {
  const _List({
    required this.rows,
    required this.selected,
    required this.onTap,
  });
  final List<AdminDoc> rows;
  final String? selected;
  final ValueChanged<AdminDoc> onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = AdminFormat.of(context);
    if (rows.isEmpty) {
      return EmptyBox(
        icon: Icons.inbox_outlined,
        title: l.admNoMessages,
        message: l.admNoMessagesHelp,
      );
    }
    return Column(
      children: [
        for (final d in rows)
          Material(
            color: d.id == selected ? context.op.tint : Colors.transparent,
            borderRadius: OPRadius.mediumAll,
            child: InkWell(
              borderRadius: OPRadius.mediumAll,
              onTap: () => onTap(d),
              child: Padding(
                padding: const EdgeInsets.all(OPSpace.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            d.str('name').isEmpty
                                ? d.str('email')
                                : d.str('name'),
                            style: context.text.titleSmall!.copyWith(
                              fontWeight:
                                  d.str('status') == 'new' ||
                                      d.str('status').isEmpty
                                  ? FontWeight.w700
                                  : null,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          d.date('createdAt') == null
                              ? ''
                              : f.date(d.date('createdAt')!),
                          style: context.text.bodySmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      d.str('subject').isEmpty
                          ? d.str('message')
                          : d.str('subject'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: OPSpace.xs),
                    StatusPill(
                      supportStatusLabel(
                        l,
                        d.str('status').isEmpty ? 'new' : d.str('status'),
                      ),
                      tone: supportTone(
                        d.str('status').isEmpty ? 'new' : d.str('status'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _Detail extends ConsumerWidget {
  const _Detail({super.key, required this.id, this.onClose});
  final String id;
  final VoidCallback? onClose;

  Future<void> _update(
    WidgetRef ref,
    Map<String, dynamic> data,
    String action,
  ) {
    final me = ref.read(adminSessionProvider).value!;
    return saveDoc(ref, 'supportMessages/$id', {
      ...data,
      'history': FieldValue.arrayUnion([
        {
          'at': DateTime.now().millisecondsSinceEpoch,
          'by': me.email,
          'action': action,
        },
      ]),
    });
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final f = AdminFormat.of(context);
    final me = ref.watch(adminSessionProvider).value!;
    final canEdit = me.canWrite(AdminArea.support);
    final d = ref.watch(docProvider('supportMessages/$id')).value;
    // Support staff can't list the team; they can still take a message.
    final team =
        ref
            .watch(docsProvider(const DocsQuery('admins', orderBy: 'email')))
            .value ??
        const <AdminDoc>[];
    if (d == null) return const LoadingBox();
    final status = d.str('status').isEmpty ? 'new' : d.str('status');
    final assigned = d.str('assignedTo');
    final people = <(String, String)>[
      (me.uid, '${me.email} (${l.admYou})'),
      for (final t in team.where(
        (t) => t.id != me.uid && t.str('role').isNotEmpty,
      ))
        (t.id, t.str('email')),
      if (assigned.isNotEmpty &&
          assigned != me.uid &&
          !team.any((t) => t.id == assigned))
        (
          assigned,
          d.str('assignedEmail').isEmpty ? assigned : d.str('assignedEmail'),
        ),
    ];
    final history = ((d['history'] as List?) ?? const [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList()
        .reversed
        .toList();
    return SingleChildScrollView(
      padding: onClose == null
          ? EdgeInsets.zero
          : const EdgeInsets.all(OPSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  d.str('subject').isEmpty ? l.admNoSubject : d.str('subject'),
                  style: context.text.headlineSmall,
                ),
              ),
              if (onClose != null)
                OPIconButton(
                  icon: OPIcons.close,
                  tooltip: l.admClose,
                  onPressed: onClose!,
                ),
            ],
          ),
          const SizedBox(height: OPSpace.sm),
          Text(
            '${d.str('name')} · ${d.str('email')}',
            textDirection: TextDirection.ltr,
            style: context.text.bodyMedium,
          ),
          Text(
            [
              if (d.date('createdAt') != null) f.dateTime(d.date('createdAt')!),
              if (d.str('lang').isNotEmpty) d.str('lang').toUpperCase(),
              if (d.str('uid').isNotEmpty) l.admSignedInShopper,
            ].join(' · '),
            style: context.text.bodySmall!.copyWith(color: context.op.muted),
          ),
          gapField,
          Container(
            padding: const EdgeInsets.all(OPSpace.md),
            decoration: BoxDecoration(
              color: context.op.tint,
              borderRadius: OPRadius.mediumAll,
            ),
            child: SelectableText(d.str('message')),
          ),
          gapSection,
          FormColumns(
            children: [
              SelectField<String>(
                label: l.admStatus,
                value: status,
                options: [
                  for (final s in supportStatuses)
                    (s, supportStatusLabel(l, s)),
                ],
                onChanged: canEdit
                    ? (v) => runWithToast(
                        context,
                        () => _update(ref, {'status': v}, 'status:$v'),
                        success: l.admSaved,
                      )
                    : null,
              ),
              SelectField<String>(
                label: l.admAssignedTo,
                value: assigned.isEmpty ? null : assigned,
                options: people,
                onChanged: canEdit
                    ? (v) => runWithToast(
                        context,
                        () => _update(ref, {
                          'assignedTo': v,
                          'assignedEmail':
                              people
                                  .where((p) => p.$1 == v)
                                  .firstOrNull
                                  ?.$2
                                  .replaceAll(' (${l.admYou})', '') ??
                              '',
                          if (status == 'new') 'status': 'open',
                        }, 'assigned'),
                        success: l.admSaved,
                      )
                    : null,
              ),
            ],
          ),
          gapField,
          Wrap(
            spacing: OPSpace.sm,
            runSpacing: OPSpace.sm,
            children: [
              OPButton(
                label: l.admReplyByEmail,
                icon: Icons.reply_rounded,
                compact: true,
                onPressed: d.str('email').isEmpty
                    ? null
                    : () async {
                        final uri = Uri(
                          scheme: 'mailto',
                          path: d.str('email'),
                          query:
                              'subject=${Uri.encodeComponent('Re: ${d.str('subject').isEmpty ? 'OnePress' : d.str('subject')}')}',
                        );
                        await launchUrl(uri);
                        if (canEdit) {
                          await _update(ref, {
                            'repliedAt': DateTime.now(),
                            if (status == 'new') 'status': 'open',
                          }, 'replied');
                        }
                      },
              ),
              if (canEdit && status != 'done')
                OPButton(
                  label: l.admMarkDone,
                  icon: Icons.check_rounded,
                  compact: true,
                  variant: OPButtonVariant.secondary,
                  onPressed: () => runWithToast(
                    context,
                    () => _update(ref, {'status': 'done'}, 'status:done'),
                    success: l.admSaved,
                  ),
                ),
              if (me.canWrite(AdminArea.newsletter))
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
                    if (await runWithToast(
                      context,
                      () => deleteDoc(ref, 'supportMessages/$id'),
                      success: l.admDeleted,
                    )) {
                      onClose?.call();
                    }
                  },
                ),
            ],
          ),
          const SizedBox(height: OPSpace.xs),
          Text(
            l.admReplyHelp,
            style: context.text.bodySmall!.copyWith(color: context.op.muted),
          ),
          if (history.isNotEmpty) ...[
            gapSection,
            Text(l.admHistory, style: context.text.titleSmall),
            const SizedBox(height: OPSpace.xs),
            for (final h in history)
              Text(
                '${asDate(h['at']) == null ? '' : f.dateTime(asDate(h['at'])!)} · ${h['by']} · ${_action(l, '${h['action']}')}',
                style: context.text.bodySmall,
              ),
          ],
        ],
      ),
    );
  }

  String _action(AppLocalizations l, String a) {
    if (a.startsWith('status:')) {
      return l.admHistoryStatus(supportStatusLabel(l, a.substring(7)));
    }
    return switch (a) {
      'assigned' => l.admHistoryAssigned,
      'replied' => l.admHistoryReplied,
      _ => a,
    };
  }
}
