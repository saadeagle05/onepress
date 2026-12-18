import 'package:flutter/material.dart';

import '../../../data/category_icons.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../app/tokens.dart';
import '../../../data/models/product.dart';
import '../../../l10n/l10n.dart';
import '../../../ui/components/components.dart';
import '../../core/admin_data.dart';
import '../../core/admin_session.dart';
import '../../core/l10n_table.g.dart';
import '../../core/roles.dart';
import '../../ui/widgets.dart';

/// The l10n key of a section's or subcategory's name (catWomen, subMenJeans).
String categoryKey(ProductCategory c) =>
    'cat${c.name[0].toUpperCase()}${c.name.substring(1)}';
String subcategoryKey(Subcategory s) =>
    'sub${s.name[0].toUpperCase()}${s.name.substring(1)}';

/// Order, icons and names (in five languages) of the shop's sections and
/// their subcategories, saved in `catalog/categories`. Names are text
/// overrides (translations/{lang}), so they change in the shop at once.
/// New sections need a code change (they're enums in product.dart).
class CategoriesPage extends ConsumerStatefulWidget {
  const CategoriesPage({super.key});

  @override
  ConsumerState<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends ConsumerState<CategoriesPage> {
  List<String>? _order;
  Map<String, List<String>> _subOrder = {};
  Set<String> _hidden = {};
  Map<String, String> _icons = {};
  final Map<String, Map<String, String>> _names = {};
  Map<String, Map<String, String>> _overrides = {};
  bool _dirty = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final db = ref.read(firestoreProvider);
    final doc = (await db.doc('catalog/categories').get()).data() ?? {};
    final tr = await db.collection('translations').get();
    if (!mounted) return;
    setState(() {
      final order = (doc['order'] as List?)?.cast<String>() ?? const [];
      _order = [
        ...order.where((n) => ProductCategory.values.any((c) => c.name == n)),
        for (final c in ProductCategory.values)
          if (!order.contains(c.name)) c.name,
      ];
      final subs = (doc['subOrder'] as Map?) ?? const {};
      _subOrder = {
        for (final c in ProductCategory.values)
          c.name: () {
            final saved =
                (subs[c.name] as List?)?.cast<String>() ?? const <String>[];
            final all = c.subcategories.map((s) => s.name).toList();
            return [
              ...saved.where(all.contains),
              ...all.where((s) => !saved.contains(s)),
            ];
          }(),
      };
      _hidden = {...((doc['hidden'] as List?)?.cast<String>() ?? const [])};
      _icons = Map<String, String>.from((doc['icons'] as Map?) ?? const {});
      _overrides = {
        for (final d in tr.docs)
          d.id: Map<String, String>.from(
            (d.data()['strings'] as Map?) ?? const {},
          ),
      };
    });
  }

  Map<String, String> _nameOf(String key) =>
      _names[key] ??
      {
        for (final lang in const ['en', 'tr', 'ar', 'fr', 'so'])
          lang: _overrides[lang]?[key] ?? l10nTable[key]?[lang] ?? '',
      };

  Future<void> _save() async {
    setState(() => _busy = true);
    await runWithToast(context, () async {
      await saveDoc(ref, 'catalog/categories', {
        'order': _order,
        'subOrder': _subOrder,
        'hidden': _hidden.toList(),
        'icons': _icons,
      }, merge: false);
      for (final lang in const ['en', 'tr', 'ar', 'fr', 'so']) {
        final strings = <String, String>{
          for (final e in _names.entries)
            if ((e.value[lang] ?? '') != (l10nTable[e.key]?[lang] ?? ''))
              e.key: e.value[lang] ?? '',
        };
        if (strings.isNotEmpty) {
          await saveDoc(ref, 'translations/$lang', {'strings': strings});
        }
      }
    });
    if (mounted) {
      setState(() {
        _busy = false;
        _dirty = false;
      });
    }
  }

