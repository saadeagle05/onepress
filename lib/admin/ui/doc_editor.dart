import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/l10n.dart';
import '../../ui/components/components.dart';
import '../core/admin_data.dart';
import '../core/admin_session.dart';
import '../core/format.dart';
import '../core/roles.dart';
import 'crud.dart';
import 'widgets.dart';

/// Edits one document (`content/seo`, `settings/public`…) with a Save
/// button. Leaving the page with unsaved changes asks first.
class DocEditorPage extends ConsumerStatefulWidget {
  const DocEditorPage({
    super.key,
    required this.title,
    this.subtitle,
    required this.path,
    required this.area,
    required this.fields,
    this.extraActions = const [],
    this.beforeSave,
  });

  final String title;
  final String? subtitle;
  final String path;
  final AdminArea area;
  final EditorFields fields;
  final List<Widget> extraActions;
  final Future<Map<String, dynamic>> Function(
    WidgetRef ref,
    Map<String, dynamic> data,
  )?
  beforeSave;

  @override
  ConsumerState<DocEditorPage> createState() => _DocEditorPageState();
}

class _DocEditorPageState extends ConsumerState<DocEditorPage> {
  Map<String, dynamic>? _data;
  bool _dirty = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    ref
        .read(firestoreProvider)
        .doc(widget.path)
        .get()
        .then(
          (d) {
            if (mounted) {
              setState(() => _data = Map<String, dynamic>.from(d.data() ?? {}));
            }
          },
          onError: (Object e) {
            if (mounted) setState(() => _data = {'__error': '$e'});
          },
        );
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    var data = Map<String, dynamic>.from(_data!)
      ..remove('updatedAt')
      ..remove('updatedBy');
    if (widget.beforeSave != null) data = await widget.beforeSave!(ref, data);
    if (!mounted) return;
    final ok = await runWithToast(
      context,
      () => saveDoc(ref, widget.path, data, merge: false),
    );
    if (mounted) {
      setState(() {
        _busy = false;
        if (ok) _dirty = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final canEdit = ref
        .watch(adminSessionProvider)
        .value!
        .canWrite(widget.area);
    if (_data == null) return const LoadingBox();
    if (_data!.containsKey('__error')) {
      return ErrorBox(error: _data!['__error']!);
    }
    return PopScope(
      canPop: !_dirty,
      child: AdminPage(
        title: widget.title,
        subtitle: widget.subtitle,
        actions: [
          ...widget.extraActions,
          if (canEdit)
            OPButton(
              label: _dirty ? l.admSave : l.admSaved,
              compact: true,
              state: _busy ? OPButtonState.loading : OPButtonState.idle,
              onPressed: _dirty && !_busy ? _save : null,
            ),
        ],
        child: widget.fields(context, _data!, (path, value) {
          setState(() {
            pathSet(_data!, path, value);
            _dirty = true;
          });
        }, canEdit),
      ),
    );
  }
}
