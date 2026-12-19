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
import '../../core/labels.dart';
import '../../core/roles.dart';
import '../../ui/widgets.dart';

const storeKeys = ['amazon', 'trendyol', 'shein', 'aliexpress'];

/// The AliExpress import runs on GitHub Actions (free), not Cloud
/// Functions, so Firebase can stay on the free plan. "Import products"
/// opens this page, where "Run workflow" starts it at once.
final _aliexpressWorkflow = Uri.parse(
  'https://github.com/saadeagle05/onepress/actions/workflows/aliexpress-import.yml',
);

/// The Firebase secrets each store's connection needs. Their values are
/// set from a terminal and never pass through the admin panel.
const storeSecrets = {
  'amazon': [
    'AMAZON_CREATORS_CREDENTIAL_ID',
    'AMAZON_CREATORS_CREDENTIAL_SECRET',
    'AMAZON_PARTNER_TAG',
  ],
  'trendyol': ['TRENDYOL_API_KEY'],
  'shein': ['SHEIN_API_KEY'],
  'aliexpress': [
    'ALIEXPRESS_APP_KEY',
    'ALIEXPRESS_APP_SECRET',
    'ALIEXPRESS_TRACKING_ID',
  ],
};

/// Default estimate numbers, the same as the daily stats function uses.
const defaultRates = {
  'conversionRate': 0.02,
  'averageOrder': 600,
  'commissionRate': 0.05,
};

/// One card per store: connection, last sync, "Sync now", the tracking
/// code added to links, and the numbers used to estimate earnings.
class StoresPage extends ConsumerWidget {
  const StoresPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final s = ref.watch(adminSessionProvider).value!;
    final canSync = s.canWrite(AdminArea.stores);
    return AdminPage(
      title: l.admNavStores,
      subtitle: l.admStoresSubtitle,
      actions: [
        if (canSync)
          OPButton(
            label: l.admSyncAll,
            icon: Icons.sync_rounded,
            compact: true,
            onPressed: () => runWithToast(
              context,
              () => callAdmin(ref, 'adminSyncNow'),
              success: l.admSyncDone,
            ),
          ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final k in storeKeys) ...[_StoreCard(storeKey: k), gapSection],
          const _SecretsHelp(),
        ],
      ),
    );
  }
}

