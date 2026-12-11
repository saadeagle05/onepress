import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/l10n.dart';
import '../../core/format.dart';
import '../../core/roles.dart';
import '../../ui/crud.dart';
import '../../ui/product_picker.dart';
import '../../ui/table.dart';
import '../../ui/widgets.dart';
import 'coupons_page.dart';

/// Landing pages (`campaigns/{slug}`, shown at /c/{slug}): a banner, a
/// title and a hand-picked list of products, between two dates.
class CampaignsPage extends ConsumerWidget {
  const CampaignsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final f = AdminFormat.of(context);
    return CrudPage(
      title: l.admNavCampaigns,
      subtitle: l.admCampaignsSubtitle,
      collection: 'campaigns',
      area: AdminArea.marketing,
      itemName: (l) => l.admCampaign,
      defaults: const {'active': false},
      searchText: (d) => '${d.id} ${d.str('title.en')}',
      idFor: (d) => slugify('${d['slug'] ?? ''}'),
      validate: (l, d) =>
          slugify('${d['slug'] ?? ''}').isEmpty ||
              '${(d['title'] as Map?)?['en'] ?? ''}'.trim().isEmpty
          ? l.admCampaignNeeds
          : null,
      columns: [
        AdminColumn(
          id: 'title',
          label: l.admTitle,
          flex: 3,
          sort: (d) => d.str('title.en'),
          cell: (d) => Text(d.str('title.en')),
        ),
        AdminColumn(
          id: 'link',
          label: l.admLink,
          flex: 2,
          cell: (d) => SelectableText('/c/${d.id}'),
          csv: (d) => '/c/${d.id}',
        ),
        AdminColumn(
          id: 'products',
          label: l.admNavProducts,
          numeric: true,
          sort: (d) => ((d['productIds'] as List?) ?? const []).length,
          cell: (d) =>
              Text(f.number(((d['productIds'] as List?) ?? const []).length)),
        ),
        AdminColumn(
          id: 'ends',
          label: l.admEnds,
          sort: (d) => asDate(d['endsAt'])?.millisecondsSinceEpoch ?? 0,
          cell: (d) => Text(
            asDate(d['endsAt']) == null ? '—' : f.date(asDate(d['endsAt'])!),
          ),
        ),
        AdminColumn(
          id: 'state',
          label: l.admStatus,
          csv: (d) => liveState(l, d, endField: 'endsAt').$1,
          cell: (d) {
            final (label, tone) = liveState(l, d, endField: 'endsAt');
            return StatusPill(label, tone: tone);
          },
        ),
      ],
      fields: (context, d, set, canEdit) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PlainField(
            label: l.admAddressSlug,
            help: l.admAddressSlugHelp,
            ltr: true,
            hint: 'ramazan-2027',
            value: '${d['slug'] ?? ''}',
            enabled: canEdit && d['createdAt'] == null,
            onChanged: (v) => set('slug', slugify(v)),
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
            label: l.admSubtitle,
            multiline: true,
            value: i18nOf(d['subtitle']),
            enabled: canEdit,
            onChanged: (v) => set('subtitle', v),
          ),
          gapField,
          ImageField(
            label: l.admBanner,
            folder: 'campaigns',
            value: '${d['banner'] ?? ''}',
            enabled: canEdit,
            onChanged: (v) => set('banner', v),
          ),
          gapField,
          ProductPickerField(
            label: l.admNavProducts,
            max: 60,
            enabled: canEdit,
            ids: ((d['productIds'] as List?) ?? const []).cast<String>(),
            onChanged: (v) => set('productIds', v),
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
                label: l.admEnds,
                value: asDate(d['endsAt']),
                onChanged: (v) => canEdit ? set('endsAt', v) : null,
              ),
            ],
          ),
          ToggleField(
            label: l.admShown,
            value: d['active'] == true,
            onChanged: canEdit ? (v) => set('active', v) : null,
          ),
        ],
      ),
    );
  }
}
