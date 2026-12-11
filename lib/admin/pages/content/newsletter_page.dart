import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/l10n.dart';
import '../../../ui/components/components.dart';
import '../../core/admin_data.dart';
import '../../core/admin_session.dart';
import '../../core/format.dart';
import '../../core/roles.dart';
import '../../ui/table.dart';
import '../../ui/widgets.dart';

/// Newsletter sign-ups (`newsletter/{email}`), with the date each person
/// agreed (KVKK). Unsubscribing keeps the record so they aren't re-added by
/// mistake; deleting removes it completely.
class NewsletterPage extends ConsumerStatefulWidget {
  const NewsletterPage({super.key});

  @override
  ConsumerState<NewsletterPage> createState() => _NewsletterPageState();
}

class _NewsletterPageState extends ConsumerState<NewsletterPage> {
  String? _status = 'subscribed';

  Future<void> _set(List<AdminDoc> rows, bool subscribed) async {
    final batch = ref.read(firestoreProvider).batch();
    final uid = ref.read(adminSessionProvider).value!.uid;
    for (final d in rows) {
      batch.set(ref.read(firestoreProvider).doc('newsletter/${d.id}'), {
        'status': subscribed ? 'subscribed' : 'unsubscribed',
        if (!subscribed) 'unsubscribedAt': DateTime.now(),
        'updatedBy': uid,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
    await batch.commit();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = AdminFormat.of(context);
    final canEdit = ref
        .watch(adminSessionProvider)
        .value!
        .canWrite(AdminArea.newsletter);
    final docs = ref.watch(
      docsProvider(
        const DocsQuery('newsletter', orderBy: 'consentAt', descending: true),
      ),
    );
    return AdminPage(
      title: l.admNavNewsletter,
      subtitle: l.admNewsletterSubtitle,
      child: AsyncBody(
        value: docs,
        onRetry: () => ref.invalidate(docsProvider),
        builder: (all) {
          final rows = all
              .where(
                (d) => switch (_status) {
                  'subscribed' => d.str('status') != 'unsubscribed',
                  'unsubscribed' => d.str('status') == 'unsubscribed',
                  _ => true,
                },
              )
              .toList();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              StatGrid(
                children: [
                  StatTile(
                    label: l.admSubscribers,
                    value: f.number(
                      all
                          .where((d) => d.str('status') != 'unsubscribed')
                          .length,
                    ),
                    icon: Icons.mark_email_read_outlined,
                  ),
                  StatTile(
                    label: l.admUnsubscribed,
                    value: f.number(
                      all
                          .where((d) => d.str('status') == 'unsubscribed')
                          .length,
                    ),
                    icon: Icons.unsubscribe_outlined,
                  ),
                  StatTile(
                    label: l.admNewLast30,
                    value: f.number(
                      all
                          .where(
                            (d) => (asDate(d['consentAt']) ?? DateTime(2000))
                                .isAfter(
                                  DateTime.now().subtract(
                                    const Duration(days: 30),
                                  ),
                                ),
                          )
                          .length,
                    ),
                    icon: Icons.trending_up_rounded,
                  ),
                ],
              ),
              gapSection,
              AdminTable<AdminDoc>(
                rows: rows,
                rowKey: (d) => d.id,
                searchText: (d) => d.id,
                exportName: 'onepress-newsletter',
                emptyTitle: l.admNoSubscribers,
                emptyMessage: l.admNoSubscribersHelp,
                filters: [
                  FilterDropdown<String>(
                    label: l.admStatus,
                    value: _status,
                    options: [
                      ('subscribed', l.admSubscribed),
                      ('unsubscribed', l.admUnsubscribed),
                    ],
                    onChanged: (v) => setState(() => _status = v),
                  ),
                ],
                bulkActions: canEdit
                    ? (sel, clear) => [
                        OPButton(
                          label: l.admUnsubscribe,
                          compact: true,
                          variant: OPButtonVariant.secondary,
                          onPressed: () async {
                            if (await runWithToast(
                              context,
                              () => _set(sel, false),
                              success: l.admSaved,
                            )) {
                              clear();
                            }
                          },
                        ),
                        OPButton(
                          label: l.admDelete,
                          compact: true,
                          variant: OPButtonVariant.ghost,
                          onPressed: () async {
                            if (!await confirmAction(
                              context,
                              title: l.admDeleteSubscribersTitle(sel.length),
                              message: l.admDeleteSubscribersMessage,
                            )) {
                              return;
                            }
                            if (!context.mounted) return;
                            final ok = await runWithToast(context, () async {
                              for (final d in sel) {
                                await deleteDoc(ref, 'newsletter/${d.id}');
                              }
                            }, success: l.admDeleted);
                            if (ok) clear();
                          },
                        ),
                      ]
                    : null,
                columns: [
                  AdminColumn(
                    id: 'email',
                    label: l.admEmail,
                    flex: 3,
                    sort: (d) => d.id,
                    cell: (d) => Text(d.id, textDirection: TextDirection.ltr),
                  ),
                  AdminColumn(
                    id: 'lang',
                    label: l.admLanguage,
                    sort: (d) => d.str('lang'),
                    cell: (d) => Text(d.str('lang').toUpperCase()),
                  ),
                  AdminColumn(
                    id: 'consent',
                    label: l.admConsentDate,
                    flex: 2,
                    sort: (d) =>
                        asDate(d['consentAt'])?.millisecondsSinceEpoch ?? 0,
                    csv: (d) => asDate(d['consentAt'])?.toIso8601String() ?? '',
                    cell: (d) => Text(
                      asDate(d['consentAt']) == null
                          ? '—'
                          : f.dateTime(asDate(d['consentAt'])!),
                    ),
                  ),
                  AdminColumn(
                    id: 'source',
                    label: l.admSource,
                    visible: false,
                    cell: (d) => Text(d.str('source')),
                  ),
                  AdminColumn(
                    id: 'status',
                    label: l.admStatus,
                    csv: (d) => d.str('status') == 'unsubscribed'
                        ? 'unsubscribed'
                        : 'subscribed',
                    cell: (d) => d.str('status') == 'unsubscribed'
                        ? StatusPill(l.admUnsubscribed, tone: Tone.neutral)
                        : StatusPill(l.admSubscribed, tone: Tone.good),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
