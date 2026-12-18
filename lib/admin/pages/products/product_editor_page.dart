import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../app/tokens.dart';
import '../../../data/models/garment.dart';
import '../../../data/models/outfit.dart';
import '../../../data/models/product.dart';
import '../../../data/models/store.dart';
import '../../../features/product/product_sections.dart';
import '../../../l10n/l10n.dart';
import '../../../services/product_document.dart';
import '../../../ui/components/components.dart';
import '../../../ui/model/fashion_model.dart';
import '../../core/admin_data.dart';
import '../../core/admin_session.dart';
import '../../core/files.dart';
import '../../core/format.dart';
import '../../core/labels.dart';
import '../../core/roles.dart';
import '../../core/storage.dart';
import '../../ui/charts.dart';
import '../../ui/widgets.dart';
import 'product_model.dart';
import 'products_page.dart' show subcategoryOptions;

/// Add or edit one product: texts in five languages, pictures, store
/// offers, Outfit Builder fields, SEO, price history and a live preview.
/// "Save draft" keeps it in `productDrafts` (hidden from the shop);
/// "Publish" puts it in `products`.
class ProductEditorPage extends ConsumerStatefulWidget {
  const ProductEditorPage({super.key, this.productId});

  /// Null for a new product.
  final String? productId;

  @override
  ConsumerState<ProductEditorPage> createState() => _ProductEditorPageState();
}

class _ProductEditorPageState extends ConsumerState<ProductEditorPage> {
  Map<String, dynamic>? _data;
  late final String _id =
      widget.productId ??
      ref.read(firestoreProvider).collection('products').doc().id;
  bool _published = false;
  bool _dirty = false;
  bool _busy = false;
  bool _uploading = false;
  bool _preview3d = false;

  @override
  void initState() {
    super.initState();
    if (widget.productId == null) {
      _data = {
        'name': '',
        'brand': '',
        'prices': <String, dynamic>{},
        'images': <String>[],
        'showOnModel': true,
      };
    } else {
      _load();
    }
  }

  Future<void> _load() async {
    final db = ref.read(firestoreProvider);
    final live = await db.collection('products').doc(_id).get();
    final draft = await db.collection('productDrafts').doc(_id).get();
    final doc = draft.exists ? draft : live;
    if (!mounted) return;
    setState(() {
      _published = !draft.exists && live.exists;
      _data = doc.exists ? Map<String, dynamic>.from(doc.data()!) : null;
      final images = _data?['images'];
      if (_data != null &&
          (images is! List || images.isEmpty) &&
          '${_data!['imageUrl'] ?? ''}'.startsWith('http')) {
        _data!['images'] = [_data!['imageUrl']];
      }
    });
  }

  void _set(String path, Object? value) => setState(() {
    pathSet(_data!, path, value);
    _dirty = true;
  });

  Object? _get(String path) => pathGet(_data!, path);
  String _str(String path) => (_get(path) ?? '').toString();

  List<String> _problems(AppLocalizations l) {
    final d = _data!;
    final offers = offersOf(d);
    return [
      if (_str('name').trim().isEmpty) l.admNeedName,
      if (Subcategory.values.every((s) => s.name != d['subcategory']))
        l.admNeedCategory,
      if (offers.isEmpty || offers.values.every((o) => o['price'] is! num))
        l.admNeedPrice,
      if (offers.values.any(
        (o) => o['price'] is num && !'${o['url'] ?? ''}'.startsWith('http'),
      ))
        l.admNeedLink,
    ];
  }

