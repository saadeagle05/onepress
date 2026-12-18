import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../app/tokens.dart';
import '../../../data/models/garment.dart';
import '../../../data/models/product.dart';
import '../../../data/models/store.dart';
import '../../../l10n/l10n.dart';
import '../../../services/product_document.dart';
import '../../../ui/components/components.dart';
import '../../core/admin_session.dart';
import '../../core/csv.dart';
import '../../core/files.dart';
import '../../core/format.dart';
import '../../ui/widgets.dart';
import 'product_model.dart';

/// The fields a CSV column can fill, with the column names that match
/// them automatically (the shop's own template, tool/seed/products-template.csv,
/// matches all of them).
final importFields = <String, List<String>>{
  'id': ['id', 'product_id', 'sku'],
  'name': ['name', 'title', 'name_en'],
  for (final lang in ['tr', 'ar', 'fr', 'so'])
    'name_$lang': ['name_$lang', 'title_$lang'],
  'brand': ['brand', 'marka'],
  'subcategory': ['subcategory', 'category', 'kategori'],
  'gender': ['gender', 'for'],
  'images': ['image_url', 'image_urls', 'images', 'image', 'picture'],
  'description': ['description', 'description_en'],
  for (final lang in ['tr', 'ar', 'fr', 'so'])
    'description_$lang': ['description_$lang'],
  'tags': ['tags'],
  'featured': ['featured'],
  'trending': ['trending'],
  'demo': ['demo'],
  for (final s in Store.values) ...{
    '${s.key}_price': ['${s.key}_price'],
    '${s.key}_was_price': ['${s.key}_was_price', '${s.key}_old_price'],
    '${s.key}_url': ['${s.key}_url', '${s.key}_link'],
    '${s.key}_in_stock': ['${s.key}_in_stock'],
  },
  'garmentType': ['garment_type', 'outfit_style', 'garmenttype'],
  'colorHex': ['color_hex', 'outfit_color', 'colorhex'],
  'pattern': ['pattern'],
  'layer': ['layer'],
  'slug': ['slug', 'seo_slug'],
};

String _norm(String s) =>
    s.trim().toLowerCase().replaceAll(RegExp(r'[\s\-]+'), '_');

class ProductImportPage extends ConsumerStatefulWidget {
  const ProductImportPage({super.key});

  @override
  ConsumerState<ProductImportPage> createState() => _ProductImportPageState();
}

class _ImportRow {
  _ImportRow(this.line, this.id, this.data, this.errors);
  final int line;
  final String id;
  final Map<String, dynamic> data;
  final List<String> errors;
}

class _ProductImportPageState extends ConsumerState<ProductImportPage> {
  String? _fileName;
  List<String> _headers = const [];
  List<Map<String, String>> _records = const [];
  final Map<String, String?> _mapping = {};
  bool _publish = false;
  bool _overwrite = true;
  bool _busy = false;
  String? _result;
  List<_ImportRow>? _report;

  Future<void> _pick() async {
    final files = await pickFiles(accept: '.csv,text/csv');
    if (files.isEmpty) return;
    final rows = Csv.decodeBytes(files.first.bytes);
    setState(() {
      _fileName = files.first.name;
      _headers = rows.isEmpty
          ? const []
          : rows.first.map((h) => h.trim()).toList();
      _records = Csv.records(rows);
      _mapping.clear();
      for (final e in importFields.entries) {
        _mapping[e.key] = _headers
            .where((h) => e.value.contains(_norm(h)))
            .firstOrNull;
      }
      _result = null;
      _report = null;
    });
  }

  bool _yes(String v) => const {
    '1',
    'true',
    'yes',
    'y',
    'evet',
    'x',
  }.contains(v.trim().toLowerCase());

  num? _num(String v) {
    final t = v.trim().replaceAll('₺', '').replaceAll(' ', '');
    if (t.isEmpty) return null;
    // "1.234,50" (Turkish) and "1,234.50" both work.
    final normal =
        t.contains(',') &&
            (!t.contains('.') || t.lastIndexOf(',') > t.lastIndexOf('.'))
        ? t.replaceAll('.', '').replaceAll(',', '.')
        : t.replaceAll(',', '');
    return num.tryParse(normal);
  }

  Subcategory? _subcategory(String v) {
    final t = _norm(v);
    return Subcategory.values
        .where(
          (s) =>
              _norm(s.name) == t ||
              '${s.section.name}_${s.slug}'.replaceAll('-', '_') == t ||
              '${s.section.name}/${s.slug}' == v.trim().toLowerCase() ||
              _norm('${s.section.label} ${s.label}') == t,
        )
        .firstOrNull;
  }

