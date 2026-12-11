import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/l10n.dart';
import '../../core/roles.dart';
import '../../ui/crud.dart';
import '../../ui/table.dart';
import '../../ui/widgets.dart';

/// Brands with their logos (`brands`, id = the brand's name in lower case).
class BrandsPage extends ConsumerWidget {
  const BrandsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return CrudPage(
      title: l.admNavBrands,
      subtitle: l.admBrandsSubtitle,
      collection: 'brands',
      area: AdminArea.catalog,
      orderBy: 'name',
      itemName: (l) => l.admBrand,
      searchText: (d) => d.str('name'),
      idFor: (d) => '${d['name'] ?? ''}'.trim().toLowerCase().replaceAll(
        RegExp(r'[^a-z0-9çğıöşü]+'),
        '-',
      ),
      validate: (l, d) =>
          '${d['name'] ?? ''}'.trim().isEmpty ? l.admNeedName : null,
      columns: [
        AdminColumn(
          id: 'logo',
          label: l.admLogo,
          flex: 1,
          cell: (d) => d.str('logoUrl').startsWith('http')
              ? Image.network(
                  d.str('logoUrl'),
                  width: 40,
                  height: 40,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => const SizedBox(),
                )
              : const SizedBox(width: 40),
        ),
        AdminColumn(
          id: 'name',
          label: l.admName,
          flex: 3,
          sort: (d) => d.str('name').toLowerCase(),
          cell: (d) => Text(d.str('name')),
        ),
        AdminColumn(
          id: 'website',
          label: l.admWebsite,
          flex: 3,
          sort: (d) => d.str('website'),
          cell: (d) => Text(d.str('website'), textDirection: TextDirection.ltr),
        ),
        AdminColumn(
          id: 'featured',
          label: l.admFeatured,
          sort: (d) => d.flag('featured') ? 1 : 0,
          cell: (d) => Text(d.flag('featured') ? l.admYes : ''),
        ),
      ],
      fields: (context, d, set, canEdit) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PlainField(
            label: l.admName,
            value: '${d['name'] ?? ''}',
            enabled: canEdit,
            onChanged: (v) => set('name', v),
          ),
          gapField,
          ImageField(
            label: l.admLogo,
            value: '${d['logoUrl'] ?? ''}',
            folder: 'brands',
            enabled: canEdit,
            onChanged: (v) => set('logoUrl', v),
          ),
          gapField,
          PlainField(
            label: l.admWebsite,
            ltr: true,
            hint: 'https://',
            value: '${d['website'] ?? ''}',
            enabled: canEdit,
            onChanged: (v) => set('website', v.trim()),
          ),
          gapField,
          I18nField(
            label: l.admDescription,
            multiline: true,
            value: i18nOf(d['description']),
            enabled: canEdit,
            onChanged: (v) => set('description', v),
          ),
          ToggleField(
            label: l.admFeatured,
            value: d['featured'] == true,
            onChanged: canEdit ? (v) => set('featured', v) : null,
          ),
        ],
      ),
    );
  }
}
