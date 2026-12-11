import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../app/tokens.dart';
import '../../data/models/product.dart';
import '../../data/models/store.dart';
import '../../data/product_list.dart';
import '../../data/search.dart';
import '../../l10n/l10n.dart';
import '../../l10n/labels.dart';
import '../../ui/components/components.dart';

/// Category, gender, store and deal filters. A sidebar on desktop; the body
/// of the filters sheet on smaller screens. For a typed search, counts show
/// how many of the [matched] results each option would leave; when browsing
/// ([matched] is null) there are no counts.
class SearchFilterPanel extends StatelessWidget {
  const SearchFilterPanel({
    super.key,
    required this.filters,
    required this.matched,
    required this.onChanged,
    this.showSort = false,
  });

  final SearchFilters filters;

  /// Results for the query before filters, used for the counts. Null when
  /// browsing: the results are paged from the database.
  final List<Product>? matched;
  final ValueChanged<SearchFilters> onChanged;

  /// Include the sort options (the phone sheet has no separate sort menu).
  final bool showSort;

  @override
  Widget build(BuildContext context) {
    final f = filters;
    final l = context.l10n;
    final m = matched;
    int? countWith(SearchFilters g) =>
        m == null ? null : ProductSearch.apply(m, g).length;

    final categories = ProductCategory.values
        .where(
          (c) => m == null || m.any((p) => p.category == c) || f.category == c,
        )
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showSort) ...[
          _GroupTitle(l.searchSortBy),
          Wrap(
            spacing: OPSpace.sm,
            runSpacing: OPSpace.sm,
            children: [
              for (final s in SearchSort.values)
                OPChip(
                  label: s.labelOf(context),
                  dense: true,
                  selected: f.sort == s,
                  onTap: () => onChanged(f.copyWith(sort: s)),
                ),
            ],
          ),
          const SizedBox(height: OPSpace.xl),
        ],
        _GroupTitle(l.searchFilterCategory),
        Wrap(
          spacing: OPSpace.sm,
          runSpacing: OPSpace.sm,
          children: [
            OPChip(
              label: l.navAll,
              dense: true,
              selected: f.category == null,
              onTap: () => onChanged(f.copyWith(category: () => null)),
            ),
            for (final c in categories)
              OPChip(
                label: c.labelOf(context),
                dense: true,
                selected: f.category == c,
                semanticLabel: m == null
                    ? null
                    : l.searchOptionResults(
                        c.labelOf(context),
                        countWith(f.copyWith(category: () => c))!,
                      ),
                onTap: () => onChanged(
                  f.copyWith(category: () => f.category == c ? null : c),
                ),
              ),
          ],
        ),
        const SizedBox(height: OPSpace.xl),
        _GroupTitle(l.searchFilterGender),
        Wrap(
          spacing: OPSpace.sm,
          runSpacing: OPSpace.sm,
          children: [
            OPChip(
              label: l.navAll,
              dense: true,
              selected: f.gender == null,
              onTap: () => onChanged(f.copyWith(gender: () => null)),
            ),
            for (final g in Gender.values)
              OPChip(
                label: g.labelOf(context),
                dense: true,
                selected: f.gender == g,
                semanticLabel: m == null
                    ? null
                    : l.searchOptionResults(
                        g.labelOf(context),
                        countWith(f.copyWith(gender: () => g))!,
                      ),
                onTap: () => onChanged(
                  f.copyWith(gender: () => f.gender == g ? null : g),
                ),
              ),
          ],
        ),
        const SizedBox(height: OPSpace.xl),
        _GroupTitle(l.navFooterStores),
        for (final s in Store.values)
          _CheckRow(
            label: s.label,
            count: countWith(f.copyWith(stores: {s})),
            value: f.stores.contains(s),
            onChanged: (on) {
              final next = {...f.stores};
              on ? next.add(s) : next.remove(s);
              onChanged(f.copyWith(stores: next));
            },
          ),
        const SizedBox(height: OPSpace.lg),
        _GroupTitle(l.searchFilterDeals),
        _CheckRow(
          label: l.searchFilterOnSale,
          count: countWith(f.copyWith(onSaleOnly: true)),
          value: f.onSaleOnly,
          onChanged: (on) => onChanged(f.copyWith(onSaleOnly: on)),
        ),
        if (f.narrowing) ...[
          const SizedBox(height: OPSpace.lg),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OPButton(
              label: l.searchClearFilters,
              variant: OPButtonVariant.ghost,
              compact: true,
              icon: OPIcons.close,
              onPressed: () => onChanged(f.cleared()),
            ),
          ),
        ],
      ],
    );
  }
}

