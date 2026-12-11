import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/tokens.dart';
import '../../l10n/l10n.dart';
import '../../ui/components/components.dart';
import '../core/admin_data.dart';
import '../core/admin_session.dart';
import '../core/files.dart';
import '../core/format.dart';
import '../core/roles.dart';
import '../core/storage.dart';
import 'table.dart';
import 'widgets.dart';

/// Builds the fields of an editor. Call [set] with a dotted path
/// (`title.en`, `rules.maxPrice`) to change a value.
typedef EditorFields = Widget Function(
  BuildContext context,
  Map<String, dynamic> data,
  void Function(String path, Object? value) set,
  bool canEdit,
);

/// A list of documents in one collection, with "Add", an edit dialog and
/// delete (after asking). Used by brands, coupons, campaigns, collections…
class CrudPage extends ConsumerWidget {
  const CrudPage({
    super.key,
    required this.title,
    this.subtitle,
    required this.collection,
    required this.area,
    required this.columns,
    required this.fields,
    required this.searchText,
    this.defaults = const {},
    this.orderBy,
    this.descending = false,
    this.idFor,
    this.itemName,
    this.emptyTitle,
    this.emptyMessage,
    this.extraActions = const [],
    this.beforeSave,
    this.validate,
    this.canAdd = true,
  });

  final String title;
  final String? subtitle;
  final String collection;
  final AdminArea area;
  final List<AdminColumn<AdminDoc>> columns;
  final EditorFields fields;
  final String Function(AdminDoc) searchText;
  final Map<String, dynamic> defaults;
  final String? orderBy;
  final bool descending;

  /// The document id for new items (a slug, an email); null: automatic.
  final String? Function(Map<String, dynamic> data)? idFor;

  /// "brand", "coupon": for dialog titles.
  final String Function(AppLocalizations)? itemName;
  final String? emptyTitle;
  final String? emptyMessage;
  final List<Widget> extraActions;

  /// Last changes before saving (computed fields).
  final Future<Map<String, dynamic>> Function(
    WidgetRef ref,
    Map<String, dynamic> data,
  )?
  beforeSave;

  /// A problem to show instead of saving, or null.
  final String? Function(AppLocalizations l, Map<String, dynamic> data)?
  validate;
  final bool canAdd;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final canEdit = ref.watch(adminSessionProvider).value!.canWrite(area);
    final docs = ref.watch(
      docsProvider(
        DocsQuery(collection, orderBy: orderBy, descending: descending),
      ),
    );
    return AdminPage(
      title: title,
      subtitle: subtitle,
      actions: [
        ...extraActions,
        if (canEdit && canAdd)
          OPButton(
            label: l.admAdd,
            icon: OPIcons.add,
            compact: true,
            onPressed: () => openEditor(context, ref, null, canEdit),
          ),
      ],
      child: AsyncBody(
        value: docs,
        onRetry: () => ref.invalidate(docsProvider),
        builder: (rows) => AdminTable<AdminDoc>(
          rows: rows,
          columns: columns,
          rowKey: (d) => d.id,
          searchText: searchText,
          exportName: 'onepress-$collection',
          emptyTitle: emptyTitle,
          emptyMessage: emptyMessage,
          onTap: (d) => openEditor(context, ref, d, canEdit),
        ),
      ),
    );
  }

  Future<void> openEditor(
    BuildContext context,
    WidgetRef ref,
    AdminDoc? doc,
    bool canEdit,
  ) {
    return showDialog<void>(
      context: context,
      builder: (_) =>
          _EditorDialog(page: this, doc: doc, canEdit: canEdit, parentRef: ref),
    );
  }
}

class _EditorDialog extends StatefulWidget {
  const _EditorDialog({
    required this.page,
    required this.doc,
    required this.canEdit,
    required this.parentRef,
  });

  final CrudPage page;
  final AdminDoc? doc;
  final bool canEdit;
  final WidgetRef parentRef;

  @override
  State<_EditorDialog> createState() => _EditorDialogState();
}

class _EditorDialogState extends State<_EditorDialog> {
  late final Map<String, dynamic> _data = _deepCopy(
    widget.doc?.data ?? widget.page.defaults,
  );
  bool _busy = false;
  String? _error;

  static Map<String, dynamic> _deepCopy(Map<String, dynamic> m) => {
    for (final e in m.entries)
      e.key: e.value is Map
          ? _deepCopy(Map<String, dynamic>.from(e.value as Map))
          : e.value is List
          ? List<Object?>.from(e.value as List)
          : e.value,
  };

  WidgetRef get ref => widget.parentRef;