  List<_ImportRow> _build(AppLocalizations l) {
    final db = ref.read(firestoreProvider);
    final out = <_ImportRow>[];
    for (var i = 0; i < _records.length; i++) {
      final r = _records[i];
      String get(String field) => r[_mapping[field] ?? ''] ?? '';
      final errors = <String>[];
      final data = <String, dynamic>{};
      final name = get('name').trim();
      if (name.isEmpty) errors.add(l.admImportNoName);
      data['name'] = name;
      data['brand'] = get('brand').trim();
      data['description'] = get('description').trim();
      final i18n = <String, dynamic>{};
      for (final lang in const ['tr', 'ar', 'fr', 'so']) {
        final n = get('name_$lang').trim(), d = get('description_$lang').trim();
        if (n.isNotEmpty || d.isNotEmpty) {
          i18n[lang] = {'name': n, 'description': d};
        }
      }
      if (i18n.isNotEmpty) data['i18n'] = i18n;
      final sub = _subcategory(get('subcategory'));
      if (sub == null) {
        errors.add(l.admImportBadCategory(get('subcategory')));
      } else {
        data['subcategory'] = sub.name;
        data['category'] = sub.section.name;
      }
      final g = Gender.values
          .where((x) => x.name == get('gender').trim().toLowerCase())
          .firstOrNull;
      if (g != null) data['gender'] = g.name;
      final images = get('images')
          .split(RegExp(r'[|\s]+'))
          .where((u) => u.startsWith('http'))
          .toList();
      if (images.isNotEmpty) data['images'] = images;
      final tags = get('tags')
          .split(RegExp(r'[,|]'))
          .map((t) => t.trim())
          .where((t) => t.isNotEmpty)
          .toList();
      if (tags.isNotEmpty) data['tags'] = tags;
      for (final f in const ['featured', 'trending', 'demo']) {
        if (get(f).trim().isNotEmpty) data[f] = _yes(get(f));
      }
      final prices = <String, dynamic>{};
      for (final s in Store.values) {
        final raw = get('${s.key}_price');
        if (raw.trim().isEmpty) continue;
        final price = _num(raw);
        final url = get('${s.key}_url').trim();
        if (price == null) {
          errors.add(l.admImportBadPrice(s.label, raw));
          continue;
        }
        if (!url.startsWith('http')) errors.add(l.admImportNoLink(s.label));
        prices[s.key] = {
          'price': price,
          'currency': 'TRY',
          'url': url,
          'inStock':
              get('${s.key}_in_stock').trim().isEmpty ||
              _yes(get('${s.key}_in_stock')),
          'updatedAt': DateTime.now(),
          'originalPrice': ?_num(get('${s.key}_was_price')),
        };
      }
      if (prices.isEmpty) errors.add(l.admImportNoPrice);
      data['prices'] = prices;
      final type = GarmentType.parse(get('garmentType').trim());
      if (type != null) data['garmentType'] = type.name;
      final hex = get('colorHex').trim();
      if (hex.isNotEmpty) {
        if (ProductDocument.parseHex(hex) == null) {
          errors.add(l.admImportBadColour(hex));
        } else {
          data['colorHex'] = hex.startsWith('#')
              ? hex.toUpperCase()
              : '#${hex.toUpperCase()}';
        }
      }
      if (get('pattern').trim().isNotEmpty) {
        data['pattern'] = get('pattern').trim().toLowerCase();
      }
      if (GarmentSlot.parse(get('layer').trim()) case final slot?) {
        data['layer'] = slot.name;
      }
      if (get('slug').trim().isNotEmpty) {
        data['seo'] = {'slug': get('slug').trim()};
      }
      final id = get('id').trim().replaceAll('/', '-');
      out.add(
        _ImportRow(
          i + 2,
          id.isEmpty ? db.collection('products').doc().id : id,
          data,
          errors,
        ),
      );
    }
    return out;
  }

  Future<void> _import() async {
    final l = context.l10n;
    final rows = _build(l);
    final good = rows.where((r) => r.errors.isEmpty).toList();
    setState(() {
      _busy = true;
      _report = rows;
    });
    final db = ref.read(firestoreProvider);
    final uid = ref.read(adminSessionProvider).value!.uid;
    final target = _publish ? 'products' : 'productDrafts';
    var written = 0, skipped = 0;
    try {
      for (var i = 0; i < good.length; i += 200) {
        final chunk = good.skip(i).take(200).toList();
        final existing = _overwrite
            ? const <String>{}
            : {
                for (final d in await Future.wait(
                  chunk.map((r) => db.collection(target).doc(r.id).get()),
                ))
                  if (d.exists) d.id,
              };
        final batch = db.batch();
        for (final r in chunk) {
          if (existing.contains(r.id)) {
            skipped++;
            continue;
          }
          batch.set(
            db.collection(target).doc(r.id),
            withDerivedFields({
              ...r.data,
              'updatedBy': uid,
              'updatedAt': FieldValue.serverTimestamp(),
              'createdAt': FieldValue.serverTimestamp(),
              'importedFrom': _fileName,
            }),
            SetOptions(merge: true),
          );
          written++;
        }
        await batch.commit();
      }
      _result = l.admImportDone(written, skipped, rows.length - good.length);
    } catch (e) {
      _result = l.admErrorWithDetail('$e');
    }
    if (mounted) setState(() => _busy = false);
  }

