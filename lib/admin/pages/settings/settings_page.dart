import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import '../../ui/crud.dart';
import '../../ui/doc_editor.dart';
import '../../ui/widgets.dart';

const _project = 'onepress-1e688';

/// Settings (owners only). `settings/public` is read by the shop: name,
/// logos, contact, maintenance mode, cookie and KVKK texts. Below it:
/// private settings (weekly email, backups), the backup list and system
/// health. API keys are never here (see Stores).
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return DocEditorPage(
      title: l.admNavSettings,
      subtitle: l.admSettingsSubtitle,
      path: 'settings/public',
      area: AdminArea.settings,
      fields: (context, d, set, canEdit) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AdminCard(
            title: l.admGeneral,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PlainField(
                  label: l.admSiteName,
                  value: '${d['siteName'] ?? 'OnePress'}',
                  enabled: canEdit,
                  onChanged: (v) => set('siteName', v),
                ),
                gapField,
                I18nField(
                  label: l.admTagline,
                  value: i18nOf(d['tagline']),
                  enabled: canEdit,
                  onChanged: (v) => set('tagline', v),
                ),
                gapField,
                FormColumns(
                  children: [
                    ImageField(
                      label: l.admLogo,
                      folder: 'site',
                      value: '${d['logoUrl'] ?? ''}',
                      enabled: canEdit,
                      onChanged: (v) => set('logoUrl', v),
                    ),
                    ImageField(
                      label: l.admFavicon,
                      folder: 'site',
                      value: '${d['faviconUrl'] ?? ''}',
                      enabled: canEdit,
                      onChanged: (v) => set('faviconUrl', v),
                    ),
                  ],
                ),
                gapField,
                FormColumns(
                  children: [
                    PlainField(
                      label: l.admContactEmail,
                      ltr: true,
                      value: '${d['contactEmail'] ?? ''}',
                      enabled: canEdit,
                      onChanged: (v) => set('contactEmail', v.trim()),
                    ),
                    PlainField(
                      label: l.admInstagram,
                      ltr: true,
                      hint: 'https://instagram.com/…',
                      value:
                          '${d['social.instagram'] ?? (d['social'] is Map ? (d['social'] as Map)['instagram'] ?? '' : '')}',
                      enabled: canEdit,
                      onChanged: (v) => set('social.instagram', v.trim()),
                    ),
                  ],
                ),
                gapField,
                Text(
                  l.admCurrencyNote,
                  style: context.text.bodySmall!.copyWith(
                    color: context.op.muted,
                  ),
                ),
              ],
            ),
          ),
          gapSection,
          AdminCard(
            title: l.admMaintenance,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ToggleField(
                  label: l.admMaintenanceOn,
                  help: l.admMaintenanceHelp,
                  value: (d['maintenance'] as Map?)?['enabled'] == true,
                  onChanged: canEdit
                      ? (v) => set('maintenance.enabled', v)
                      : null,
                ),
                gapField,
                I18nField(
                  label: l.admMaintenanceMessage,
                  multiline: true,
                  value: i18nOf((d['maintenance'] as Map?)?['message']),
                  enabled: canEdit,
                  onChanged: (v) => set('maintenance.message', v),
                ),
              ],
            ),
          ),
          gapSection,
          AdminCard(
            title: l.admCookiesKvkk,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ToggleField(
                  label: l.admCookieBannerOn,
                  value: (d['cookies'] as Map?)?['enabled'] != false,
                  onChanged: canEdit ? (v) => set('cookies.enabled', v) : null,
                ),
                I18nField(
                  label: l.admCookieBannerText,
                  multiline: true,
                  value: i18nOf((d['cookies'] as Map?)?['text']),
                  enabled: canEdit,
                  onChanged: (v) => set('cookies.text', v),
                ),
                gapField,
                I18nField(
                  label: l.admKvkkText,
                  multiline: true,
                  value: i18nOf(d['kvkkText']),
                  enabled: canEdit,
                  onChanged: (v) => set('kvkkText', v),
                ),
                const SizedBox(height: OPSpace.xs),
                Text(
                  l.admKvkkHelp,
                  style: context.text.bodySmall!.copyWith(
                    color: context.op.muted,
                  ),
                ),
              ],
            ),
          ),
          gapSection,
          const _PrivateSettings(),
          gapSection,
          const _Backups(),
          gapSection,
          const _Health(),
        ],
      ),
    );
  }
}

