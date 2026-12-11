import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../app/tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../ui/components/components.dart';
import '../../core/admin_data.dart';
import '../../core/format.dart';
import '../../core/l10n_table.g.dart';
import '../../core/roles.dart';
import '../../ui/crud.dart';
import '../../ui/doc_editor.dart';
import '../../ui/product_picker.dart';
import '../../ui/widgets.dart';

/// The home page's sections, in the order they can be arranged.
const homeSections = [
  'banners',
  'featured',
  'coupons',
  'trending',
  'collections',
  'forYou',
];

/// The hero's texts are the shop's own texts (shown in five languages);
/// saving here overrides them for everyone.
const heroKeys = [
  'homeHeroEyebrow',
  'homeHeroTitle',
  'homeHeroBody',
  'homeMobileHeroTitle',
];

String sectionLabel(AppLocalizations l, String s) => switch (s) {
  'banners' => l.admSectionBanners,
  'featured' => l.admSectionFeatured,
  'coupons' => l.admSectionCoupons,
  'trending' => l.admSectionTrending,
  'collections' => l.admNavCollections,
  'forYou' => l.admSectionForYou,
  _ => s,
};

/// Home page editor (`content/home`): hero texts, banners with dates, the
/// outfit on the model, featured products and the order of the sections.
class HomeEditorPage extends ConsumerWidget {
  const HomeEditorPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return DocEditorPage(
      title: l.admNavHome,
      subtitle: l.admHomeSubtitle,
      path: 'content/home',
      area: AdminArea.content,
      beforeSave: (ref, data) async {
        final hero = (data['hero'] as Map?) ?? const {};
        for (final lang in const ['en', 'tr', 'fa', 'ps', 'ar']) {
          final strings = <String, String>{
            for (final k in heroKeys)
              if (hero[k] is Map) k: '${(hero[k] as Map)[lang] ?? ''}',
          };
          if (strings.isNotEmpty) {
            await saveDoc(ref, 'translations/$lang', {'strings': strings});
          }
        }
        return data;
      },
      fields: (context, d, set, canEdit) {
        final order = [
          ...((d['sections'] as List?)?.cast<String>() ?? const <String>[])
              .where(homeSections.contains),
          ...homeSections.where(
            (s) => !((d['sections'] as List?) ?? const []).contains(s),
          ),
        ];
        final hidden = ((d['hiddenSections'] as List?) ?? const ['collections'])
            .cast<String>();
        final banners = ((d['banners'] as List?) ?? const [])
            .map((b) => Map<String, dynamic>.from(b as Map))
            .toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AdminCard(
              title: l.admHeroTexts,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final k in heroKeys) ...[
                    I18nField(
                      label: switch (k) {
                        'homeHeroEyebrow' => l.admHeroEyebrow,
                        'homeHeroTitle' => l.admHeroTitle,
                        'homeHeroBody' => l.admHeroBody,
                        _ => l.admHeroMobileTitle,
                      },
                      multiline: k == 'homeHeroBody',
                      enabled: canEdit,
                      value: (d['hero'] is Map && (d['hero'] as Map)[k] is Map)
                          ? i18nOf((d['hero'] as Map)[k])
                          : Map<String, String>.from(l10nTable[k] ?? const {}),
                      onChanged: (v) => set('hero.$k', v),
                    ),
                    gapField,
                  ],
                ],
              ),
            ),
            gapSection,
            AdminCard(
              title: l.admBanners,
              trailing: canEdit
                  ? OPButton(
                      label: l.admAddBanner,
                      icon: OPIcons.add,
                      compact: true,
                      variant: OPButtonVariant.secondary,
                      onPressed: () => set('banners', [
                        ...banners,
                        {'active': true},
                      ]),
                    )
                  : null,
              child: banners.isEmpty
                  ? Text(
                      l.admNoBanners,
                      style: context.text.bodySmall!.copyWith(
                        color: context.op.muted,
                      ),
                    )
                  : Column(
                      children: [
                        for (var i = 0; i < banners.length; i++)
                          Container(
                            margin: const EdgeInsets.only(bottom: OPSpace.md),
                            padding: const EdgeInsets.all(OPSpace.md),
                            decoration: BoxDecoration(
                              border: Border.all(color: context.op.border),
                              borderRadius: OPRadius.mediumAll,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '${l.admBanner} ${i + 1}',
                                        style: context.text.titleSmall,
                                      ),
                                    ),
                                    if (canEdit)
                                      OPIconButton(
                                        icon: OPIcons.clear,
                                        tooltip: l.admRemove,
                                        onPressed: () => set(
                                          'banners',
                                          [...banners]..removeAt(i),
                                        ),
                                      ),
                                  ],
                                ),
                                ImageField(
                                  label: l.admImage,
                                  folder: 'banners',
                                  value: '${banners[i]['image'] ?? ''}',
                                  enabled: canEdit,
                                  onChanged: (v) => set(
                                    'banners',
                                    [...banners]
                                      ..[i] = {...banners[i], 'image': v},
                                  ),
                                ),
                                gapField,
                                I18nField(
                                  label: l.admTitle,
                                  value: i18nOf(banners[i]['title']),
                                  enabled: canEdit,
                                  onChanged: (v) => set(
                                    'banners',
                                    [...banners]
                                      ..[i] = {...banners[i], 'title': v},
                                  ),
                                ),
                                gapField,
                                PlainField(
                                  label: l.admLink,
                                  ltr: true,
                                  hint: '/search?category=women',
                                  value: '${banners[i]['link'] ?? ''}',
                                  enabled: canEdit,
                                  onChanged: (v) => set(
                                    'banners',
                                    [...banners]
                                      ..[i] = {...banners[i], 'link': v.trim()},
                                  ),
                                ),
                                gapField,
                                FormColumns(
                                  children: [
                                    DateField(
                                      label: l.admStarts,
                                      value: asDate(banners[i]['start']),
                                      onChanged: (v) => set(
                                        'banners',
                                        [...banners]
                                          ..[i] = {...banners[i], 'start': v},
                                      ),
                                    ),
                                    DateField(
                                      label: l.admEnds,
                                      value: asDate(banners[i]['end']),
                                      onChanged: (v) => set(
                                        'banners',
                                        [...banners]
                                          ..[i] = {...banners[i], 'end': v},
                                      ),
                                    ),
                                  ],
                                ),
                                ToggleField(
                                  label: l.admShown,
                                  value: banners[i]['active'] != false,
                                  onChanged: canEdit
                                      ? (v) => set(
                                          'banners',
                                          [
                                            ...banners,
                                          ]..[i] = {...banners[i], 'active': v},
                                        )
                                      : null,
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
            ),
            gapSection,
            AdminCard(
              title: l.admDefaultOutfit,
              child: ProductPickerField(
                label: l.admDefaultOutfitHelpLabel,
                help: l.admDefaultOutfitHelp,
                max: 5,
                enabled: canEdit,
                ids: ((d['defaultOutfit'] as List?) ?? const []).cast<String>(),
                onChanged: (v) => set('defaultOutfit', v),
              ),
            ),
            gapSection,
            AdminCard(
              title: l.admSectionFeatured,
              child: ProductPickerField(
                label: l.admFeaturedProducts,
                help: l.admFeaturedProductsHelp,
                max: 24,
                enabled: canEdit,
                ids: ((d['featuredIds'] as List?) ?? const []).cast<String>(),
                onChanged: (v) => set('featuredIds', v),
              ),
            ),
            gapSection,
            AdminCard(
              title: l.admSectionOrder,
              child: ReorderableListView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                buildDefaultDragHandles: canEdit,
                onReorderItem: (from, to) => set(
                  'sections',
                  [...order]
                    ..insert(to, order[from])
                    ..removeAt(from < to ? from : from + 1),
                ),
                children: [
                  for (final s in order)
                    ToggleField(
                      key: ValueKey(s),
                      label: sectionLabel(l, s),
                      value: !hidden.contains(s),
                      onChanged: canEdit
                          ? (on) => set(
                              'hiddenSections',
                              on ? ([...hidden]..remove(s)) : [...hidden, s],
                            )
                          : null,
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
