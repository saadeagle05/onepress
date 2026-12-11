import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../l10n/l10n.dart';
import '../../core/roles.dart';
import '../../ui/doc_editor.dart';
import '../../ui/widgets.dart';

/// Message kinds the shop can send, each with its own five-language text.
const notificationKinds = [
  'priceDrop',
  'backInStock',
  'newsletterWelcome',
  'weeklyDeals',
];

String notificationLabel(AppLocalizations l, String k) => switch (k) {
  'priceDrop' => l.admNotePriceDrop,
  'backInStock' => l.admNoteBackInStock,
  'newsletterWelcome' => l.admNoteWelcome,
  _ => l.admNoteWeekly,
};

/// Settings and templates for push and email messages (`content/notifications`).
/// Placeholders: {product}, {price}, {oldPrice}, {store}, {link}.
class NotificationsPage extends ConsumerWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return DocEditorPage(
      title: l.admNavNotifications,
      subtitle: l.admNotificationsSubtitle,
      path: 'content/notifications',
      area: AdminArea.marketing,
      fields: (context, d, set, canEdit) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AdminCard(
            title: l.admSendingRules,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ToggleField(
                  label: l.admPushOn,
                  value: d['pushEnabled'] == true,
                  onChanged: canEdit ? (v) => set('pushEnabled', v) : null,
                ),
                ToggleField(
                  label: l.admEmailOn,
                  help: l.admEmailOnHelp,
                  value: d['emailEnabled'] == true,
                  onChanged: canEdit ? (v) => set('emailEnabled', v) : null,
                ),
                gapField,
                FormColumns(
                  children: [
                    PlainField(
                      label: l.admMinDropPercent,
                      number: true,
                      value: '${d['minDropPercent'] ?? 10}',
                      enabled: canEdit,
                      onChanged: (v) =>
                          set('minDropPercent', num.tryParse(v) ?? 10),
                    ),
                    PlainField(
                      label: l.admMaxPerDay,
                      number: true,
                      value: '${d['maxPerDay'] ?? 2}',
                      enabled: canEdit,
                      onChanged: (v) => set('maxPerDay', num.tryParse(v) ?? 2),
                    ),
                  ],
                ),
              ],
            ),
          ),
          gapSection,
          for (final k in notificationKinds) ...[
            AdminCard(
              title: notificationLabel(l, k),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ToggleField(
                    label: l.admShown,
                    value:
                        (d['templates'] is Map &&
                            (d['templates'] as Map)[k] is Map)
                        ? ((d['templates'] as Map)[k] as Map)['enabled'] !=
                              false
                        : true,
                    onChanged: canEdit
                        ? (v) => set('templates.$k.enabled', v)
                        : null,
                  ),
                  I18nField(
                    label: l.admMessageTitle,
                    maxLength: 65,
                    value: i18nOf(_t(d, k, 'title')),
                    enabled: canEdit,
                    onChanged: (v) => set('templates.$k.title', v),
                  ),
                  gapField,
                  I18nField(
                    label: l.admMessageBody,
                    multiline: true,
                    value: i18nOf(_t(d, k, 'body')),
                    enabled: canEdit,
                    onChanged: (v) => set('templates.$k.body', v),
                  ),
                ],
              ),
            ),
            gapSection,
          ],
          Text(
            '${l.admTemplatePlaceholders} {product} {price} {oldPrice} {store} {link}',
            style: context.text.bodySmall,
          ),
          gapField,
          Text(
            l.admNotificationsNotSent,
            style: context.text.bodySmall!.copyWith(color: context.op.muted),
          ),
        ],
      ),
    );
  }

  static Object? _t(Map<String, dynamic> d, String kind, String field) {
    final t = d['templates'];
    if (t is! Map || t[kind] is! Map) return null;
    return (t[kind] as Map)[field];
  }
}
