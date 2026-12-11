import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../data/models/product.dart';
import '../../../data/models/store.dart';
import '../../../l10n/l10n.dart';
import '../../../ui/components/components.dart';
import '../../core/admin_session.dart';
import '../../core/format.dart';
import '../../core/labels.dart';
import '../../core/roles.dart';
import '../../ui/table.dart';
import '../../ui/widgets.dart';
import '../dashboard_page.dart' show missingImage, missingTranslation;
import 'product_model.dart';

class ProductsPage extends ConsumerStatefulWidget {
  const ProductsPage({super.key, required this.query});

  /// Filters from the address: ?q=, ?stock=out, ?missing=image, ?featured=1
  final Map<String, String> query;

  @override
  ConsumerState<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends ConsumerState<ProductsPage> {
  String? _store;
  String? _category;
  String? _gender;
  late String? _stock = widget.query['stock'];
  late bool? _featured = widget.query['featured'] == '1' ? true : null;
  bool? _demo;
  String? _status;
  late String? _missing = widget.query['missing'];

  List<AdminProduct> _filter(List<AdminProduct> all) {
    final q = (widget.query['q'] ?? '').toLowerCase();
    return all.where((p) {
      if (q.isNotEmpty &&
          !'${p.doc.str('name')} ${p.doc.str('brand')} ${p.id}'
              .toLowerCase()
              .contains(q)) {
        return false;
      }
      if (_store != null && !p.offers.containsKey(_store)) return false;
      if (_category != null && p.doc.str('category') != _category) return false;
      if (_gender != null && p.doc.str('gender') != _gender) return false;
      if (_stock == 'in' && !p.inStock) return false;
      if (_stock == 'out' && (p.inStock || p.offers.isEmpty)) return false;
      if (_featured != null && p.featured != _featured) return false;
      if (_demo != null && p.demo != _demo) return false;
      if (_status == 'published' && !p.published) return false;
      if (_status == 'draft' && p.published) return false;
      if (_missing == 'image' && !missingImage(p.doc)) return false;
      if (_missing == 'translation' && !missingTranslation(p.doc)) return false;
      if (_missing == 'price' && p.offers.isNotEmpty) return false;
      return true;
    }).toList();
  }

  Future<void> _bulk(
    List<AdminProduct> rows,
    Map<String, dynamic> change,
  ) async {
    final db = ref.read(firestoreProvider);
    final uid = ref.read(adminSessionProvider).value!.uid;
    await runWithToast(context, () async {
      for (var i = 0; i < rows.length; i += 400) {
        final batch = db.batch();
        for (final p in rows.skip(i).take(400)) {
          batch.set(
            db.collection(p.collection).doc(p.id),
            withDerivedFields({
              ...p.data,
              ...change,
              'updatedBy': uid,
              'updatedAt': FieldValue.serverTimestamp(),
            }),
          );
        }
        await batch.commit();
      }
    });
  }

  /// Moves products between `products` (live) and `productDrafts`.
  Future<void> _publish(List<AdminProduct> rows, bool publish) async {
    final db = ref.read(firestoreProvider);
    final uid = ref.read(adminSessionProvider).value!.uid;
    await runWithToast(context, () async {
      final batch = db.batch();
      for (final p in rows.where((r) => r.published != publish).take(240)) {
        final to = publish ? 'products' : 'productDrafts';
        batch.set(
          db.collection(to).doc(p.id),
          withDerivedFields({
            ...p.data,
            'updatedBy': uid,
            'updatedAt': FieldValue.serverTimestamp(),
          }),
        );
        batch.delete(db.collection(p.collection).doc(p.id));
      }
      await batch.commit();
    });
  }

  Future<void> _delete(List<AdminProduct> rows) async {
    final l = context.l10n;
    if (!await confirmAction(
      context,
      title: l.admDeleteProductsTitle(rows.length),
      message: l.admDeleteProductsMessage,
    )) {
      return;
    }
    final db = ref.read(firestoreProvider);
    if (!mounted) return;
    await runWithToast(context, () async {
      for (var i = 0; i < rows.length; i += 400) {
        final batch = db.batch();
        for (final p in rows.skip(i).take(400)) {
          batch.delete(db.collection(p.collection).doc(p.id));
        }
        await batch.commit();
      }
    }, success: l.admDeleted);
  }

  Future<void> _setCategory(List<AdminProduct> rows) async {
    final l = context.l10n;
    Subcategory? pick;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setLocal) => AlertDialog(
          title: Text(l.admSetCategory),
          content: SizedBox(
            width: 360,
            child: SelectField<Subcategory>(
              label: l.admSubcategory,
              value: pick,
              options: subcategoryOptions(l),
              onChanged: (v) => setLocal(() => pick = v),
            ),
          ),
          actions: [
            OPButton(
              label: l.admCancel,
              variant: OPButtonVariant.ghost,
              compact: true,
              onPressed: () => Navigator.pop(context, false),
            ),
            OPButton(
              label: l.admApply,
              compact: true,
              onPressed: () => Navigator.pop(context, true),
            ),
          ],
        ),
      ),
    );
    if (ok == true && pick != null) {
      await _bulk(rows, {
        'subcategory': pick!.name,
        'category': pick!.section.name,
        'gender': Gender.forSection(pick!.section).name,
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = AdminFormat.of(context);
    final session = ref.watch(adminSessionProvider).value!;
    final canEdit = session.canWrite(AdminArea.products);
    final products = ref.watch(adminProductsProvider);
    final op = context.op;

    return AdminPage(
      title: l.admNavProducts,
      subtitle: widget.query['q'] == null
          ? l.admProductsSubtitle
          : l.admResultsFor(widget.query['q']!),
      actions: [
        if (canEdit) ...[
          OPButton(
            label: l.admAddProduct,
            icon: OPIcons.add,
            compact: true,
            onPressed: () => context.go('/admin/products/new'),
          ),
          OPButton(
            label: l.admImportCsv,
            icon: Icons.upload_file_rounded,
            variant: OPButtonVariant.secondary,
            compact: true,
            onPressed: () => context.go('/admin/products/import'),
          ),
        ],
        PopupMenuButton<String>(
          tooltip: l.admMoreTools,
          icon: const Icon(Icons.more_horiz_rounded),
          onSelected: (v) async {
            switch (v) {
              case 'dupes':
                context.go('/admin/products/duplicates');
              case 'links':
                context.go('/admin/products/links');
              case 'demo':
                final demo = (products.value ?? const <AdminProduct>[])
                    .where((p) => p.demo)
                    .toList();
                if (demo.isEmpty) {
                  showOPToast(context, l.admNoDemoProducts);
                } else {
                  await _delete(demo);
                }
            }
          },
          itemBuilder: (_) => [
            PopupMenuItem(value: 'dupes', child: Text(l.admDuplicateFinder)),
            PopupMenuItem(value: 'links', child: Text(l.admLinkChecker)),
            if (canEdit)
              PopupMenuItem(value: 'demo', child: Text(l.admDeleteDemo)),
          ],
        ),
      ],
      child: AsyncBody(
        value: products,
        onRetry: () => ref.invalidate(adminProductsProvider),
        builder: (all) {
          final rows = _filter(all);
          return AdminTable<AdminProduct>(
            rows: rows,
            rowKey: (p) => '${p.collection}/${p.id}',
            exportName: 'onepress-products',
            searchText: (p) =>
                '${p.doc.str('name')} ${p.doc.str('brand')} ${p.id} ${(p.doc['tags'] as List?)?.join(' ') ?? ''}',
            onTap: (p) =>
                context.go('/admin/products/${Uri.encodeComponent(p.id)}'),
            emptyTitle: all.isEmpty ? l.admNoProductsTitle : null,
            emptyMessage: all.isEmpty ? l.admNoProductsMessage : null,
            filters: [
              FilterDropdown<String>(
                label: l.admStore,
                value: _store,
                options: [for (final s in Store.values) (s.key, s.label)],
                onChanged: (v) => setState(() => _store = v),
              ),
              FilterDropdown<String>(
                label: l.admCategory,
                value: _category,
                options: [
                  for (final c in ProductCategory.values)
                    (c.name, categoryLabel(l, c.name)),
                ],
                onChanged: (v) => setState(() => _category = v),
              ),
              FilterDropdown<String>(
                label: l.admGender,
                value: _gender,
                options: [
                  for (final g in Gender.values)
                    (g.name, genderLabel(l, g.name)),
                ],
                onChanged: (v) => setState(() => _gender = v),
              ),
              FilterDropdown<String>(
                label: l.admStock,
                value: _stock,
                options: [('in', l.admInStock), ('out', l.admOutOfStock)],
                onChanged: (v) => setState(() => _stock = v),
              ),
              FilterDropdown<bool>(
                label: l.admFeatured,
                value: _featured,
                options: [(true, l.admYes), (false, l.admNo)],
                onChanged: (v) => setState(() => _featured = v),
              ),
              FilterDropdown<bool>(
                label: l.admDemo,
                value: _demo,
                options: [(true, l.admYes), (false, l.admNo)],
                onChanged: (v) => setState(() => _demo = v),
              ),
              FilterDropdown<String>(
                label: l.admStatus,
                value: _status,
                options: [('published', l.admPublished), ('draft', l.admDraft)],
                onChanged: (v) => setState(() => _status = v),
              ),
              FilterDropdown<String>(
                label: l.admMissingData,
                value: _missing,
                options: [
                  ('image', l.admMissingImage),
                  ('translation', l.admMissingTranslation),
                  ('price', l.admMissingPrice),
                ],
                onChanged: (v) => setState(() => _missing = v),
              ),
            ],
            bulkActions: !canEdit
                ? null
                : (sel, clear) => [
                    OPButton(
                      label: l.admSetCategory,
                      compact: true,
                      variant: OPButtonVariant.secondary,
                      onPressed: () => _setCategory(sel).then((_) => clear()),
                    ),
                    OPButton(
                      label: l.admMakeFeatured,
                      compact: true,
                      variant: OPButtonVariant.secondary,
                      onPressed: () =>
                          _bulk(sel, {'featured': true}).then((_) => clear()),
                    ),
                    OPButton(
                      label: l.admUnfeature,
                      compact: true,
                      variant: OPButtonVariant.secondary,
                      onPressed: () =>
                          _bulk(sel, {'featured': false}).then((_) => clear()),
                    ),
                    OPButton(
                      label: l.admPublish,
                      compact: true,
                      variant: OPButtonVariant.secondary,
                      onPressed: () => _publish(sel, true).then((_) => clear()),
                    ),
                    OPButton(
                      label: l.admUnpublish,
                      compact: true,
                      variant: OPButtonVariant.secondary,
                      onPressed: () =>
                          _publish(sel, false).then((_) => clear()),
                    ),
                    OPButton(
                      label: l.admDelete,
                      compact: true,
                      onPressed: () => _delete(sel).then((_) => clear()),
                    ),
                  ],
            columns: [
              AdminColumn(
                id: 'image',
                label: l.admImage,
                flex: 1,
                cell: (p) {
                  final url = p.doc.str('imageUrl');
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: url.startsWith('http')
                        ? Image.network(
                            url,
                            width: 40,
                            height: 40,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => _noImage(op),
                          )
                        : _noImage(op),
                  );
                },
              ),
              AdminColumn(
                id: 'name',
                label: l.admName,
                flex: 4,
                sort: (p) => p.doc.str('name').toLowerCase(),
                csv: (p) => p.doc.str('name'),
                cell: (p) => Text(
                  p.doc.str('name').isEmpty ? p.id : p.doc.str('name'),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              AdminColumn(
                id: 'brand',
                label: l.admBrand,
                sort: (p) => p.doc.str('brand').toLowerCase(),
                csv: (p) => p.doc.str('brand'),
                cell: (p) => Text(p.doc.str('brand')),
              ),
              AdminColumn(
                id: 'category',
                label: l.admCategory,
                sort: (p) => p.doc.str('subcategory'),
                csv: (p) => p.doc.str('subcategory'),
                cell: (p) => Text(categoryLabel(l, p.doc.str('category'))),
              ),
              AdminColumn(
                id: 'stores',
                label: l.admStores,
                csv: (p) => p.offers.keys.join('|'),
                cell: (p) => Text(p.offers.keys.map(storeLabel).join(', ')),
              ),
              AdminColumn(
                id: 'price',
                label: l.admLowestPrice,
                numeric: true,
                sort: (p) => p.doc.numOr('lowestPrice'),
                cell: (p) => Text(fmt.price(p.doc.numOr('lowestPrice'))),
              ),
              AdminColumn(
                id: 'stock',
                label: l.admStock,
                sort: (p) => p.inStock ? 1 : 0,
                csv: (p) => p.inStock,
                cell: (p) => StatusPill(
                  p.inStock ? l.admInStock : l.admOutOfStock,
                  tone: p.inStock ? Tone.good : Tone.bad,
                ),
              ),
              AdminColumn(
                id: 'featured',
                label: l.admFeatured,
                flex: 1,
                sort: (p) => p.featured ? 1 : 0,
                csv: (p) => p.featured,
                cell: (p) => p.featured
                    ? Icon(
                        Icons.star_rounded,
                        color: op.star,
                        size: 18,
                        semanticLabel: l.admFeatured,
                      )
                    : const SizedBox.shrink(),
              ),
              AdminColumn(
                id: 'status',
                label: l.admStatus,
                sort: (p) => p.published ? 1 : 0,
                csv: (p) => p.published ? 'published' : 'draft',
                cell: (p) => StatusPill(
                  p.published ? l.admPublished : l.admDraft,
                  tone: p.published ? Tone.good : Tone.neutral,
                ),
              ),
              AdminColumn(
                id: 'demo',
                label: l.admDemo,
                flex: 1,
                visible: false,
                sort: (p) => p.demo ? 1 : 0,
                csv: (p) => p.demo,
                cell: (p) => Text(p.demo ? l.admYes : ''),
              ),
              AdminColumn(
                id: 'gender',
                label: l.admGender,
                visible: false,
                sort: (p) => p.doc.str('gender'),
                cell: (p) => Text(genderLabel(l, p.doc.str('gender'))),
              ),
              AdminColumn(
                id: 'updated',
                label: l.admUpdated,
                sort: (p) => p.doc.date('updatedAt'),
                cell: (p) => Text(fmt.date(p.doc.date('updatedAt'))),
              ),
              AdminColumn(
                id: 'id',
                label: 'ID',
                visible: false,
                sort: (p) => p.id,
                cell: (p) => Text(p.id),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _noImage(OPPalette op) => Container(
    width: 40,
    height: 40,
    color: op.tint,
    child: Icon(Icons.image_not_supported_outlined, size: 18, color: op.muted),
  );
}

/// Every subcategory, labelled "Section › Subcategory".
List<(Subcategory, String)> subcategoryOptions(AppLocalizations l) => [
  for (final s in Subcategory.values)
    (s, '${categoryLabel(l, s.section.name)} › ${s.label}'),
];
