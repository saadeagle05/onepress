import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../app/tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../ui/components/components.dart';
import '../../core/admin_data.dart';
import '../../core/admin_session.dart';
import '../../core/csv.dart';
import '../../core/files.dart';
import '../../core/format.dart';
import '../../core/l10n_table.g.dart';
import '../../core/roles.dart';
import '../../ui/table.dart';
import '../../ui/widgets.dart';

const _langs = ['en', 'tr', 'fa', 'ps', 'ar'];

/// The overrides saved in `translations/{lang}.strings`, per language.
final _overridesProvider =
    StreamProvider.autoDispose<Map<String, Map<String, String>>>((ref) {
      return ref
          .watch(firestoreProvider)
          .collection('translations')
          .snapshots()
          .map(
            (s) => {
              for (final d in s.docs)
                d.id: {
                  for (final e
                      in ((d.data()['strings'] as Map?) ?? const {}).entries)
                    '${e.key}': '${e.value}',
                },
            },
          );
    });

/// One shop text in every language: built-in and changed.
class _Row {
  _Row(this.key, this.builtIn, this.overrides);
  final String key;
  final Map<String, String> builtIn;
  final Map<String, String> overrides;
  String text(String lang) => (overrides[lang]?.trim().isNotEmpty ?? false)
      ? overrides[lang]!
      : (builtIn[lang] ?? '');
  bool get changed => overrides.values.any((v) => v.trim().isNotEmpty);
  bool get missing => _langs.any((x) => text(x).trim().isEmpty);
  bool get readOnly => l10nReadOnly.contains(key);
}

/// Placeholders like {name} in a text.
Set<String> placeholders(String s) =>
    RegExp(r'\{(\w+)\}').allMatches(s).map((m) => m[1]!).toSet();

/// Every text of the shop in the five languages. Saved changes reach the
/// shop at once (no new release); "Reset" goes back to the built-in text.
class TranslationsPage extends ConsumerStatefulWidget {
  const TranslationsPage({super.key});

  @override
  ConsumerState<TranslationsPage> createState() => _TranslationsPageState();
}

class _TranslationsPageState extends ConsumerState<TranslationsPage> {
  String? _filter;

  Future<void> _save(Map<String, Map<String, Object>> byLang) async {
    for (final e in byLang.entries) {
      if (e.value.isNotEmpty) {
        await saveDoc(ref, 'translations/${e.key}', {'strings': e.value});
      }
    }
  }

