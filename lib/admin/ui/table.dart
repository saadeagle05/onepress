import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../app/tokens.dart';
import '../../l10n/l10n.dart';
import '../../ui/components/components.dart';
import '../core/csv.dart';
import '../core/files.dart';
import '../core/format.dart';
import 'widgets.dart';

/// One column of an [AdminTable].
class AdminColumn<T> {
  const AdminColumn({
    required this.id,
    required this.label,
    required this.cell,
    this.sort,
    this.csv,
    this.flex = 2,
    this.numeric = false,
    this.visible = true,
  });

  final String id;
  final String label;
  final Widget Function(T row) cell;

  /// Sort key; null makes the column unsortable.
  final Comparable<Object?>? Function(T row)? sort;

  /// Value written to CSV exports; defaults to [sort].
  final Object? Function(T row)? csv;
  final int flex;
  final bool numeric;

  /// Shown until the admin hides it with the column chooser.
  final bool visible;
}

/// A searchable, sortable, paged table with a column chooser, selection for
/// bulk actions and CSV export. On phones rows become cards.
class AdminTable<T> extends StatefulWidget {
  const AdminTable({
    super.key,
    required this.rows,
    required this.columns,
    required this.rowKey,
    this.searchText,
    this.filters = const [],
    this.onTap,
    this.bulkActions,
    this.pageSize = 25,
    this.exportName,
    this.emptyTitle,
    this.emptyMessage,
    this.initialSort,
    this.initialDescending = false,
    this.toolbar = const [],
  });

  final List<T> rows;
  final List<AdminColumn<T>> columns;
  final String Function(T row) rowKey;

  /// Text the search box matches; null hides the search box.
  final String Function(T row)? searchText;

  /// Filter widgets shown next to the search box.
  final List<Widget> filters;
  final List<Widget> toolbar;
  final void Function(T row)? onTap;

  /// Buttons shown when rows are selected. Null turns selection off.
  final List<Widget> Function(List<T> selected, VoidCallback clear)?
  bulkActions;
  final int pageSize;

  /// File name (without .csv) for the export button; null hides it.
  final String? exportName;
  final String? emptyTitle;
  final String? emptyMessage;
  final String? initialSort;
  final bool initialDescending;

  @override
  State<AdminTable<T>> createState() => _AdminTableState<T>();
}

class _AdminTableState<T> extends State<AdminTable<T>> {
  String _query = '';
  late String? _sort = widget.initialSort;
  late bool _desc = widget.initialDescending;
  int _page = 0;
  final Set<String> _selected = {};
  late final Set<String> _hidden = {
    for (final c in widget.columns)
      if (!c.visible) c.id,
  };

  List<AdminColumn<T>> get _shown =>
      widget.columns.where((c) => !_hidden.contains(c.id)).toList();

  List<T> get _filtered {
    final q = _query.trim().toLowerCase();
    var out = widget.rows;
    if (q.isNotEmpty && widget.searchText != null) {
      out = out
          .where((r) => widget.searchText!(r).toLowerCase().contains(q))
          .toList();
    }
    final col = widget.columns.where((c) => c.id == _sort).firstOrNull;
    if (col?.sort != null) {
      out = [...out]
        ..sort((a, b) {
          final x = col!.sort!(a), y = col.sort!(b);
          if (x == null && y == null) return 0;
          if (x == null) return 1;
          if (y == null) return -1;
          final c = x.compareTo(y);
          return _desc ? -c : c;
        });
    }
    return out;
  }

  void _export(List<T> rows) {
    final cols = _shown;
    final data = [
      [for (final c in cols) c.label],
      for (final r in rows)
        [for (final c in cols) _csvValue((c.csv ?? c.sort)?.call(r))],
    ];
    downloadBytes(
      '${widget.exportName}-${dayKey(DateTime.now())}.csv',
      Csv.encodeBytes(data),
      'text/csv',
    );
  }

  static Object? _csvValue(Object? v) =>
      v is DateTime ? v.toIso8601String() : v;

