import 'dart:convert';
import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../app/tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../ui/components/components.dart';
import '../../core/admin_data.dart';
import '../../core/admin_session.dart';
import '../../core/files.dart';
import '../../core/format.dart';
import '../../core/labels.dart';
import '../../core/roles.dart';
import '../../ui/widgets.dart';
import 'users_page.dart';

final _userProvider = FutureProvider.autoDispose
    .family<Map<String, dynamic>, String>(
      (ref, uid) => callFunction(ref.read(functionsProvider), 'adminGetUser', {
        'uid': uid,
      }),
    );

/// One shopper: account, profile, activity, sign-ins and team notes, with
/// disable / password reset / KVKK export / delete.
class UserDetailPage extends ConsumerStatefulWidget {
  const UserDetailPage({super.key, required this.uid});
  final String uid;

  @override
  ConsumerState<UserDetailPage> createState() => _UserDetailPageState();
}

class _UserDetailPageState extends ConsumerState<UserDetailPage> {
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = AdminFormat.of(context);
    final canEdit = ref
        .watch(adminSessionProvider)
        .value!
        .canWrite(AdminArea.users);
    final user = ref.watch(_userProvider(widget.uid));
    final notes = ref.watch(docProvider('userNotes/${widget.uid}')).value;
    return AsyncBody(
      value: user,
      onRetry: () => ref.invalidate(_userProvider(widget.uid)),
      builder: (u) {
        final email = '${u['email'] ?? ''}';
        final disabled = u['disabled'] == true;
        final name = '${u['name'] ?? ''}';
        final profile = Map<String, dynamic>.from(
          (u['profile'] as Map?) ?? const {},
        );
        final counts = Map<String, dynamic>.from(
          (u['counts'] as Map?) ?? const {},
        );
        final logins = ((u['logins'] as List?) ?? const [])
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
        final noteList = ((notes?['notes'] as List?) ?? const [])
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList()
            .reversed
            .toList();
        return AdminPage(
          title: name.isEmpty ? email : name,
          subtitle: name.isEmpty ? null : email,
          actions: [
            OPButton(
              label: l.admBack,
              icon: Icons.arrow_back_rounded,
              compact: true,
              variant: OPButtonVariant.ghost,
              onPressed: () => context.go('/admin/users'),
            ),
            if (canEdit) ...[
              OPButton(
                label: disabled ? l.admEnableAccount : l.admDisableAccount,
                compact: true,
                variant: OPButtonVariant.secondary,
                onPressed: () async {
                  if (!disabled &&
                      !await confirmAction(
                        context,
                        title: l.admDisableTitle,
                        message: l.admDisableMessage,
                      )) {
                    return;
                  }
                  if (!context.mounted) return;
                  await runWithToast(
                    context,
                    () => callAdmin(ref, 'adminSetUserDisabled', {
                      'uid': widget.uid,
                      'disabled': !disabled,
                    }),
                    success: l.admSaved,
                  );
                  ref.invalidate(_userProvider(widget.uid));
                },
              ),
              if (email.isNotEmpty &&
                  ((u['providers'] as List?) ?? const []).contains('password'))
                OPButton(
                  label: l.admSendPasswordReset,
                  compact: true,
                  variant: OPButtonVariant.secondary,
                  onPressed: () async {
                    if (!await confirmAction(
                      context,
                      title: l.admSendPasswordReset,
                      message: l.admPasswordResetMessage(email),
                    )) {
                      return;
                    }
                    if (!context.mounted) return;
                    await runWithToast(
                      context,
                      () => fb.FirebaseAuth.instance.sendPasswordResetEmail(
                        email: email,
                      ),
                      success: l.admPasswordResetSent,
                    );
                  },
                ),
            ],
            OPButton(
              label: l.admExportData,
              icon: Icons.download_rounded,
              compact: true,
              variant: OPButtonVariant.secondary,
              onPressed: () => runWithToast(context, () async {
                final data = await callAdmin(ref, 'adminExportUser', {
                  'uid': widget.uid,
                });
                final json = const JsonEncoder.withIndent('  ').convert(data);
                await downloadBytes(
                  'onepress-user-${widget.uid}.json',
                  Uint8List.fromList(utf8.encode(json)),
                  'application/json',
                );
              }, success: l.admDownloaded),
            ),
            if (canEdit)
              OPButton(
                label: l.admDeleteAccount,
                compact: true,
                variant: OPButtonVariant.ghost,
                onPressed: () async {
                  if (!await confirmAction(
                    context,
                    title: l.admDeleteAccountTitle,
                    message: l.admDeleteAccountMessage,
                  )) {
                    return;
                  }
                  if (!context.mounted) return;
                  final ok = await runWithToast(
                    context,
                    () =>
                        callAdmin(ref, 'adminDeleteUser', {'uid': widget.uid}),
                    success: l.admDeleted,
                  );
                  if (ok && context.mounted) {
                    ref.invalidate(usersProvider);
                    context.go('/admin/users');
                  }
                },
              ),
          ],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: OPSpace.sm,
                runSpacing: OPSpace.sm,
                children: [
                  disabled
                      ? StatusPill(l.admDisabled, tone: Tone.bad)
                      : StatusPill(l.admActive, tone: Tone.good),
                  u['emailVerified'] == true
                      ? StatusPill(l.admEmailVerified, tone: Tone.good)
                      : StatusPill(l.admEmailNotVerified, tone: Tone.warning),
                  for (final p in (u['providers'] as List?) ?? const [])
                    StatusPill(providerLabel('$p'), tone: Tone.info),
                ],
              ),
              gapSection,
              StatGrid(
                minWidth: 170,
                children: [
                  StatTile(
                    label: l.admJoined,
                    value: asDate(u['createdAt']) == null
                        ? '—'
                        : f.date(asDate(u['createdAt'])!),
                  ),
                  StatTile(
                    label: l.admLastSignIn,
                    value: asDate(u['lastLogin']) == null
                        ? '—'
                        : f.dateTime(asDate(u['lastLogin'])!),
                  ),
                  for (final e in counts.entries)
                    StatTile(
                      label: _countLabel(l, e.key),
                      value: f.number((e.value as num?) ?? 0),
                    ),
                ],
              ),
              gapSection,
              AdminCard(
                title: l.admProfile,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Row(l.admUserId, widget.uid, ltr: true),
                    if (profile['country'] != null)
                      _Row(
                        l.admCountry,
                        countryLabel(l, '${profile['country']}'),
                      ),
                    if (profile['language'] != null)
                      _Row(
                        l.admLanguage,
                        '${profile['language']}'.toUpperCase(),
                      ),
                    if (profile['gender'] != null)
                      _Row(l.admGender, genderLabel(l, '${profile['gender']}')),
                  ],
                ),
              ),
              gapSection,
              AdminCard(
                title: l.admRecentSignIns,
                child: logins.isEmpty
                    ? Text(
                        l.admNoSignIns,
                        style: context.text.bodySmall!.copyWith(
                          color: context.op.muted,
                        ),
                      )
                    : Column(
                        children: [
                          for (final s in logins)
                            _Row(
                              asDate(s['at']) == null
                                  ? '—'
                                  : f.dateTime(asDate(s['at'])!),
                              [
                                deviceLabel(l, '${s['device']}'),
                                if ('${s['method']}'.isNotEmpty)
                                  providerLabel('${s['method']}'),
                              ].join(' · '),
                            ),
                        ],
                      ),
              ),
              gapSection,
              AdminCard(
                title: l.admTeamNotes,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l.admTeamNotesHelp,
                      style: context.text.bodySmall!.copyWith(
                        color: context.op.muted,
                      ),
                    ),
                    gapField,
                    TextField(
                      controller: _note,
                      minLines: 2,
                      maxLines: 5,
                      decoration: InputDecoration(hintText: l.admAddNoteHint),
                    ),
                    const SizedBox(height: OPSpace.sm),
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: OPButton(
                        label: l.admAddNote,
                        compact: true,
                        onPressed: () async {
                          final text = _note.text.trim();
                          if (text.isEmpty) return;
                          if (await runWithToast(
                            context,
                            () => callAdmin(ref, 'adminNote', {
                              'uid': widget.uid,
                              'text': text,
                            }),
                            success: l.admSaved,
                          )) {
                            _note.clear();
                          }
                        },
                      ),
                    ),
                    for (final n in noteList) ...[
                      const Divider(height: OPSpace.xl),
                      Text('${n['text']}'),
                      const SizedBox(height: 2),
                      Text(
                        '${n['by'] ?? ''} · ${asDate(n['at']) == null ? '' : f.dateTime(asDate(n['at'])!)}',
                        style: context.text.bodySmall!.copyWith(
                          color: context.op.muted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _countLabel(AppLocalizations l, String key) => switch (key) {
    'saved' => l.admSavedItems,
    'favorites' => l.admFavorites,
    'outfits' || 'savedOutfits' => l.admSavedLooks,
    _ => key,
  };
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value, {this.ltr = false});
  final String label;
  final String value;
  final bool ltr;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: OPSpace.xs),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 180,
          child: Text(
            label,
            style: context.text.bodySmall!.copyWith(color: context.op.muted),
          ),
        ),
        Expanded(
          child: SelectableText(
            value,
            textDirection: ltr ? TextDirection.ltr : null,
          ),
        ),
      ],
    ),
  );
}