  Future<void> _edit(_Row row, bool canEdit) async {
    final l = context.l10n;
    final values = {for (final x in _langs) x: row.text(x)};
    final ok = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: SelectableText(row.key, textDirection: TextDirection.ltr),
        content: SizedBox(
          width: 560,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (row.readOnly) ...[
                  Text(l.admTextReadOnly, style: context.text.bodySmall),
                  gapField,
                ],
                if (placeholders(row.builtIn['en'] ?? '').isNotEmpty) ...[
                  Text(
                    l.admKeepPlaceholders(
                      placeholders(row.builtIn['en']!)
                          .map((p) => '{$p}')
                          .join(' '),
                    ),
                    style: context.text.bodySmall!.copyWith(
                      color: context.op.muted,
                    ),
                  ),
                  gapField,
                ],
                for (final lang in adminLanguages) ...[
                  Directionality(
                    textDirection: lang.isRtl
                        ? TextDirection.rtl
                        : TextDirection.ltr,
                    child: PlainField(
                      label: lang.nativeName,
                      multiline: true,
                      enabled: canEdit && !row.readOnly,
                      value: values[lang.code]!,
                      help: (row.overrides[lang.code]?.isNotEmpty ?? false)
                          ? l.admBuiltInText(row.builtIn[lang.code] ?? '')
                          : null,
                      onChanged: (v) => values[lang.code] = v,
                    ),
                  ),
                  gapField,
                ],
              ],
            ),
          ),
        ),
        actions: [
          if (canEdit && row.changed)
            OPButton(
              label: l.admResetToBuiltIn,
              variant: OPButtonVariant.ghost,
              compact: true,
              onPressed: () => Navigator.pop(c, 'reset'),
            ),
          OPButton(
            label: l.admCancel,
            variant: OPButtonVariant.secondary,
            compact: true,
            onPressed: () => Navigator.pop(c),
          ),
          if (canEdit && !row.readOnly)
            OPButton(
              label: l.admSave,
              compact: true,
              onPressed: () => Navigator.pop(c, 'save'),
            ),
        ],
      ),
    );
    if (ok == null || !mounted) return;
    if (ok == 'reset') {
      await runWithToast(
        context,
        () => _save({
          for (final x in _langs) x: {row.key: FieldValue.delete()},
        }),
        success: l.admSaved,
      );
      return;
    }
    final need = placeholders(row.builtIn['en'] ?? '');
    final broken = [
      for (final x in _langs)
        if (values[x]!.trim().isNotEmpty &&
            !placeholders(values[x]!).containsAll(need))
          x,
    ];
    if (broken.isNotEmpty) {
      showOPToast(
        context,
        l.admPlaceholderMissing(broken.join(', ').toUpperCase()),
        icon: OPIcons.info,
      );
      return;
    }
    await runWithToast(
      context,
      () => _save({
        for (final x in _langs)
          x: {
            // Same as built-in (or empty): no override needed.
            row.key: (values[x]!.trim().isEmpty || values[x] == row.builtIn[x])
                ? FieldValue.delete()
                : values[x]!,
          },
      }),
      success: l.admSaved,
    );
  }

  Future<void> _import(List<_Row> rows) async {
    final l = context.l10n;
    final files = await pickFiles(accept: '.csv,text/csv');
    if (files.isEmpty || !mounted) return;
    final records = Csv.records(Csv.decodeBytes(files.first.bytes));
    final byKey = {for (final r in rows) r.key: r};
    final changes = <String, Map<String, Object>>{
      for (final x in _langs) x: {},
    };
    var count = 0, skipped = 0;
    for (final rec in records) {
      final row = byKey[rec['key']];
      if (row == null || row.readOnly) {
        skipped++;
        continue;
      }
      for (final x in _langs) {
        final v = rec[x];
        if (v == null || v.trim().isEmpty || v == row.text(x)) continue;
        if (!placeholders(v)
            .containsAll(placeholders(row.builtIn['en'] ?? ''))) {
          skipped++;
          continue;
        }
        changes[x]![row.key] = v == row.builtIn[x] ? FieldValue.delete() : v;
        count++;
      }
    }
    if (count == 0) {
      if (mounted) {
        showOPToast(context, l.admImportNoChanges, icon: OPIcons.info);
      }
      return;
    }
    if (!mounted) return;
    if (!await confirmAction(
      context,
      title: l.admImportTextsTitle(count),
      message: skipped > 0
          ? l.admImportSkipped(skipped)
          : l.admImportTextsMessage,
      danger: false,
    )) {
      return;
    }
    if (!mounted) return;
    await runWithToast(
      context,
      () => _save(changes),
      success: l.admImported(count),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = AdminFormat.of(context);
    final canEdit = ref
        .watch(adminSessionProvider)
        .value!
        .canWrite(AdminArea.translations);
    final overrides = ref.watch(_overridesProvider);
    return AsyncBody(
      value: overrides,
      onRetry: () => ref.invalidate(_overridesProvider),
      builder: (o) {
        final all = [
          for (final e in l10nTable.entries)
            _Row(e.key, e.value, {
              for (final x in _langs)
                if (o[x]?[e.key] != null) x: o[x]![e.key]!,
            }),
        ];
        final rows = all
            .where(
              (r) => switch (_filter) {
                'missing' => r.missing,
                'changed' => r.changed,
                _ => true,
              },
            )
            .toList();
        return AdminPage(
          title: l.admNavTranslations,
          subtitle: l.admTranslationsSubtitle,
          actions: [
            if (canEdit)
              OPButton(
                label: l.admImportCsv,
                icon: Icons.upload_file_rounded,
                compact: true,
                variant: OPButtonVariant.secondary,
                onPressed: () => _import(all),
              ),
          ],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              StatGrid(
                children: [
                  StatTile(
                    label: l.admTexts,
                    value: f.number(all.length),
                    icon: Icons.translate_rounded,
                  ),
                  StatTile(
                    label: l.admChangedTexts,
                    value: f.number(all.where((r) => r.changed).length),
                    icon: Icons.edit_note_rounded,
                  ),
                  StatTile(
                    label: l.admMissingTexts,
                    value: f.number(all.where((r) => r.missing).length),
                    icon: Icons.error_outline_rounded,
                  ),
                ],
              ),
              gapSection,
              AdminTable<_Row>(
                rows: rows,
                rowKey: (r) => r.key,
                searchText: (r) => '${r.key} ${_langs.map(r.text).join(' ')}',
                exportName: 'onepress-translations',
                pageSize: 50,
                onTap: (r) => _edit(r, canEdit),
                filters: [
                  FilterDropdown<String>(
                    label: l.admShow,
                    value: _filter,
                    options: [
                      ('missing', l.admMissingTexts),
                      ('changed', l.admChangedTexts),
                    ],
                    onChanged: (v) => setState(() => _filter = v),
                  ),
                ],
                columns: [
                  AdminColumn(
                    id: 'key',
                    label: l.admKey,
                    flex: 2,
                    sort: (r) => r.key,
                    csv: (r) => r.key,
                    cell: (r) => Row(
                      children: [
                        Flexible(
                          child: Text(
                            r.key,
                            textDirection: TextDirection.ltr,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.bodySmall,
                          ),
                        ),
                        if (r.changed) ...[
                          const SizedBox(width: OPSpace.xs),
                          StatusPill(l.admChanged, tone: Tone.info),
                        ],
                        if (r.readOnly) ...[
                          const SizedBox(width: OPSpace.xs),
                          Icon(
                            Icons.lock_outline_rounded,
                            size: 14,
                            color: context.op.muted,
                          ),
                        ],
                      ],
                    ),
                  ),
                  for (final lang in adminLanguages)
                    AdminColumn<_Row>(
                      id: lang.code,
                      label: languageShort(lang),
                      flex: 3,
                      csv: (r) => r.text(lang.code),
                      cell: (r) => r.text(lang.code).trim().isEmpty
                          ? StatusPill(l.admMissingLabel, tone: Tone.warning)
                          : Text(
                              r.text(lang.code),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              textDirection: lang.isRtl
                                  ? TextDirection.rtl
                                  : TextDirection.ltr,
                            ),
                    ),
                ],
              ),
              gapField,
              Text(
                l.admTranslationsCsvHelp,
                style: context.text.bodySmall!.copyWith(
                  color: context.op.muted,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