  Future<void> _chooseColumns() async {
    await showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setLocal) => AlertDialog(
          title: Text(context.l10n.admColumns),
          content: SizedBox(
            width: 320,
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final c in widget.columns)
                  CheckboxListTile(
                    value: !_hidden.contains(c.id),
                    title: Text(c.label),
                    onChanged: (on) {
                      setLocal(() {});
                      setState(() {
                        if (on == true) {
                          _hidden.remove(c.id);
                        } else if (_shown.length > 1) {
                          _hidden.add(c.id);
                        }
                      });
                    },
                  ),
              ],
            ),
          ),
          actions: [
            OPButton(
              label: context.l10n.admDone,
              compact: true,
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final op = context.op;
    final fmt = AdminFormat.of(context);
    final rows = _filtered;
    final pages = (rows.length / widget.pageSize).ceil().clamp(1, 1 << 30);
    final page = _page.clamp(0, pages - 1);
    final start = page * widget.pageSize;
    final visible = rows.skip(start).take(widget.pageSize).toList();
    final selectable = widget.bulkActions != null;
    final selectedRows = [
      for (final r in widget.rows)
        if (_selected.contains(widget.rowKey(r))) r,
    ];
    final mobile = context.isMobile;
    final cols = _shown;

    final toolbar = Wrap(
      spacing: OPSpace.sm,
      runSpacing: OPSpace.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (widget.searchText != null)
          SizedBox(
            width: mobile ? double.infinity : 280,
            child: OPSearchField(
              hint: l.admSearchTable,
              height: 44,
              onChanged: (v) => setState(() {
                _query = v;
                _page = 0;
              }),
            ),
          ),
        ...widget.filters,
        ...widget.toolbar,
        OPIconButton(
          icon: Icons.view_column_outlined,
          tooltip: l.admColumns,
          onPressed: _chooseColumns,
        ),
        if (widget.exportName != null)
          OPIconButton(
            icon: Icons.download_rounded,
            tooltip: l.admExportCsv,
            onPressed: () => _export(rows),
          ),
      ],
    );

    Widget checkbox(T r) => Checkbox(
      value: _selected.contains(widget.rowKey(r)),
      onChanged: (on) => setState(() {
        final k = widget.rowKey(r);
        on == true ? _selected.add(k) : _selected.remove(k);
      }),
    );

    final header = Container(
      padding: const EdgeInsets.symmetric(
        horizontal: OPSpace.lg,
        vertical: OPSpace.sm,
      ),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: op.border)),
      ),
      child: Row(
        children: [
          if (selectable)
            Checkbox(
              tristate: true,
              value: visible.isEmpty
                  ? false
                  : visible.every((r) => _selected.contains(widget.rowKey(r)))
                  ? true
                  : visible.any((r) => _selected.contains(widget.rowKey(r)))
                  ? null
                  : false,
              onChanged: (_) => setState(() {
                final all = visible.every(
                  (r) => _selected.contains(widget.rowKey(r)),
                );
                for (final r in visible) {
                  all
                      ? _selected.remove(widget.rowKey(r))
                      : _selected.add(widget.rowKey(r));
                }
              }),
            ),
          for (final c in cols)
            Expanded(
              flex: c.flex,
              child: InkWell(
                onTap: c.sort == null
                    ? null
                    : () => setState(() {
                        if (_sort == c.id) {
                          _desc = !_desc;
                        } else {
                          _sort = c.id;
                          _desc = false;
                        }
                      }),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: OPSpace.xs,
                    vertical: OPSpace.xs,
                  ),
                  child: Row(
                    mainAxisAlignment: c.numeric
                        ? MainAxisAlignment.end
                        : MainAxisAlignment.start,
                    children: [
                      Flexible(
                        child: Text(
                          c.label,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.labelMedium!.copyWith(
                            color: op.muted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (_sort == c.id)
                        Icon(
                          _desc
                              ? Icons.arrow_downward_rounded
                              : Icons.arrow_upward_rounded,
                          size: 14,
                          color: op.muted,
                        ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );

    Widget row(T r) {
      if (mobile) {
        return InkWell(
          onTap: widget.onTap == null ? null : () => widget.onTap!(r),
          child: Container(
            padding: const EdgeInsets.all(OPSpace.lg),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: op.border)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (selectable) checkbox(r),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final c in cols.take(4))
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 110,
                                child: Text(
                                  c.label,
                                  style: context.text.bodySmall!.copyWith(
                                    color: op.muted,
                                  ),
                                ),
                              ),
                              Expanded(child: c.cell(r)),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }
      return InkWell(
        onTap: widget.onTap == null ? null : () => widget.onTap!(r),
        child: Container(
          constraints: const BoxConstraints(minHeight: 52),
          padding: const EdgeInsets.symmetric(
            horizontal: OPSpace.lg,
            vertical: OPSpace.sm,
          ),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: op.border)),
          ),
          child: Row(
            children: [
              if (selectable) checkbox(r),
              for (final c in cols)
                Expanded(
                  flex: c.flex,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: OPSpace.xs),
                    child: Align(
                      alignment: c.numeric
                          ? AlignmentDirectional.centerEnd
                          : AlignmentDirectional.centerStart,
                      child: DefaultTextStyle.merge(
                        style: context.text.bodyMedium!,
                        overflow: TextOverflow.ellipsis,
                        child: c.cell(r),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        toolbar,
        if (selectable && selectedRows.isNotEmpty) ...[
          const SizedBox(height: OPSpace.md),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: OPSpace.lg,
              vertical: OPSpace.sm,
            ),
            decoration: BoxDecoration(
              color: op.tint,
              borderRadius: OPRadius.mediumAll,
            ),
            child: Wrap(
              spacing: OPSpace.sm,
              runSpacing: OPSpace.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(l.admSelectedCount(selectedRows.length)),
                ...widget.bulkActions!(
                  selectedRows,
                  () => setState(_selected.clear),
                ),
                OPButton(
                  label: l.admClearSelection,
                  variant: OPButtonVariant.ghost,
                  compact: true,
                  onPressed: () => setState(_selected.clear),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: OPSpace.md),
        Container(
          decoration: BoxDecoration(
            color: op.card,
            borderRadius: OPRadius.cardAll,
            border: Border.all(color: op.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: rows.isEmpty
              ? EmptyBox(
                  title: widget.emptyTitle ?? l.admEmptyTitle,
                  message: _query.isEmpty
                      ? (widget.emptyMessage ?? l.admEmptyMessage)
                      : l.admNoMatches(_query),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (!mobile) header,
                    for (final r in visible) row(r),
                  ],
                ),
        ),
        if (rows.isNotEmpty) ...[
          const SizedBox(height: OPSpace.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                l.admPageRange(
                  fmt.number(start + 1),
                  fmt.number(start + visible.length),
                  fmt.number(rows.length),
                ),
                style: context.text.bodySmall!.copyWith(color: op.muted),
              ),
              const SizedBox(width: OPSpace.sm),
              OPIconButton(
                icon: Directionality.of(context) == TextDirection.rtl
                    ? OPIcons.chevronRight
                    : OPIcons.chevronLeft,
                tooltip: l.admPrevPage,
                onPressed: page > 0
                    ? () => setState(() => _page = page - 1)
                    : null,
              ),
              OPIconButton(
                icon: Directionality.of(context) == TextDirection.rtl
                    ? OPIcons.chevronLeft
                    : OPIcons.chevronRight,
                tooltip: l.admNextPage,
                onPressed: page < pages - 1
                    ? () => setState(() => _page = page + 1)
                    : null,
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// A small drop-down filter for a table toolbar.
class FilterDropdown<T> extends StatelessWidget {
  const FilterDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final T? value;
  final List<(T, String)> options;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    Text short(String t) =>
        Text(t, maxLines: 1, overflow: TextOverflow.ellipsis);
    // Long option names stay on one line instead of widening the bar.
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 220),
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: OPSpace.md),
        decoration: BoxDecoration(
          color: value == null ? op.card : op.tint,
          borderRadius: OPRadius.pillAll,
          border: Border.all(
            color: value == null ? op.inputBorder : op.primary,
          ),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<T?>(
            value: value,
            isExpanded: true,
            hint: short(label),
            borderRadius: OPRadius.mediumAll,
            items: [
              DropdownMenuItem<T?>(value: null, child: short(label)),
              for (final (v, text) in options)
                DropdownMenuItem<T?>(value: v, child: short(text)),
            ],
            onChanged: onChanged,
          ),
        ),
      ),
    );
  }
}
