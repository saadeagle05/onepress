import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/tokens.dart';
import '../../data/category_icons.dart';
import '../../data/models/product.dart';
import '../../data/site_content.dart';
import '../../l10n/l10n.dart';
import '../../l10n/labels.dart';
import 'chips.dart';

/// "All" plus every category. Scrolls sideways on phones, wraps on desktop.
/// Sections in the order set in Admin → Categories, without hidden ones.
List<ProductCategory> orderedSections(Map<String, dynamic> settings) {
  final order = ((settings['order'] as List?) ?? const [])
      .map((e) => '$e')
      .toList();
  final hidden = ((settings['hidden'] as List?) ?? const [])
      .map((e) => '$e')
      .toSet();
  final all = [...ProductCategory.values]
    ..sort((a, b) {
      final ia = order.indexOf(a.name), ib = order.indexOf(b.name);
      return (ia < 0 ? 999 + a.index : ia).compareTo(
        ib < 0 ? 999 + b.index : ib,
      );
    });
  return all.where((c) => !hidden.contains(c.name)).toList();
}

/// [section]'s subcategories in the admin's order, without hidden ones.
List<Subcategory> orderedSubcategories(
  ProductCategory section,
  Map<String, dynamic> settings,
) {
  final subOrder = settings['subOrder'];
  final order = subOrder is Map
      ? ((subOrder[section.name] as List?) ?? const [])
            .map((e) => '$e')
            .toList()
      : const <String>[];
  final hidden = ((settings['hidden'] as List?) ?? const [])
      .map((e) => '$e')
      .toSet();
  final all = [...section.subcategories]
    ..sort((a, b) {
      final ia = order.indexOf(a.name), ib = order.indexOf(b.name);
      return (ia < 0 ? 999 + a.index : ia).compareTo(
        ib < 0 ? 999 + b.index : ib,
      );
    });
  return all.where((s) => !hidden.contains(s.name)).toList();
}

IconData? _iconFor(Map<String, dynamic> settings, String name) {
  final icons = settings['icons'];
  return icons is Map ? categoryIcons['${icons[name]}'] : null;
}

class CategoryChips extends ConsumerWidget {
  const CategoryChips({
    super.key,
    required this.selected,
    required this.onChanged,
    this.scrollable = false,
    this.padding = EdgeInsets.zero,
  });

  /// Null means "All".
  final ProductCategory? selected;
  final ValueChanged<ProductCategory?> onChanged;
  final bool scrollable;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(categorySettingsProvider).value ?? const {};
    final chips = [
      OPChip(
        label: context.l10n.navAll,
        selected: selected == null,
        onTap: () => onChanged(null),
      ),
      for (final c in orderedSections(settings))
        OPChip(
          label: c.labelOf(context),
          icon: _iconFor(settings, c.name),
          selected: selected == c,
          onTap: () => onChanged(c),
        ),
    ];
    if (!scrollable) {
      return Padding(
        padding: padding,
        child: Wrap(
          spacing: OPSpace.sm,
          runSpacing: OPSpace.sm,
          children: chips,
        ),
      );
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: padding,
      child: Row(spacing: OPSpace.sm, children: chips),
    );
  }
}

/// "All" plus one chip per subcategory of [section]: "Dresses", "Jeans"…
/// Shown on each section page. Scrolls sideways on phones, wraps on desktop.
class SubcategoryChips extends ConsumerWidget {
  const SubcategoryChips({
    super.key,
    required this.section,
    required this.selected,
    required this.onChanged,
    this.scrollable = false,
    this.padding = EdgeInsets.zero,
  });

  final ProductCategory section;

  /// Null means every subcategory ("All").
  final Subcategory? selected;
  final ValueChanged<Subcategory?> onChanged;
  final bool scrollable;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(categorySettingsProvider).value ?? const {};
    final chips = [
      OPChip(
        label: context.l10n.searchAllOf(section.labelOf(context)),
        dense: true,
        selected: selected == null,
        onTap: () => onChanged(null),
      ),
      for (final s in orderedSubcategories(section, settings))
        OPChip(
          label: s.labelOf(context),
          icon: _iconFor(settings, s.name),
          dense: true,
          selected: selected == s,
          semanticLabel: context.l10n.navSubcategorySemantic(
            section.labelOf(context),
            s.labelOf(context),
          ),
          onTap: () => onChanged(selected == s ? null : s),
        ),
    ];
    if (!scrollable) {
      return Padding(
        padding: padding,
        child: Wrap(
          spacing: OPSpace.sm,
          runSpacing: OPSpace.sm,
          children: chips,
        ),
      );
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: padding,
      child: Row(spacing: OPSpace.sm, children: chips),
    );
  }
}