/// `settings/private`: weekly summary email and backups. Saved on its own.
class _PrivateSettings extends ConsumerStatefulWidget {
  const _PrivateSettings();

  @override
  ConsumerState<_PrivateSettings> createState() => _PrivateSettingsState();
}

class _PrivateSettingsState extends ConsumerState<_PrivateSettings> {
  Map<String, dynamic>? _d;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final doc = ref.watch(docProvider('settings/private'));
    _d ??= doc.value == null
        ? null
        : Map<String, dynamic>.from(doc.value!.data);
    final d = _d;
    if (d == null) return const LoadingBox(height: 120);
    return AdminCard(
      title: l.admEmailAndBackups,
      trailing: OPButton(
        label: l.admSave,
        compact: true,
        variant: OPButtonVariant.secondary,
        onPressed: () => runWithToast(
          context,
          () => saveDoc(ref, 'settings/private', {
            for (final k in const [
              'weeklyEmail',
              'weeklyEmailTo',
              'backupsEnabled',
              'backupBucket',
            ])
              if (d.containsKey(k)) k: d[k],
          }),
          success: l.admSaved,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ToggleField(
            label: l.admWeeklyEmail,
            help: l.admWeeklyEmailHelp,
            value: d['weeklyEmail'] == true,
            onChanged: (v) => setState(() => d['weeklyEmail'] = v),
          ),
          PlainField(
            label: l.admWeeklyEmailTo,
            ltr: true,
            value: '${d['weeklyEmailTo'] ?? ''}',
            onChanged: (v) => d['weeklyEmailTo'] = v.trim(),
          ),
          gapField,
          ToggleField(
            label: l.admDailyBackups,
            help: l.admDailyBackupsHelp,
            value: d['backupsEnabled'] != false,
            onChanged: (v) => setState(() => d['backupsEnabled'] = v),
          ),
          PlainField(
            label: l.admBackupBucket,
            ltr: true,
            hint: '$_project-backups',
            help: l.admBackupBucketHelp,
            value: '${d['backupBucket'] ?? ''}',
            onChanged: (v) => d['backupBucket'] = v.trim(),
          ),
        ],
      ),
    );
  }
}

final _backupsProvider = FutureProvider.autoDispose<Map<String, dynamic>>(
  (ref) => callFunction(ref.read(functionsProvider), 'adminListBackups'),
);