  Future<void> _save({required bool publish}) async {
    final l = context.l10n;
    if (publish) {
      final problems = _problems(l);
      if (problems.isNotEmpty) {
        await showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(l.admCantPublishYet),
            content: Text(problems.map((p) => '• $p').join('\n')),
            actions: [
              OPButton(
                label: l.admOk,
                compact: true,
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        );
        return;
      }
    }
    setState(() => _busy = true);
    final db = ref.read(firestoreProvider);
    final uid = ref.read(adminSessionProvider).value!.uid;
    final data = withDerivedFields({
      ..._data!,
      'updatedBy': uid,
      'updatedAt': FieldValue.serverTimestamp(),
      'createdAt': _data!['createdAt'] ?? FieldValue.serverTimestamp(),
    });
    final ok = await runWithToast(context, () async {
      final batch = db.batch();
      final to = publish ? 'products' : 'productDrafts';
      final from = publish ? 'productDrafts' : 'products';
      batch.set(db.collection(to).doc(_id), data);
      batch.delete(db.collection(from).doc(_id));
      await batch.commit();
    }, success: publish ? l.admPublishedToast : l.admDraftSaved);
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (ok) {
        _published = publish;
        _dirty = false;
      }
    });
    if (ok && widget.productId == null) {
      context.go('/admin/products/${Uri.encodeComponent(_id)}');
    }
  }

  Future<void> _delete() async {
    final l = context.l10n;
    if (!await confirmAction(
      context,
      title: l.admDeleteProductTitle,
      message: l.admDeleteProductsMessage,
    )) {
      return;
    }
    final db = ref.read(firestoreProvider);
    if (!mounted) return;
    final ok = await runWithToast(context, () async {
      await db.collection('products').doc(_id).delete();
      await db.collection('productDrafts').doc(_id).delete();
    }, success: l.admDeleted);
    if (ok && mounted) context.go('/admin/products');
  }

  Future<void> _upload() async {
    final files = await pickFiles(accept: 'image/*', multiple: true);
    if (files.isEmpty || !mounted) return;
    setState(() => _uploading = true);
    await runWithToast(context, () async {
      final urls = <String>[];
      for (final f in files) {
        urls.add(await uploadPicture(f, 'products/$_id'));
      }
      _set('images', [
        ...(_get('images') as List? ?? const []).cast<String>(),
        ...urls,
      ]);
    }, success: context.l10n.admUploaded);
    if (mounted) setState(() => _uploading = false);
  }

  Map<String, String> _i18n(String field) => {
    'en': _str(field),
    for (final lang in const ['tr', 'ar', 'fr', 'so'])
      lang: _str('i18n.$lang.$field'),
  };

  void _setI18n(String field, Map<String, String> v) {
    _set(field, v['en'] ?? '');
    for (final lang in const ['tr', 'ar', 'fr', 'so']) {
      _set('i18n.$lang.$field', v[lang] ?? '');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final session = ref.watch(adminSessionProvider).value!;
    final canEdit = session.canWrite(AdminArea.products);
    if (_data == null) {
      return widget.productId == null
          ? const LoadingBox()
          : FutureBuilder(
              future: Future<void>.delayed(const Duration(seconds: 2)),
              builder: (context, snap) =>
                  snap.connectionState == ConnectionState.done
                  ? EmptyBox(
                      title: l.admNotFoundTitle,
                      message: l.admProductNotFound,
                    )
                  : const LoadingBox(),
            );
    }

    final form = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _section(l.admBasics, [
          I18nField(
            label: l.admName,
            value: _i18n('name'),
            enabled: canEdit,
            maxLength: 300,
            onChanged: (v) => _setI18n('name', v),
          ),
          gapField,
          FormColumns(
            children: [
              PlainField(
                label: l.admBrand,
                value: _str('brand'),
                enabled: canEdit,
                onChanged: (v) => _set('brand', v),
              ),
              SelectField<String>(
                label: l.admSubcategory,
                value: _data!['subcategory'] as String?,
                options: [
                  for (final (s, label) in subcategoryOptions(l))
                    (s.name, label),
                ],
                onChanged: canEdit
                    ? (v) {
                        final sub = Subcategory.values.firstWhere(
                          (s) => s.name == v,
                        );
                        _set('subcategory', v);
                        _set('category', sub.section.name);
                        _set('gender', Gender.forSection(sub.section).name);
                      }
                    : null,
              ),
              SelectField<String>(
                label: l.admGender,
                value: _data!['gender'] as String?,
                options: [
                  for (final g in Gender.values)
                    (g.name, genderLabel(l, g.name)),
                ],
                onChanged: canEdit ? (v) => _set('gender', v) : null,
              ),
              PlainField(
                label: l.admTags,
                help: l.admTagsHelp,
                value: ((_get('tags') as List?) ?? const []).join(', '),
                enabled: canEdit,
                onChanged: (v) => _set('tags', [
                  for (final t in v.split(','))
                    if (t.trim().isNotEmpty) t.trim(),
                ]),
              ),
            ],
          ),
          I18nField(
            label: l.admDescription,
            value: _i18n('description'),
            multiline: true,
            enabled: canEdit,
            onChanged: (v) => _setI18n('description', v),
          ),
        ]),
        _section(l.admPictures, [_pictures(canEdit)]),
        _section(l.admStoreOffers, [
          for (final s in Store.values) _offer(s, canEdit),
        ]),
        _section(l.admMerchandising, [
          ToggleField(
            label: l.admFeatured,
            help: l.admFeaturedHelp,
            value: _get('featured') == true,
            onChanged: canEdit ? (v) => _set('featured', v) : null,
          ),
          ToggleField(
            label: l.admTrending,
            value: _get('trending') == true,
            onChanged: canEdit ? (v) => _set('trending', v) : null,
          ),
          PlainField(
            label: l.admTrendingScore,
            help: l.admTrendingScoreHelp,
            number: true,
            value: _str('trendingScore'),
            enabled: canEdit,
            onChanged: (v) => _set('trendingScore', num.tryParse(v)),
          ),
          ToggleField(
            label: l.admDemoProduct,
            help: l.admDemoHelp,
            value: _get('demo') == true,
            onChanged: canEdit ? (v) => _set('demo', v) : null,
          ),
        ]),
        _section(l.admOutfitBuilder, [_outfit(canEdit)]),
        _section(l.admSeo, [
          PlainField(
            label: l.admSlug,
            ltr: true,
            help: l.admSlugHelp,
            value: _str('seo.slug'),
            enabled: canEdit,
            onChanged: (v) => _set(
              'seo.slug',
              v.toLowerCase().replaceAll(RegExp(r'[^a-z0-9-]+'), '-'),
            ),
          ),
          gapField,
          I18nField(
            label: l.admMetaTitle,
            maxLength: 70,
            value: i18nOf(_get('seo.metaTitle')),
            enabled: canEdit,
            onChanged: (v) => _set('seo.metaTitle', v),
          ),
          gapField,
          I18nField(
            label: l.admMetaDescription,
            maxLength: 160,
            multiline: true,
            value: i18nOf(_get('seo.metaDescription')),
            enabled: canEdit,
            onChanged: (v) => _set('seo.metaDescription', v),
          ),
        ]),
        if (widget.productId != null)
          _section(l.admPriceHistory, [_PriceHistory(productId: _id)]),
      ],
    );

    final preview = _Preview(
      id: _id,
      data: _data!,
      show3d: _preview3d,
      on3d: (v) => setState(() => _preview3d = v),
    );

    final title = _str('name').isEmpty ? l.admNewProduct : _str('name');
    return AdminPage(
      title: title,
      subtitle:
          '${_published ? l.admPublished : l.admDraft}${_dirty ? ' · ${l.admUnsaved}' : ''}',
      actions: [
        OPButton(
          label: l.admBack,
          icon: OPIcons.back,
          variant: OPButtonVariant.ghost,
          compact: true,
          onPressed: () => context.go('/admin/products'),
        ),
        if (canEdit) ...[
          OPButton(
            label: l.admSaveDraft,
            variant: OPButtonVariant.secondary,
            compact: true,
            onPressed: _busy ? null : () => _save(publish: false),
          ),
          OPButton(
            label: _published ? l.admSaveChanges : l.admPublish,
            compact: true,
            state: _busy ? OPButtonState.loading : OPButtonState.idle,
            onPressed: _busy ? null : () => _save(publish: true),
          ),
          if (widget.productId != null)
            OPIconButton(
              icon: OPIcons.clear,
              tooltip: l.admDelete,
              onPressed: _delete,
            ),
        ],
      ],
      child: LayoutBuilder(
        builder: (context, c) => c.maxWidth > 1100
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: form),
                  const SizedBox(width: OPSpace.xl),
                  SizedBox(width: 340, child: preview),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [form, preview],
              ),
      ),
    );
  }

  Widget _section(String title, List<Widget> children) => Padding(
    padding: const EdgeInsets.only(bottom: OPSpace.lg),
    child: AdminCard(
      title: title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    ),
  );

  Widget _pictures(bool canEdit) {
    final l = context.l10n;
    final op = context.op;
    final images = ((_get('images') as List?) ?? const []).cast<String>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (images.isEmpty)
          Text(
            l.admNoPicturesYet,
            style: context.text.bodyMedium!.copyWith(color: op.muted),
          )
        else
          SizedBox(
            height: 132,
            child: ReorderableListView(
              scrollDirection: Axis.horizontal,
              buildDefaultDragHandles: canEdit,
              onReorderItem: (from, to) {
                final list = [...images];
                final item = list.removeAt(from);
                list.insert(to, item);
                _set('images', list);
              },
              children: [
                for (var i = 0; i < images.length; i++)
                  Padding(
                    key: ValueKey(images[i]),
                    padding: const EdgeInsetsDirectional.only(end: OPSpace.sm),
                    child: Stack(
                      children: [
                        ClipRRect(
                          borderRadius: OPRadius.mediumAll,
                          child: Image.network(
                            images[i],
                            width: 110,
                            height: 120,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Container(
                              width: 110,
                              height: 120,
                              color: op.tint,
                              child: const Icon(Icons.broken_image_outlined),
                            ),
                          ),
                        ),
                        if (i == 0)
                          PositionedDirectional(
                            start: 4,
                            top: 4,
                            child: StatusPill(
                              l.admMainPicture,
                              tone: Tone.info,
                            ),
                          ),
                        if (canEdit)
                          PositionedDirectional(
                            end: 0,
                            top: 0,
                            child: OPIconButton(
                              icon: OPIcons.close,
                              tooltip: l.admRemove,
                              filled: true,
                              size: 32,
                              onPressed: () =>
                                  _set('images', [...images]..removeAt(i)),
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        const SizedBox(height: OPSpace.md),
        if (canEdit)
          Wrap(
            spacing: OPSpace.sm,
            runSpacing: OPSpace.sm,
            children: [
              OPButton(
                label: l.admUploadPictures,
                icon: Icons.add_photo_alternate_outlined,
                variant: OPButtonVariant.secondary,
                compact: true,
                state: _uploading ? OPButtonState.loading : OPButtonState.idle,
                onPressed: _uploading ? null : _upload,
              ),
              OPButton(
                label: l.admAddPictureLink,
                icon: Icons.link_rounded,
                variant: OPButtonVariant.ghost,
                compact: true,
                onPressed: () async {
                  final url = await promptText(
                    context,
                    l.admPictureLink,
                    hint: 'https://',
                  );
                  if (url != null && url.startsWith('http')) {
                    _set('images', [...images, url]);
                  }
                },
              ),
            ],
          ),
        const SizedBox(height: OPSpace.xs),
        Text(
          l.admPicturesHelp,
          style: context.text.bodySmall!.copyWith(color: op.muted),
        ),
      ],
    );
  }

  Widget _offer(Store s, bool canEdit) {
    final l = context.l10n;
    final fmt = AdminFormat.of(context);
    final key = 'prices.${s.key}';
    final on = _get(key) is Map;
    return Padding(
      padding: const EdgeInsets.only(bottom: OPSpace.md),
      child: Container(
        padding: const EdgeInsets.all(OPSpace.md),
        decoration: BoxDecoration(
          border: Border.all(color: context.op.border),
          borderRadius: OPRadius.mediumAll,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ToggleField(
              label: l.admSoldAt(s.label),
              value: on,
              onChanged: !canEdit
                  ? null
                  : (v) => setState(() {
                      final prices = Map<String, dynamic>.from(
                        (_get('prices') as Map?) ?? {},
                      );
                      if (v) {
                        prices[s.key] = {'currency': 'TRY', 'inStock': true};
                      } else {
                        prices.remove(s.key);
                      }
                      _data!['prices'] = prices;
                      _dirty = true;
                    }),
            ),
            if (on) ...[
              FormColumns(
                children: [
                  PlainField(
                    label: l.admPriceTry,
                    number: true,
                    value: _str('$key.price'),
                    enabled: canEdit,
                    onChanged: (v) => _set(
                      '$key.price',
                      num.tryParse(v.replaceAll(',', '.')),
                    ),
                  ),
                  PlainField(
                    label: l.admOldPriceTry,
                    number: true,
                    value: _str('$key.originalPrice'),
                    enabled: canEdit,
                    onChanged: (v) => _set(
                      '$key.originalPrice',
                      num.tryParse(v.replaceAll(',', '.')),
                    ),
                  ),
                ],
              ),
              PlainField(
                label: l.admAffiliateLink,
                ltr: true,
                hint: 'https://',
                value: _str('$key.url'),
                enabled: canEdit,
                onChanged: (v) => _set('$key.url', v.trim()),
              ),
              ToggleField(
                label: l.admInStock,
                value: _get('$key.inStock') != false,
                onChanged: canEdit ? (v) => _set('$key.inStock', v) : null,
              ),
              Text(
                l.admLastChecked(
                  fmt.dateTime(ProductDocument.date(_get('$key.updatedAt'))),
                ),
                style: context.text.bodySmall!.copyWith(
                  color: context.op.muted,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _outfit(bool canEdit) {
    final l = context.l10n;
    final hex = _str('colorHex');
    final colour = ProductDocument.parseHex(hex);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l.admOutfitHelp,
          style: context.text.bodySmall!.copyWith(color: context.op.muted),
        ),
        gapField,
        FormColumns(
          children: [
            SelectField<String>(
              label: l.admLayer,
              value: _data!['layer'] as String?,
              options: [for (final s in GarmentSlot.values) (s.name, s.label)],
              onChanged: canEdit ? (v) => _set('layer', v) : null,
            ),
            SelectField<String>(
              label: l.admGarmentType,
              value: _data!['garmentType'] as String?,
              options: [
                for (final t in GarmentType.values)
                  (t.name, '${t.name} (${t.slot.label})'),
              ],
              onChanged: canEdit ? (v) => _set('garmentType', v) : null,
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: PlainField(
                    label: l.admColorHex,
                    ltr: true,
                    hint: '#1E1E1E',
                    value: hex,
                    enabled: canEdit,
                    onChanged: (v) => _set('colorHex', v.trim().toUpperCase()),
                  ),
                ),
                const SizedBox(width: OPSpace.sm),
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: colour ?? Colors.transparent,
                    borderRadius: OPRadius.mediumAll,
                    border: Border.all(color: context.op.inputBorder),
                  ),
                ),
              ],
            ),
            SelectField<String>(
              label: l.admPattern,
              value: _data!['pattern'] as String?,
              options: [
                for (final p in GarmentPattern.values) (p.name, p.name),
              ],
              onChanged: canEdit ? (v) => _set('pattern', v) : null,
            ),
          ],
        ),
        ToggleField(
          label: l.admShowOnModel,
          help: l.admShowOnModelHelp,
          value: _get('showOnModel') != false,
          onChanged: canEdit ? (v) => _set('showOnModel', v) : null,
        ),
      ],
    );
  }
}

/// Asks for one line of text.
Future<String?> promptText(
  BuildContext context,
  String title, {
  String? hint,
  String initial = '',
}) {
  final c = TextEditingController(text: initial);
  final l = context.l10n;
  return showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: SizedBox(
        width: 420,
        child: TextField(
          controller: c,
          autofocus: true,
          decoration: InputDecoration(hintText: hint),
          onSubmitted: (v) => Navigator.pop(context, v.trim()),
        ),
      ),
      actions: [
        OPButton(
          label: l.admCancel,
          variant: OPButtonVariant.ghost,
          compact: true,
          onPressed: () => Navigator.pop(context),
        ),
        OPButton(
          label: l.admOk,
          compact: true,
          onPressed: () => Navigator.pop(context, c.text.trim()),
        ),
      ],
    ),
  );
}

/// The product as shoppers will see it: its card, the model wearing it, and
/// the full product page in a dialog.
class _Preview extends StatelessWidget {
  const _Preview({
    required this.id,
    required this.data,
    required this.show3d,
    required this.on3d,
  });

  final String id;
  final Map<String, dynamic> data;
  final bool show3d;
  final ValueChanged<bool> on3d;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final product = previewProduct(id, data);
    return AdminCard(
      title: l.admLivePreview,
      child: product == null
          ? Text(
              l.admPreviewNeeds,
              style: context.text.bodyMedium!.copyWith(color: context.op.muted),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 260,
                  child: ProductCard(
                    product: product,
                    onTap: () => _openPage(context, product),
                  ),
                ),
                const SizedBox(height: OPSpace.md),
                OPButton(
                  label: l.admPreviewPage,
                  icon: Icons.open_in_full_rounded,
                  variant: OPButtonVariant.secondary,
                  compact: true,
                  onPressed: () => _openPage(context, product),
                ),
                if (product.garment != null || product.layer != null) ...[
                  const SizedBox(height: OPSpace.lg),
                  SlidingToggle(
                    options: const ['2D', '3D'],
                    selectedIndex: show3d ? 1 : 0,
                    onChanged: (i) => on3d(i == 1),
                  ),
                  const SizedBox(height: OPSpace.sm),
                  SizedBox(
                    height: 360,
                    child: FashionModel(
                      outfit: Outfit.empty.wear(product),
                      figure: product.gender == Gender.men
                          ? ModelFigure.man
                          : ModelFigure.woman,
                      live3d: show3d,
                      semanticLabel: l.admModelPreview,
                    ),
                  ),
                ],
              ],
            ),
    );
  }

  void _openPage(BuildContext context, Product product) {
    showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        insetPadding: const EdgeInsets.all(OPSpace.xl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: _PagePreview(product: product),
        ),
      ),
    );
  }
}