  void _downloadReport() {
    final l = context.l10n;
    downloadBytes(
      'import-errors-${dayKey(DateTime.now())}.csv',
      Csv.encodeBytes([
        [l.admRow, 'id', l.admName, l.admProblems],
        for (final r in _report ?? const <_ImportRow>[])
          if (r.errors.isNotEmpty)
            [r.line, r.id, r.data['name'], r.errors.join('; ')],
      ]),
      'text/csv',
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final op = context.op;
    final preview = _records.isEmpty ? const <_ImportRow>[] : _build(l);
    final bad = preview.where((r) => r.errors.isNotEmpty).toList();

    return AdminPage(
      title: l.admImportTitle,
      subtitle: l.admImportSubtitle,
      actions: [
        OPButton(
          label: l.admBack,
          icon: OPIcons.back,
          variant: OPButtonVariant.ghost,
          compact: true,
          onPressed: () => context.go('/admin/products'),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AdminCard(
            title: l.admImportStep1,
            child: Wrap(
              spacing: OPSpace.md,
              runSpacing: OPSpace.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                OPButton(
                  label: l.admChooseCsv,
                  icon: Icons.upload_file_rounded,
                  compact: true,
                  onPressed: _pick,
                ),
                if (_fileName != null)
                  Text(l.admImportFileRows(_fileName!, _records.length)),
                Text(
                  l.admImportTemplateHint,
                  style: context.text.bodySmall!.copyWith(color: op.muted),
                ),
              ],
            ),
          ),
          if (_headers.isNotEmpty) ...[
            gapSection,
            AdminCard(
              title: l.admImportStep2,
              child: Wrap(
                spacing: OPSpace.lg,
                runSpacing: OPSpace.md,
                children: [
                  for (final f in importFields.keys)
                    SizedBox(
                      width: 240,
                      child: SelectField<String>(
                        label: f,
                        value: _mapping[f],
                        options: [
                          ('', '— ${l.admNotInFile} —'),
                          for (final h in _headers) (h, h),
                        ],
                        onChanged: (v) => setState(
                          () =>
                              _mapping[f] = (v == null || v.isEmpty) ? null : v,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            gapSection,
            AdminCard(
              title: l.admImportStep3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ToggleField(
                    label: l.admImportPublish,
                    help: l.admImportPublishHelp,
                    value: _publish,
                    onChanged: (v) => setState(() => _publish = v),
                  ),
                  ToggleField(
                    label: l.admImportOverwrite,
                    help: l.admImportOverwriteHelp,
                    value: _overwrite,
                    onChanged: (v) => setState(() => _overwrite = v),
                  ),
                  gapField,
                  Row(
                    children: [
                      StatusPill(
                        l.admReadyRows(preview.length - bad.length),
                        tone: Tone.good,
                      ),
                      const SizedBox(width: OPSpace.sm),
                      if (bad.isNotEmpty)
                        StatusPill(
                          l.admProblemRows(bad.length),
                          tone: Tone.bad,
                        ),
                    ],
                  ),
                  if (bad.isNotEmpty) ...[
                    gapField,
                    for (final r in bad.take(8))
                      Text(
                        '${l.admRow} ${r.line}: ${r.errors.join('; ')}',
                        style: context.text.bodySmall,
                      ),
                    if (bad.length > 8)
                      Text('…', style: context.text.bodySmall),
                  ],
                  gapSection,
                  Wrap(
                    spacing: OPSpace.sm,
                    children: [
                      OPButton(
                        label: l.admImportRows(preview.length - bad.length),
                        compact: true,
                        state: _busy
                            ? OPButtonState.loading
                            : OPButtonState.idle,
                        onPressed: _busy || preview.length == bad.length
                            ? null
                            : _import,
                      ),
                      if (_report != null &&
                          _report!.any((r) => r.errors.isNotEmpty))
                        OPButton(
                          label: l.admDownloadErrorReport,
                          variant: OPButtonVariant.secondary,
                          compact: true,
                          onPressed: _downloadReport,
                        ),
                    ],
                  ),
                  if (_result != null) ...[
                    gapField,
                    Text(_result!, style: context.text.bodyLarge),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