  Future<void> _editNames(String key) async {
    final l = context.l10n;
    var value = _nameOf(key);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setLocal) => AlertDialog(
          title: Text(l.admCategoryNames),
          content: SizedBox(
            width: 440,
            child: I18nField(
              label: l.admName,
              value: value,
              onChanged: (v) => setLocal(() => value = v),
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
    if (ok == true) {
      setState(() {
        _names[key] = value;
        _dirty = true;
      });
    }
  }

  Future<void> _pickIcon(String name) async {
    final picked = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.admIcon),
        content: SizedBox(
          width: 360,
          child: Wrap(
            spacing: OPSpace.sm,
            runSpacing: OPSpace.sm,
            children: [
              for (final e in categoryIcons.entries)
                OPIconButton(
                  icon: e.value,
                  tooltip: e.key,
                  selected: _icons[name] == e.key,
                  onPressed: () => Navigator.pop(context, e.key),
                ),
            ],
          ),
        ),
      ),
    );
    if (picked != null) {
      setState(() {
        picked == 'none' ? _icons.remove(name) : _icons[name] = picked;
        _dirty = true;
      });
    }
  }

  Widget _row(
    String name,
    String key,
    String label,
    bool canEdit, {
    Widget? below,
  }) {
    final l = context.l10n;
    final hidden = _hidden.contains(name);
    return Column(
      key: ValueKey(name),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: IconButton(
            tooltip: l.admIcon,
            icon: Icon(
              categoryIcons[_icons[name]] ?? Icons.label_outline_rounded,
            ),
            onPressed: canEdit ? () => _pickIcon(name) : null,
          ),
          title: Text(
            label,
            style: hidden
                ? TextStyle(
                    color: context.op.muted,
                    decoration: TextDecoration.lineThrough,
                  )
                : null,
          ),
          subtitle: Text(
            _nameOf(key).entries
                .where((e) => e.key != 'en')
                .map((e) => e.value)
                .join(' · '),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: Wrap(
            spacing: 4,
            children: [
              if (canEdit)
                OPIconButton(
                  icon: Icons.translate_rounded,
                  tooltip: l.admCategoryNames,
                  onPressed: () => _editNames(key),
                ),
              if (canEdit)
                OPIconButton(
                  icon: hidden ? OPIcons.eyeOff : OPIcons.eye,
                  tooltip: hidden ? l.admShowInShop : l.admHideInShop,
                  onPressed: () => setState(() {
                    hidden ? _hidden.remove(name) : _hidden.add(name);
                    _dirty = true;
                  }),
                ),
            ],
          ),
        ),
        ?below,
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final canEdit = ref
        .watch(adminSessionProvider)
        .value!
        .canWrite(AdminArea.catalog);
    if (_order == null) return const LoadingBox();
    return AdminPage(
      title: l.admNavCategories,
      subtitle: l.admCategoriesSubtitle,
      actions: [
        if (canEdit)
          OPButton(
            label: l.admSave,
            compact: true,
            state: _busy ? OPButtonState.loading : OPButtonState.idle,
            onPressed: _dirty && !_busy ? _save : null,
          ),
      ],
      child: AdminCard(
        child: ReorderableListView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          buildDefaultDragHandles: canEdit,
          onReorderItem: (from, to) => setState(() {
            _order!.insert(to, _order!.removeAt(from));
            _dirty = true;
          }),
          children: [
            for (final name in _order!)
              () {
                final c = ProductCategory.values.firstWhere(
                  (x) => x.name == name,
                );
                return _row(
                  name,
                  categoryKey(c),
                  _nameOf(categoryKey(c))['en'] ?? c.label,
                  canEdit,
                  below: Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: OPSpace.xxl,
                      bottom: OPSpace.md,
                    ),
                    child: ReorderableListView(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      buildDefaultDragHandles: canEdit,
                      onReorderItem: (from, to) => setState(() {
                        final list = _subOrder[name]!;
                        list.insert(to, list.removeAt(from));
                        _dirty = true;
                      }),
                      children: [
                        for (final sub in _subOrder[name]!)
                          () {
                            final s = Subcategory.values.firstWhere(
                              (x) => x.name == sub,
                            );
                            return _row(
                              sub,
                              subcategoryKey(s),
                              _nameOf(subcategoryKey(s))['en'] ?? s.label,
                              canEdit,
                            );
                          }(),
                      ],
                    ),
                  ),
                );
              }(),
          ],
        ),
      ),
    );
  }
}