class _StoreCard extends ConsumerWidget {
  const _StoreCard({required this.storeKey});
  final String storeKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final f = AdminFormat.of(context);
    final s = ref.watch(adminSessionProvider).value!;
    final status = ref.watch(docProvider('storeStatus/$storeKey')).value;
    final rates = ref.watch(docProvider('stores/$storeKey')).value;
    final public = ref.watch(docProvider('settings/public')).value;
    final connected = status?.flag('connected') ?? false;
    final lastSync = status?.date('lastSync');
    final lastError = status?.str('lastError') ?? '';
    final tracking = public?.str('affiliate.$storeKey') ?? '';
    return AdminCard(
      title: storeLabel(storeKey),
      trailing: s.canWrite(AdminArea.stores)
          ? OPButton(
              label: l.admSyncNow,
              icon: Icons.sync_rounded,
              compact: true,
              variant: OPButtonVariant.secondary,
              onPressed: () => runWithToast(
                context,
                () => callAdmin(ref, 'adminSyncNow', {'store': storeKey}),
                success: l.admSyncDone,
              ),
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: OPSpace.sm,
            runSpacing: OPSpace.sm,
            children: [
              connected
                  ? StatusPill(l.admConnected, tone: Tone.good)
                  : StatusPill(l.admNotConnected, tone: Tone.warning),
              if (lastError.isNotEmpty)
                StatusPill(l.admLastSyncFailed, tone: Tone.bad),
            ],
          ),
          gapField,
          StatGrid(
            minWidth: 160,
            children: [
              StatTile(
                label: l.admLastSync,
                value: lastSync == null ? '—' : f.dateTime(lastSync),
              ),
              StatTile(
                label: l.admNavProducts,
                value: f.number(status?.numOr('products') ?? 0),
              ),
            ],
          ),
          if (storeKey == 'aliexpress' && s.canWrite(AdminArea.stores)) ...[
            gapField,
            Text(l.admImportProductsHelp, style: context.text.bodySmall),
            const SizedBox(height: OPSpace.sm),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: OPButton(
                label: l.admImportProducts,
                icon: Icons.open_in_new_rounded,
                compact: true,
                variant: OPButtonVariant.secondary,
                onPressed: () => launchUrl(
                  _aliexpressWorkflow,
                  webOnlyWindowName: '_blank',
                ),
              ),
            ),
          ],
          if (lastError.isNotEmpty) ...[
            gapField,
            Text(
              lastError,
              style: context.text.bodySmall!.copyWith(
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          ],
          if (!connected) ...[
            gapField,
            Text(
              l.admNotConnectedHelp,
              style: context.text.bodySmall!.copyWith(color: context.op.muted),
            ),
          ],
          const Divider(height: OPSpace.xl * 2),
          _ValueRow(
            label: l.admTrackingCode,
            help: l.admTrackingCodeHelp,
            value: tracking.isEmpty ? l.admNotSet : tracking,
            ltr: true,
            onEdit: s.canWrite(AdminArea.settings)
                ? () => _edit(
                    context,
                    ref,
                    l.admTrackingCode,
                    {'value': tracking},
                    (v) => saveDoc(ref, 'settings/public', {
                      'affiliate': {storeKey: '${v['value']}'.trim()},
                    }),
                  )
                : null,
          ),
          gapField,
          _ValueRow(
            label: l.admEstimateNumbers,
            help: l.admEstimateNumbersHelp,
            value: l.admEstimateSummary(
              f.percent(
                (rates?.numOr('conversionRate') ??
                        defaultRates['conversionRate']!)
                    .toDouble(),
              ),
              f.price(
                rates?.numOr('averageOrder') ?? defaultRates['averageOrder']!,
              ),
              f.percent(
                (rates?.numOr('commissionRate') ??
                        defaultRates['commissionRate']!)
                    .toDouble(),
              ),
            ),
            onEdit: s.canWrite(AdminArea.stores)
                ? () => _edit(
                    context,
                    ref,
                    l.admEstimateNumbers,
                    {
                      'conversionRate':
                          rates?.numOr('conversionRate') ??
                          defaultRates['conversionRate'],
                      'averageOrder':
                          rates?.numOr('averageOrder') ??
                          defaultRates['averageOrder'],
                      'commissionRate':
                          rates?.numOr('commissionRate') ??
                          defaultRates['commissionRate'],
                    },
                    (v) => saveDoc(ref, 'stores/$storeKey', {
                      for (final e in v.entries)
                        e.key:
                            num.tryParse('${e.value}'.replaceAll(',', '.')) ??
                            defaultRates[e.key],
                    }),
                  )
                : null,
          ),
        ],
      ),
    );
  }

  Future<void> _edit(
    BuildContext context,
    WidgetRef ref,
    String title,
    Map<String, Object?> values,
    Future<void> Function(Map<String, Object?>) save,
  ) async {
    final l = context.l10n;
    final data = {...values};
    final labels = {
      'value': title,
      'conversionRate': l.admConversionRate,
      'averageOrder': l.admAverageOrder,
      'commissionRate': l.admCommissionRate,
    };
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(title),
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final k in values.keys) ...[
                PlainField(
                  label: labels[k] ?? k,
                  ltr: true,
                  number: k != 'value',
                  value: '${data[k] ?? ''}',
                  onChanged: (v) => data[k] = v,
                ),
                gapField,
              ],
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
            label: l.admSave,
            compact: true,
            onPressed: () => Navigator.pop(c, true),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await runWithToast(context, () => save(data), success: l.admSaved);
    }
  }
}

class _ValueRow extends StatelessWidget {
  const _ValueRow({
    required this.label,
    required this.value,
    this.help,
    this.onEdit,
    this.ltr = false,
  });
  final String label;
  final String value;
  final String? help;
  final VoidCallback? onEdit;
  final bool ltr;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: context.text.titleSmall),
              const SizedBox(height: 2),
              Text(value, textDirection: ltr ? TextDirection.ltr : null),
              if (help != null)
                Text(
                  help!,
                  style: context.text.bodySmall!.copyWith(
                    color: context.op.muted,
                  ),
                ),
            ],
          ),
        ),
        if (onEdit != null)
          OPIconButton(
            icon: Icons.edit_outlined,
            tooltip: context.l10n.admEdit,
            onPressed: onEdit,
          ),
      ],
    );
  }
}

/// How to set the API keys. They are never shown or saved here.
class _SecretsHelp extends StatelessWidget {
  const _SecretsHelp();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AdminCard(
      title: l.admApiKeys,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.lock_outline_rounded,
                size: 20,
                color: context.op.muted,
              ),
              const SizedBox(width: OPSpace.sm),
              Expanded(child: Text(l.admApiKeysHelp)),
            ],
          ),
          gapField,
          for (final e in storeSecrets.entries) ...[
            Text(storeLabel(e.key), style: context.text.titleSmall),
            const SizedBox(height: OPSpace.xs),
            for (final name in e.value)
              _Command('firebase functions:secrets:set $name'),
            gapField,
          ],
          Text(l.admApiKeysAfter, style: context.text.bodySmall),
          const SizedBox(height: OPSpace.xs),
          const _Command('firebase deploy --only functions'),
        ],
      ),
    );
  }
}

class _Command extends StatelessWidget {
  const _Command(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: OPSpace.xs),
    child: Container(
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
    ),
  );
}