class _PagePreview extends StatefulWidget {
  const _PagePreview({required this.product});
  final Product product;

  @override
  State<_PagePreview> createState() => _PagePreviewState();
}

class _PagePreviewState extends State<_PagePreview> {
  int _colour = 0;
  String? _size;
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final wide = MediaQuery.sizeOf(context).width > 900;
    final gallery = ProductGallery(product: p, art: p.art);
    final buy = BuyBox(
      product: p,
      colourIndex: _colour,
      onColour: (i) => setState(() => _colour = i),
      size: _size,
      onSize: (s) => setState(() => _size = s),
      onRatingTap: () => setState(() => _tab = 1),
    );
    return Stack(
      children: [
        SingleChildScrollView(
          padding: const EdgeInsets.all(OPSpace.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (wide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: gallery),
                    const SizedBox(width: OPSpace.xxl),
                    Expanded(child: buy),
                  ],
                )
              else ...[
                gallery,
                const SizedBox(height: OPSpace.xl),
                buy,
              ],
              const SizedBox(height: OPSpace.xxl),
              StoreComparison(product: p),
              const SizedBox(height: OPSpace.xxl),
              ProductTabs(
                product: p,
                index: _tab,
                onChanged: (i) => setState(() => _tab = i),
              ),
            ],
          ),
        ),
        PositionedDirectional(
          end: OPSpace.sm,
          top: OPSpace.sm,
          child: OPIconButton(
            icon: OPIcons.close,
            tooltip: context.l10n.admClose,
            filled: true,
            onPressed: () => Navigator.pop(context),
          ),
        ),
      ],
    );
  }
}

