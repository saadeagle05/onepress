import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/product.dart';
import '../../../data/models/store.dart';
import '../../../l10n/l10n.dart';
import '../../core/admin_session.dart';
import '../../core/format.dart';
import '../../core/labels.dart';
import '../../core/roles.dart';
import '../../ui/crud.dart';
import '../../ui/product_picker.dart';
import '../../ui/table.dart';
import '../../ui/widgets.dart';

/// Sets of products for the home page ("Winter looks", "Under ₺500"):
/// picked by hand, or filled by rules (category, store, price, on sale,
/// tag), recomputed every time the collection is saved.
class CollectionsPage extends ConsumerWidget {
  const CollectionsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final fmt = AdminFormat.of(context);
    return CrudPage(
      title: l.admNavCollections,
      subtitle: l.admCollectionsSubtitle,
      collection: 'collections',
      area: AdminArea.catalog,
      orderBy: 'order',
      itemName: (l) => l.admCollection,
      defaults: const {
        'mode': 'manual',
        'order': 0,
        'active': true,
        'productIds': <String>[],
      },
      searchText: (d) => '${d.str('title')} ${d.str('subtitle')}',
      validate: (l, d) =>
          '${d['title'] ?? ''}'.trim().isEmpty ? l.admNeedTitle : null,
      beforeSave: (ref, d) async {
        final titles = i18nOf(d['titles']);
        final subtitles = i18nOf(d['subtitles']);
        d['title'] = titles['en'] ?? d['title'] ?? '';
        d['subtitle'] = subtitles['en'] ?? d['subtitle'] ?? '';
        if (d['mode'] == 'rules') {
          d['productIds'] = await _matching(
            ref,
            Map<String, dynamic>.from(d['rules'] as Map? ?? {}),
          );
        }
        return d;
      },
      columns: [
        AdminColumn(
          id: 'title',
          label: l.admTitle,
          flex: 3,
          sort: (d) => d.str('title'),
          cell: (d) => Text(d.str('title')),
        ),
        AdminColumn(
          id: 'mode',
          label: l.admMode,
          sort: (d) => d.str('mode'),
          cell: (d) => StatusPill(
            d.str('mode') == 'rules' ? l.admByRules : l.admManual,
            tone: Tone.info,
          ),
        ),
        AdminColumn(
          id: 'count',
          label: l.admNavProducts,
          numeric: true,
          sort: (d) => (d['productIds'] as List?)?.length ?? 0,
          cell: (d) =>
              Text(fmt.number((d['productIds'] as List?)?.length ?? 0)),
        ),
        AdminColumn(
          id: 'order',
          label: l.admOrder,
          numeric: true,
          flex: 1,
          sort: (d) => d.numOr('order'),
          cell: (d) => Text('${d.numOr('order') ?? 0}'),
        ),
        AdminColumn(
          id: 'active',
          label: l.admStatus,
          sort: (d) => d['active'] == false ? 0 : 1,
          cell: (d) => StatusPill(
            d['active'] == false ? l.admHidden : l.admShown,
            tone: d['active'] == false ? Tone.neutral : Tone.good,
          ),
        ),
      ],
      fields: (context, d, set, canEdit) {
        final rules = Map<String, dynamic>.from((d['rules'] as Map?) ?? {});
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            I18nField(
              label: l.admTitle,
              enabled: canEdit,
              value: i18nOf(d['titles'])
                ..putIfAbsent('en', () => '${d['title'] ?? ''}'),
              onChanged: (v) {
                set('titles', v);
                set('title', v['en'] ?? '');
              },
            ),
            gapField,
            I18nField(
              label: l.admSubtitle,
              enabled: canEdit,
              value: i18nOf(d['subtitles'])
                ..putIfAbsent('en', () => '${d['subtitle'] ?? ''}'),
              onChanged: (v) => set('subtitles', v),
            ),
            gapField,
            FormColumns(
              children: [
                PlainField(
                  label: l.admOrder,
                  number: true,
                  value: '${d['order'] ?? 0}',
                  enabled: canEdit,
                  onChanged: (v) => set('order', int.tryParse(v) ?? 0),
                ),
                SelectField<String>(
                  label: l.admMode,
                  value: '${d['mode'] ?? 'manual'}',
                  options: [('manual', l.admManual), ('rules', l.admByRules)],
                  onChanged: canEdit ? (v) => set('mode', v) : null,
                ),
              ],
            ),
            ToggleField(
              label: l.admShowOnHome,
              value: d['active'] != false,
              onChanged: canEdit ? (v) => set('active', v) : null,
            ),
            gapField,
            if (d['mode'] == 'rules') ...[
              Text(
                l.admRulesHelp,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              gapField,
              FormColumns(
                children: [
                  SelectField<String>(
                    label: l.admCategory,
                    value: rules['category'] as String?,
                    options: [
                      ('', l.admAny),
                      for (final c in ProductCategory.values)
                        (c.name, categoryLabel(l, c.name)),
                    ],
                    onChanged: canEdit
                        ? (v) => set('rules.category', v == '' ? null : v)
                        : null,
                  ),
                  SelectField<String>(
                    label: l.admStore,
                    value: rules['store'] as String?,
                    options: [
                      ('', l.admAny),
                      for (final s in Store.values) (s.key, s.label),
                    ],
                    onChanged: canEdit
                        ? (v) => set('rules.store', v == '' ? null : v)
                        : null,
                  ),
                  PlainField(
                    label: l.admMaxPrice,
                    number: true,
                    value: '${rules['maxPrice'] ?? ''}',
                    enabled: canEdit,
                    onChanged: (v) => set('rules.maxPrice', num.tryParse(v)),
                  ),
                  PlainField(
                    label: l.admTag,
                    value: '${rules['tag'] ?? ''}',
                    enabled: canEdit,
                    onChanged: (v) =>
                        set('rules.tag', v.trim().isEmpty ? null : v.trim()),
                  ),
                ],
              ),
              ToggleField(
                label: l.admOnSaleOnly,
                value: rules['onSale'] == true,
                onChanged: canEdit ? (v) => set('rules.onSale', v) : null,
              ),
              ToggleField(
                label: l.admFeaturedOnly,
                value: rules['featured'] == true,
                onChanged: canEdit ? (v) => set('rules.featured', v) : null,
              ),
              PlainField(
                label: l.admMaxProducts,
                number: true,
                value: '${rules['limit'] ?? 24}',
                enabled: canEdit,
                onChanged: (v) => set('rules.limit', int.tryParse(v)),
              ),
            ] else
              ProductPickerField(
                label: l.admNavProducts,
                ids: ((d['productIds'] as List?) ?? const []).cast<String>(),
                enabled: canEdit,
                onChanged: (v) => set('productIds', v),
              ),
          ],
        );
      },
    );
  }

  /// Published products that match [rules], cheapest first.
  static Future<List<String>> _matching(
    WidgetRef ref,
    Map<String, dynamic> rules,
  ) async {
    final snap = await ref.read(firestoreProvider).collection('products').get();
    final list =
        [
          for (final d in snap.docs)
            if ((rules['category'] == null ||
                    d.data()['category'] == rules['category']) &&
                (rules['store'] == null ||
                    ((d.data()['stores'] as List?) ?? const []).contains(
                      rules['store'],
                    )) &&
                (rules['maxPrice'] == null ||
                    ((d.data()['lowestPrice'] as num?) ?? 1e12) <=
                        (rules['maxPrice'] as num)) &&
                (rules['onSale'] != true || d.data()['onSale'] == true) &&
                (rules['featured'] != true || d.data()['featured'] == true) &&
                (rules['tag'] == null ||
                    ((d.data()['tags'] as List?) ?? const []).contains(
                      rules['tag'],
                    )))
              d,
        ]..sort(
          (a, b) => ((a.data()['lowestPrice'] as num?) ?? 0).compareTo(
            (b.data()['lowestPrice'] as num?) ?? 0,
          ),
        );
    return [for (final d in list.take((rules['limit'] as int?) ?? 24)) d.id];
  }
}
