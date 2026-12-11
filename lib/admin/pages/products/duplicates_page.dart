import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../ui/components/components.dart';
import '../../core/admin_session.dart';
import '../../core/format.dart';
import '../../core/labels.dart';
import '../../core/roles.dart';
import '../../ui/widgets.dart';
import 'product_model.dart';

/// Finds the same product listed more than once (usually once per store)
/// and merges their offers into one product, so shoppers compare prices on
/// one page.
class DuplicatesPage extends ConsumerStatefulWidget {
  const DuplicatesPage({super.key});

  @override
  ConsumerState<DuplicatesPage> createState() => _DuplicatesPageState();
}

class _DuplicatesPageState extends ConsumerState<DuplicatesPage> {
  double _threshold = 0.7;

  /// Groups of products whose brand + name are alike.
  List<List<AdminProduct>> _groups(List<AdminProduct> all) {
    final keys = {for (final p in all) p.id: matchKey(p.data)};
    final used = <String>{};
    final groups = <List<AdminProduct>>[];
    for (var i = 0; i < all.length; i++) {
      final a = all[i];
      if (used.contains(a.id) || keys[a.id]!.isEmpty) continue;
      final group = [a];
      for (var j = i + 1; j < all.length; j++) {
        final b = all[j];
        if (used.contains(b.id) ||
            b.doc.str('category') != a.doc.str('category')) {
          continue;
        }
        if (similarity(keys[a.id]!, keys[b.id]!) >= _threshold) group.add(b);
      }
      if (group.length > 1) {
        used.addAll(group.map((p) => p.id));
        groups.add(group);
      }
    }
    return groups;
  }

  /// Keeps [keep], copies the other products' store offers (and pictures)
  /// into it, then deletes the others.
  Future<void> _merge(AdminProduct keep, List<AdminProduct> others) async {
    final l = context.l10n;
    if (!await confirmAction(
      context,
      title: l.admMergeTitle,
      message: l.admMergeMessage(keep.doc.str('name'), others.length),
      confirmLabel: l.admMerge,
      danger: false,
    )) {
      return;
    }
    final db = ref.read(firestoreProvider);
    final uid = ref.read(adminSessionProvider).value!.uid;
    final prices = {...keep.offers};
    final images = [
      ...((keep.data['images'] as List?) ?? const []).cast<String>(),
    ];
    for (final o in others) {
      o.offers.forEach(
        (store, offer) => prices.putIfAbsent(store, () => offer),
      );
      for (final img
          in ((o.data['images'] as List?) ?? const []).cast<String>()) {
        if (!images.contains(img)) images.add(img);
      }
    }
    if (!mounted) return;
    await runWithToast(context, () async {
      final batch = db.batch();
      batch.set(
        db.collection(keep.collection).doc(keep.id),
        withDerivedFields({
          ...keep.data,
          'prices': prices,
          'images': images,
          'mergedFrom': FieldValue.arrayUnion([for (final o in others) o.id]),
          'updatedBy': uid,
          'updatedAt': FieldValue.serverTimestamp(),
        }),
      );
      for (final o in others) {
        batch.delete(db.collection(o.collection).doc(o.id));
      }
      await batch.commit();
    }, success: l.admMerged);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = AdminFormat.of(context);
    final canEdit = ref
        .watch(adminSessionProvider)
        .value!
        .canWrite(AdminArea.products);
    final products = ref.watch(adminProductsProvider);
    return AdminPage(
      title: l.admDuplicateFinder,
      subtitle: l.admDuplicatesSubtitle,
      actions: [
        OPButton(
          label: l.admBack,
          icon: OPIcons.back,
          variant: OPButtonVariant.ghost,
          compact: true,
          onPressed: () => context.go('/admin/products'),
        ),
      ],
      child: AsyncBody(
        value: products,
        builder: (all) {
          final groups = _groups(all);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Flexible(child: Text(l.admHowAlike)),
                  Expanded(
                    flex: 2,
                    child: Slider(
                      value: _threshold,
                      min: 0.4,
                      max: 1,
                      divisions: 12,
                      label: fmt.percent(_threshold),
                      onChanged: (v) => setState(() => _threshold = v),
                    ),
                  ),
                  Text(fmt.percent(_threshold)),
                ],
              ),
              gapField,
              if (groups.isEmpty)
                EmptyBox(
                  title: l.admNoDuplicates,
                  message: l.admNoDuplicatesMessage,
                  icon: Icons.check_circle_outline_rounded,
                )
              else
                for (final g in groups) ...[
                  AdminCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final p in g)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(p.doc.str('name')),
                            subtitle: Text(
                              '${p.doc.str('brand')} · ${p.offers.keys.map(storeLabel).join(', ')} · ${fmt.price(p.doc.numOr('lowestPrice'))}',
                            ),
                            onTap: () => context.go(
                              '/admin/products/${Uri.encodeComponent(p.id)}',
                            ),
                            trailing: canEdit
                                ? OPButton(
                                    label: l.admKeepThis,
                                    compact: true,
                                    variant: OPButtonVariant.secondary,
                                    onPressed: () => _merge(
                                      p,
                                      g.where((x) => x != p).toList(),
                                    ),
                                  )
                                : null,
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: OPSpace.md),
                ],
            ],
          );
        },
      ),
    );
  }
}