final _historyProvider = StreamProvider.autoDispose
    .family<List<AdminDoc>, String>(
      (ref, id) => ref
          .watch(firestoreProvider)
          .collection('products/$id/priceHistory')
          .orderBy('at')
          .limitToLast(120)
          .snapshots()
          .map((s) => s.docs.map(AdminDoc.of).toList()),
    );

/// Lowest price over time, from `products/{id}/priceHistory`.
class _PriceHistory extends ConsumerWidget {
  const _PriceHistory({required this.productId});
  final String productId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final fmt = AdminFormat.of(context);
    final history = ref.watch(_historyProvider(productId));
    return AsyncBody(
      value: history,
      builder: (points) {
        if (points.length < 2) {
          return Text(
            l.admNoPriceHistory,
            style: context.text.bodyMedium!.copyWith(color: context.op.muted),
          );
        }
        return LineChart(
          labels: [
            for (final p in points)
              fmt.shortDay(p.date('at') ?? DateTime.now()),
          ],
          format: (v) => fmt.price(v),
          semanticLabel: l.admPriceHistory,
          series: [
            ChartSeries(l.admLowestPrice, [
              for (final p in points) (p.numOr('lowestPrice') ?? 0).toDouble(),
            ]),
          ],
        );
      },
    );
  }
}