class _Backups extends ConsumerWidget {
  const _Backups();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final res = ref.watch(_backupsProvider);
    return AdminCard(
      title: l.admBackups,
      trailing: OPButton(
        label: l.admBackupNow,
        icon: Icons.backup_outlined,
        compact: true,
        variant: OPButtonVariant.secondary,
        onPressed: () async {
          await runWithToast(
            context,
            () => callAdmin(ref, 'adminBackupNow'),
            success: l.admBackupStarted,
          );
          ref.invalidate(_backupsProvider);
        },
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          res.when(
            loading: () => const LoadingBox(height: 80),
            error: (e, _) =>
                Text(l.admErrorWithDetail('$e'), style: context.text.bodySmall),
            data: (r) {
              final list = ((r['backups'] as List?) ?? const [])
                  .map((e) => '$e')
                  .toList();
              if (r['error'] != null) {
                return Text(
                  l.admBackupsUnavailable('${r['bucket']}'),
                  style: context.text.bodySmall,
                );
              }
              if (list.isEmpty) {
                return Text(l.admNoBackups, style: context.text.bodySmall);
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final b in list.take(14))
                    Padding(
                      padding: const EdgeInsets.only(bottom: OPSpace.xs),
                      child: Row(
                        children: [
                          const Icon(Icons.inventory_2_outlined, size: 18),
                          const SizedBox(width: OPSpace.sm),
                          Expanded(
                            child: SelectableText(
                              b,
                              textDirection: TextDirection.ltr,
                              style: context.text.bodySmall,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
          gapField,
          Text(l.admRestoreTitle, style: context.text.titleSmall),
          const SizedBox(height: OPSpace.xs),
          Text(l.admRestoreHelp, style: context.text.bodySmall),
          const SizedBox(height: OPSpace.xs),
          const _Command(
            'gcloud firestore import gs://BUCKET/firestore/DATE --project $_project',
          ),
        ],
      ),
    );
  }
}

/// Whether the background jobs are running: daily stats, price sync,
/// backups, plus links to Firebase's own monitoring.
class _Health extends ConsumerWidget {
  const _Health();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final f = AdminFormat.of(context);
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    final stats = ref
        .watch(docProvider('statsDaily/${dayKey(yesterday)}'))
        .value;
    final sync = ref
        .watch(
          docsProvider(
            const DocsQuery(
              'syncLogs',
              orderBy: 'startedAt',
              descending: true,
              limit: 1,
            ),
          ),
        )
        .value;
    final last = sync?.firstOrNull;
    final backups = ref.watch(_backupsProvider).value;
    final newestBackup = ((backups?['backups'] as List?) ?? const [])
        .map((e) => '$e')
        .firstOrNull;
    Widget row(String label, bool ok, String detail) => Padding(
      padding: const EdgeInsets.only(bottom: OPSpace.sm),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text(detail, style: context.text.bodySmall),
          const SizedBox(width: OPSpace.sm),
          ok
              ? StatusPill(l.admOk, tone: Tone.good)
              : StatusPill(l.admCheck, tone: Tone.warning),
        ],
      ),
    );
    return AdminCard(
      title: l.admSystemHealth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          row(
            l.admHealthStats,
            stats != null && stats.data.isNotEmpty,
            stats != null && stats.data.isNotEmpty
                ? f.date(yesterday)
                : l.admHealthMissing,
          ),
          row(
            l.admHealthSync,
            last != null && last.flag('ok'),
            last?.date('startedAt') == null
                ? l.admHealthMissing
                : f.dateTime(last!.date('startedAt')!),
          ),
          row(
            l.admHealthBackup,
            newestBackup != null,
            newestBackup?.split('/').last ?? l.admHealthMissing,
          ),
          gapField,
          Wrap(
            spacing: OPSpace.sm,
            runSpacing: OPSpace.sm,
            children: [
              for (final (label, path) in [
                (l.admConsoleFunctions, 'functions/logs'),
                (l.admConsoleUsage, 'usage'),
                (l.admConsoleFirestore, 'firestore/databases/-default-/usage'),
              ])
                OPButton(
                  label: label,
                  icon: Icons.open_in_new_rounded,
                  compact: true,
                  variant: OPButtonVariant.ghost,
                  onPressed: () => launchUrl(
                    Uri.parse(
                      'https://console.firebase.google.com/project/$_project/$path',
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Command extends StatelessWidget {
  const _Command(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsetsDirectional.only(start: OPSpace.md),
    decoration: BoxDecoration(
      color: context.op.tint,
      borderRadius: OPRadius.smallAll,
    ),
    child: Row(
      textDirection: TextDirection.ltr,
      children: [
        Expanded(
          child: SelectableText(
            text,
            textDirection: TextDirection.ltr,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
          ),
        ),
        OPIconButton(
          icon: Icons.copy_rounded,
          tooltip: context.l10n.admCopy,
          onPressed: () {
            Clipboard.setData(ClipboardData(text: text));
            showOPToast(context, context.l10n.admCopied);
          },
        ),
      ],
    ),
  );
}
