import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../app/tokens.dart';
import '../../l10n/l10n.dart';
import '../../ui/components/components.dart';
import '../core/format.dart';
import '../pages/products/product_model.dart';
import 'widgets.dart';

/// Chooses products (published ones) in a set order: featured rows,
/// collections, campaigns, the default outfit.
class ProductPickerField extends ConsumerWidget {
  const ProductPickerField({
    super.key,
    required this.label,
    required this.ids,
    required this.onChanged,
    this.enabled = true,
    this.max = 60,
    this.help,
  });

  final String label;
  final List<String> ids;
  final ValueChanged<List<String>> onChanged;
  final bool enabled;
  final int max;
  final String? help;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final all =
        ref.watch(adminProductsProvider).value ?? const <AdminProduct>[];
    final byId = {for (final p in all) p.id: p};
    return FieldBlock(
      label: label,
      help: help,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (ids.isEmpty)
            Text(
              l.admNoProductsChosen,
              style: context.text.bodySmall!.copyWith(color: context.op.muted),
            )
          else
            ReorderableListView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              buildDefaultDragHandles: enabled,
              onReorderItem: (from, to) {
                final list = [...ids];
                list.insert(to, list.removeAt(from));
                onChanged(list);
              },
              children: [
                for (final id in ids)
                  ListTile(
                    key: ValueKey(id),
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: _thumb(context, byId[id]),
                    title: Text(
                      byId[id]?.doc.str('name') ?? id,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: byId[id] == null
                        ? Text(l.admProductMissing)
                        : Text(
                            AdminFormat.of(context)
                                .price(byId[id]!.doc.numOr('lowestPrice')),
                          ),
                    trailing: enabled
                        ? OPIconButton(
                            icon: OPIcons.close,
                            tooltip: l.admRemove,
                            onPressed: () => onChanged([...ids]..remove(id)),
                          )
                        : null,
                  ),
              ],
            ),
          if (enabled && ids.length < max) ...[
            const SizedBox(height: OPSpace.sm),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: OPButton(
                label: l.admChooseProducts,
                icon: OPIcons.add,
                variant: OPButtonVariant.secondary,
                compact: true,
                onPressed: () async {
                  final picked = await showDialog<List<String>>(
                    context: context,
                    builder: (_) => _PickerDialog(
                      all: all.where((p) => p.published).toList(),
                      selected: ids,
                      max: max,
                    ),
                  );
                  if (picked != null) onChanged(picked);
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _thumb(BuildContext context, AdminProduct? p) {
    final url = p?.doc.str('imageUrl') ?? '';
    return ClipRRect(
      borderRadius: OPRadius.smallAll,
      child: url.startsWith('http')
          ? Image.network(
              url,
              width: 36,
              height: 36,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const SizedBox(width: 36, height: 36),
            )
          : Container(width: 36, height: 36, color: context.op.tint),
    );
  }
}

class _PickerDialog extends StatefulWidget {
  const _PickerDialog({
    required this.all,
    required this.selected,
    required this.max,
  });
  final List<AdminProduct> all;
  final List<String> selected;
  final int max;

  @override
  State<_PickerDialog> createState() => _PickerDialogState();
}

class _PickerDialogState extends State<_PickerDialog> {
  late final List<String> _picked = [...widget.selected];
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final q = _q.toLowerCase();
    final rows = widget.all
        .where(
          (p) =>
              q.isEmpty ||
              '${p.doc.str('name')} ${p.doc.str('brand')}'
                  .toLowerCase()
                  .contains(q),
        )
        .take(100)
        .toList();
    return AlertDialog(
      title: Text(l.admChooseProducts),
      content: SizedBox(
        width: 520,
        height: 480,
        child: Column(
          children: [
            OPSearchField(
              hint: l.admSearchProducts,
              height: 44,
              autofocus: true,
              onChanged: (v) => setState(() => _q = v),
            ),
            const SizedBox(height: OPSpace.sm),
            Expanded(
              child: ListView(
                children: [
                  for (final p in rows)
                    CheckboxListTile(
                      value: _picked.contains(p.id),
                      title: Text(
                        p.doc.str('name'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(p.doc.str('brand')),
                      onChanged: (on) => setState(() {
                        if (on == true && _picked.length < widget.max) {
                          _picked.add(p.id);
                        } else {
                          _picked.remove(p.id);
                        }
                      }),
                    ),
                ],
              ),
            ),
          ],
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
          label: l.admDoneCount(_picked.length),
          compact: true,
          onPressed: () => Navigator.pop(context, _picked),
        ),
      ],
    );
  }
}
