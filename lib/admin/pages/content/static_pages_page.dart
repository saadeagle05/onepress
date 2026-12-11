import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/l10n.dart';
import '../../core/roles.dart';
import '../../ui/crud.dart';
import '../../ui/table.dart';
import '../../ui/widgets.dart';

/// The shop's fixed pages. Each document `pages/{slug}` replaces the
/// built-in text of that page when it's published.
const staticPages = [
  'about',
  'contact',
  'privacy',
  'terms',
  'affiliate-disclosure',
  'faq',
];

String pageLabel(AppLocalizations l, String slug) => switch (slug) {
  'about' => l.navAbout,
  'contact' => l.navContact,
  'privacy' => l.navPrivacyPolicy,
  'terms' => l.navTermsOfUse,
  'affiliate-disclosure' => l.navAffiliateDisclosure,
  'faq' => l.admFaq,
  _ => slug,
};

class StaticPagesPage extends ConsumerWidget {
  const StaticPagesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return CrudPage(
      title: l.admNavPages,
      subtitle: l.admPagesSubtitle,
      collection: 'pages',
      area: AdminArea.content,
      itemName: (l) => l.admPage,
      defaults: const {'published': false},
      searchText: (d) => '${d.id} ${d.str('title.en')}',
      idFor: (d) => '${d['slug'] ?? ''}',
      validate: (l, d) =>
          staticPages.contains(d['slug']) ? null : l.admPickPage,
      columns: [
        AdminColumn(
          id: 'page',
          label: l.admPage,
          flex: 3,
          sort: (d) => d.id,
          cell: (d) => Text(pageLabel(l, d.id)),
        ),
        AdminColumn(
          id: 'status',
          label: l.admStatus,
          sort: (d) => d.flag('published') ? 1 : 0,
          cell: (d) => StatusPill(
            d.flag('published') ? l.admPublished : l.admDraft,
            tone: d.flag('published') ? Tone.good : Tone.neutral,
          ),
        ),
        AdminColumn(
          id: 'langs',
          label: l.admLanguages,
          flex: 2,
          cell: (d) {
            final body = i18nOf(d['body']);
            final missing = adminLanguages
                .where((x) => (body[x.code] ?? '').trim().isEmpty)
                .map(languageShort)
                .toList();
            return missing.isEmpty
                ? StatusPill(l.admAllLanguages, tone: Tone.good)
                : StatusPill(
                    l.admMissingLangs(missing.join(', ')),
                    tone: Tone.warning,
                  );
          },
        ),
      ],
      fields: (context, d, set, canEdit) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SelectField<String>(
            label: l.admPage,
            value: d['slug'] as String?,
            options: [for (final s in staticPages) (s, pageLabel(l, s))],
            onChanged: canEdit && d['createdAt'] == null
                ? (v) => set('slug', v)
                : null,
          ),
          gapField,
          I18nField(
            label: l.admTitle,
            value: i18nOf(d['title']),
            enabled: canEdit,
            onChanged: (v) => set('title', v),
          ),
          gapField,
          I18nField(
            label: l.admPageText,
            multiline: true,
            value: i18nOf(d['body']),
            enabled: canEdit,
            onChanged: (v) => set('body', v),
          ),
          const SizedBox(height: 4),
          Text(l.admPageTextHelp, style: Theme.of(context).textTheme.bodySmall),
          ToggleField(
            label: l.admPublishedOnSite,
            help: l.admPublishedOnSiteHelp,
            value: d['published'] == true,
            onChanged: canEdit ? (v) => set('published', v) : null,
          ),
        ],
      ),
    );
  }
}