class _GroupTitle extends StatelessWidget {
  const _GroupTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: OPSpace.md),
    child: Semantics(header: true, child: Eyebrow(text)),
  );
}

/// A checkbox row with a result count, at least 44px tall.
class _CheckRow extends StatelessWidget {
  const _CheckRow({
    required this.label,
    required this.count,
    required this.value,
    required this.onChanged,
  });

  final String label;

  /// Null hides the count.
  final int? count;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    // One screen-reader node for the whole row: "Amazon.com.tr, 12 results,
    // checkbox, checked". The visual checkbox is hidden from semantics so it
    // isn't announced again without a label.
    return Semantics(
      label: count == null
          ? label
          : context.l10n.searchOptionResults(label, count!),
      checked: value,
      enabled: true,
      onTap: () => onChanged(!value),
      excludeSemantics: true,
      child: InkWell(
        borderRadius: OPRadius.inputAll,
        onTap: () => onChanged(!value),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: OPSize.buttonMin),
          child: Row(
            children: [
              Checkbox(value: value, onChanged: (v) => onChanged(v ?? false)),
              const SizedBox(width: OPSpace.xs),
              Expanded(child: Text(label, style: context.text.bodyMedium)),
              if (count != null)
                Text(
                  '$count',
                  style: context.text.bodySmall!.copyWith(color: op.muted),
                ),
              const SizedBox(width: OPSpace.sm),
            ],
          ),
        ),
      ),
    );
  }
}

/// Opens the filters as a sheet (phones) or dialog (tablets). Changes apply
/// live inside the sheet; "Show N results" applies and closes.
Future<void> showSearchFilters(
  BuildContext context, {
  required SearchFilters filters,
  required List<Product>? matched,
  required ValueChanged<SearchFilters> onApply,
}) async {
  final draft = ValueNotifier(filters);
  await showResponsiveSheet<void>(
    context,
    title: context.l10n.searchFilters,
    builder: (c) => ValueListenableBuilder(
      valueListenable: draft,
      builder: (c, f, _) => SearchFilterPanel(
        filters: f,
        matched: matched,
        showSort: true,
        onChanged: (g) => draft.value = g,
      ),
    ),
    footerBuilder: (c) => ValueListenableBuilder(
      valueListenable: draft,
      builder: (c, f, _) => Consumer(
        builder: (c, ref, _) {
          // Browsing counts in the database; a typed search counts here.
          final int? n = matched != null
              ? ProductSearch.apply(matched, f).length
              : ref.watch(productCountProvider(f)).value;
          return _ApplyButton(
            count: n,
            onPressed: () {
              onApply(f);
              Navigator.of(c).pop();
            },
          );
        },
      ),
    ),
  );
  draft.dispose();
}

/// "Show 12 results" at the foot of the filters sheet. While the count
/// loads it says "Show results"; with no results it is disabled.
class _ApplyButton extends StatelessWidget {
  const _ApplyButton({required this.count, required this.onPressed});

  final int? count;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final n = count;
    return OPButton(
      label: n == null
          ? context.l10n.searchFilters
          : n == 0
          ? context.l10n.searchNoResultsButton
          : context.l10n.searchShowResults(n),
      expand: true,
      onPressed: n == 0 ? null : onPressed,
    );
  }
}

/// "Sort: Best match" menu button.
class SortMenu extends StatelessWidget {
  const SortMenu({super.key, required this.value, required this.onChanged});

  final SearchSort value;
  final ValueChanged<SearchSort> onChanged;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    final mobile = context.isMobile;
    return MenuAnchor(
      alignmentOffset: const Offset(0, 6),
      menuChildren: [
        for (final s in SearchSort.values)
          MenuItemButton(
            onPressed: () => onChanged(s),
            leadingIcon: Icon(
              OPIcons.check,
              size: 18,
              color: s == value ? op.primary : Colors.transparent,
            ),
            child: Text(s.labelOf(context)),
          ),
      ],
      builder: (context, controller, _) => OPChip(
        label: mobile
            ? context.l10n.searchSort
            : context.l10n.searchSortValue(value.labelOf(context)),
        icon: OPIcons.sort,
        dense: true,
        semanticLabel: context.l10n.searchSortBySemantic(
          value.labelOf(context),
        ),
        onTap: () => controller.isOpen ? controller.close() : controller.open(),
      ),
    );
  }
}