  Future<void> _save() async {
    final l = context.l10n;
    final problem = widget.page.validate?.call(l, _data);
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      var data = Map<String, dynamic>.from(_data)
        ..remove('updatedAt')
        ..remove('updatedBy');
      if (widget.page.beforeSave != null) {
        data = await widget.page.beforeSave!(ref, data);
      }
      final c = widget.page.collection;
      if (widget.doc != null) {
        await saveDoc(ref, '$c/${widget.doc!.id}', data, merge: false);
      } else {
        final id = widget.page.idFor?.call(data);
        if (id != null && id.isNotEmpty) {
          await saveDoc(ref, '$c/$id', {
            ...data,
            'createdAt': DateTime.now(),
          }, merge: false);
        } else {
          await addDoc(ref, c, data);
        }
      }
      if (mounted) {
        Navigator.pop(context);
        showOPToast(context, l.admSaved);
      }
    } catch (e) {
      setState(() {
        _busy = false;
        _error = '$e'.contains('permission-denied')
            ? l.admErrorDeniedMessage
            : l.admErrorWithDetail('$e');
      });
    }
  }

  Future<void> _delete() async {
    final l = context.l10n;
    if (!await confirmAction(
      context,
      title: l.admDeleteItemTitle,
      message: l.admDeleteItemMessage,
    )) {
      return;
    }
    try {
      await deleteDoc(ref, '${widget.page.collection}/${widget.doc!.id}');
      if (mounted) {
        Navigator.pop(context);
        showOPToast(context, l.admDeleted);
      }
    } catch (e) {
      setState(() => _error = l.admErrorWithDetail('$e'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final name = widget.page.itemName?.call(l) ?? '';
    final title = widget.doc == null ? l.admAddItem(name) : l.admEditItem(name);
    final mobile = context.isMobile;
    final body = SingleChildScrollView(
      padding: const EdgeInsets.all(OPSpace.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          widget.page.fields(context, _data, (path, value) {
            setState(() => pathSet(_data, path, value));
          }, widget.canEdit),
          if (_error != null) ...[
            gapField,
            Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
        ],
      ),
    );
    final actions = Padding(
      padding: const EdgeInsets.all(OPSpace.lg),
      child: Wrap(
        alignment: WrapAlignment.end,
        spacing: OPSpace.sm,
        runSpacing: OPSpace.sm,
        children: [
          if (widget.doc != null && widget.canEdit)
            OPButton(
              label: l.admDelete,
              variant: OPButtonVariant.ghost,
              compact: true,
              onPressed: _busy ? null : _delete,
            ),
          OPButton(
            label: l.admCancel,
            variant: OPButtonVariant.secondary,
            compact: true,
            onPressed: () => Navigator.pop(context),
          ),
          if (widget.canEdit)
            OPButton(
              label: l.admSave,
              compact: true,
              state: _busy ? OPButtonState.loading : OPButtonState.idle,
              onPressed: _busy ? null : _save,
            ),
        ],
      ),
    );
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            OPSpace.xl,
            OPSpace.xl,
            OPSpace.sm,
            0,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              OPIconButton(
                icon: OPIcons.close,
                tooltip: l.admClose,
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
        Flexible(child: body),
        actions,
      ],
    );
    return mobile
        ? Dialog.fullscreen(child: SafeArea(child: content))
        : Dialog(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720, maxHeight: 820),
              child: content,
            ),
          );
  }
}

/// A picture field: preview, upload (WebP) or paste a link.
class ImageField extends StatefulWidget {
  const ImageField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    required this.folder,
    this.enabled = true,
    this.help,
  });

  final String label;
  final String value;
  final ValueChanged<String> onChanged;
  final String folder;
  final bool enabled;
  final String? help;

  @override
  State<ImageField> createState() => _ImageFieldState();
}

class _ImageFieldState extends State<ImageField> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return FieldBlock(
      label: widget.label,
      help: widget.help,
      child: Row(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              borderRadius: OPRadius.mediumAll,
              border: Border.all(color: Theme.of(context).dividerColor),
            ),
            clipBehavior: Clip.antiAlias,
            child: widget.value.startsWith('http')
                ? Image.network(
                    widget.value,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) =>
                        const Icon(Icons.broken_image_outlined),
                  )
                : const Icon(Icons.image_outlined),
          ),
          const SizedBox(width: OPSpace.md),
          if (widget.enabled)
            Expanded(
              child: Wrap(
                spacing: OPSpace.sm,
                runSpacing: OPSpace.sm,
                children: [
                  OPButton(
                    label: l.admUpload,
                    icon: Icons.upload_rounded,
                    variant: OPButtonVariant.secondary,
                    compact: true,
                    state: _busy ? OPButtonState.loading : OPButtonState.idle,
                    onPressed: _busy ? null : () => _upload(context),
                  ),
                  if (widget.value.isNotEmpty)
                    OPButton(
                      label: l.admRemove,
                      variant: OPButtonVariant.ghost,
                      compact: true,
                      onPressed: () => widget.onChanged(''),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _upload(BuildContext context) async {
    final files = await pickFiles(accept: 'image/*');
    if (files.isEmpty || !context.mounted) return;
    setState(() => _busy = true);
    try {
      widget.onChanged(await uploadPicture(files.first, widget.folder));
    } catch (e) {
      if (context.mounted) {
        showOPToast(
          context,
          context.l10n.admErrorWithDetail('$e'),
          icon: OPIcons.info,
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}
