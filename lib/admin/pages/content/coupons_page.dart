import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/l10n.dart';
import '../../core/admin_data.dart';
import '../../core/format.dart';
import '../../core/labels.dart';
import '../../core/roles.dart';
import '../../ui/crud.dart';
import '../../ui/table.dart';
import '../../ui/widgets.dart';

/// Whether a coupon or campaign shows now: switched on and inside its dates.
/// Expired ones hide by themselves in the shop.
(String, Tone) liveState(
  AppLocalizations l,
  AdminDoc d, {
  String endField = 'expiresAt',
}) {
  final now = DateTime.now();
  final start = asDate(d['startsAt']);
  final end = asDate(d[endField]);
  if (!d.flag('active')) return (l.admHidden, Tone.neutral);
  if (end != null && end.isBefore(now)) return (l.admExpired, Tone.bad);
  if (start != null && start.isAfter(now)) return (l.admScheduled, Tone.info);
  return (l.admLive, Tone.good);
}

class CouponsPage extends ConsumerWidget {
  const CouponsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final f = AdminFormat.of(context);
    return CrudPage(
      title: l.admNavCoupons,
      subtitle: l.admCouponsSubtitle,
      collection: 'coupons',
      area: AdminArea.marketing,
      itemName: (l) => l.admCoupon,
      orderBy: 'expiresAt',
      descending: true,
      defaults: const {'active': true, 'store': 'trendyol'},
      searchText: (d) =>
          '${d.str('code')} ${d.str('title.en')} ${d.str('store')}',
      validate: (l, d) =>
          '${d['code'] ?? ''}'.trim().isEmpty &&
              '${d['link'] ?? ''}'.trim().isEmpty
          ? l.admCouponNeedsCode
          : null,
      columns: [
        AdminColumn(
          id: 'title',
          label: l.admTitle,
          flex: 3,
          sort: (d) => d.str('title.en'),
          cell: (d) => Text(
            d.str('title.en').isEmpty ? d.str('code') : d.str('title.en'),
          ),
        ),
        AdminColumn(
          id: 'code',
          label: l.admCode,
          sort: (d) => d.str('code'),
          cell: (d) => SelectableText(d.str('code')),
        ),
        AdminColumn(
          id: 'store',
          label: l.admStore,
          sort: (d) => d.str('store'),
          cell: (d) => Text(storeLabel(d.str('store'))),
        ),
        AdminColumn(
          id: 'ends',
          label: l.admEnds,
          sort: (d) => asDate(d['expiresAt'])?.millisecondsSinceEpoch ?? 0,
          cell: (d) => Text(
            asDate(d['expiresAt']) == null
                ? '—'
                : f.date(asDate(d['expiresAt'])!),
          ),
        ),
        AdminColumn(
          id: 'state',
          label: l.admStatus,
          sort: (d) => liveState(l, d).$1,
          csv: (d) => liveState(l, d).$1,
          cell: (d) {
            final (label, tone) = liveState(l, d);
            return StatusPill(label, tone: tone);
          },
        ),
      ],
      fields: (context, d, set, canEdit) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SelectField<String>(
            label: l.admStore,
            value: d['store'] as String?,
            options: [
              for (final s in const ['amazon', 'trendyol', 'shein'])
                (s, storeLabel(s)),
            ],
            onChanged: canEdit ? (v) => set('store', v) : null,
          ),
          gapField,
          FormColumns(
            children: [
              PlainField(
                label: l.admCode,
                ltr: true,
                value: '${d['code'] ?? ''}',
                enabled: canEdit,
                onChanged: (v) => set('code', v.trim().toUpperCase()),
              ),
              PlainField(
                label: l.admLink,
                ltr: true,
                hint: 'https://',
                value: '${d['link'] ?? ''}',
                enabled: canEdit,
                onChanged: (v) => set('link', v.trim()),
              ),
            ],
          ),
          gapField,
          I18nField(
            label: l.admTitle,
            maxLength: 80,
            value: i18nOf(d['title']),
            enabled: canEdit,
            onChanged: (v) => set('title', v),
          ),
          gapField,
          I18nField(
            label: l.admDescription,
            multiline: true,
            value: i18nOf(d['description']),
            enabled: canEdit,
            onChanged: (v) => set('description', v),
          ),
          gapField,
          FormColumns(
            children: [
              DateField(
                label: l.admStarts,
                value: asDate(d['startsAt']),
                onChanged: (v) => canEdit ? set('startsAt', v) : null,
              ),
              DateField(
                label: l.admExpires,
                value: asDate(d['expiresAt']),
                onChanged: (v) => canEdit ? set('expiresAt', v) : null,
              ),
            ],
          ),
          ToggleField(
            label: l.admShown,
            help: l.admCouponShownHelp,
            value: d['active'] != false,
            onChanged: canEdit ? (v) => set('active', v) : null,
          ),
        ],
      ),
    );
  }
}
