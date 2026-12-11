import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/l10n.dart';
import '../../../ui/components/components.dart';
import '../../core/admin_session.dart';
import '../../core/files.dart';
import '../../core/roles.dart';
import '../../ui/crud.dart';
import '../../ui/doc_editor.dart';
import '../../ui/widgets.dart';
import 'static_pages_page.dart';

/// Site title and description per language, the picture shown when a link
/// is shared, and a sitemap built from the catalogue (`content/seo`).
class SeoPage extends ConsumerWidget {
  const SeoPage({super.key});

  Future<void> _sitemap(WidgetRef ref, String base) async {
    final db = ref.read(firestoreProvider);
    final root = base.endsWith('/') ? base.substring(0, base.length - 1) : base;
    final products = await db.collection('products').get();
    final campaigns = await db
        .collection('campaigns')
        .where('active', isEqualTo: true)
        .get();
    final urls = <String>[
      '$root/',
      '$root/search',
      '$root/outfit',
      for (final p in staticPages) '$root/$p',
      for (final d in products.docs)
        '$root/product/${Uri.encodeComponent(d.id)}',
      for (final d in campaigns.docs) '$root/c/${Uri.encodeComponent(d.id)}',
    ];
    final xml = StringBuffer(
      '<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n',
    );
    for (final u in urls) {
      xml.writeln('  <url><loc>${u.replaceAll('&', '&amp;')}</loc></url>');
    }
    xml.writeln('</urlset>');
    await downloadBytes(
      'sitemap.xml',
      Uint8List.fromList(utf8.encode(xml.toString())),
      'application/xml',
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return DocEditorPage(
      title: l.admNavSeo,
      subtitle: l.admSeoSubtitle,
      path: 'content/seo',
      area: AdminArea.content,
      fields: (context, d, set, canEdit) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AdminCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                I18nField(
                  label: l.admSiteTitle,
                  maxLength: 70,
                  value: i18nOf(d['title']),
                  enabled: canEdit,
                  onChanged: (v) => set('title', v),
                ),
                gapField,
                I18nField(
                  label: l.admSiteDescription,
                  maxLength: 160,
                  multiline: true,
                  value: i18nOf(d['description']),
                  enabled: canEdit,
                  onChanged: (v) => set('description', v),
                ),
                gapField,
                ImageField(
                  label: l.admShareImage,
                  help: l.admShareImageHelp,
                  folder: 'seo',
                  value: '${d['shareImage'] ?? ''}',
                  enabled: canEdit,
                  onChanged: (v) => set('shareImage', v),
                ),
                gapField,
                PlainField(
                  label: l.admSiteAddress,
                  ltr: true,
                  hint: 'https://onepress.com.tr',
                  value: '${d['baseUrl'] ?? ''}',
                  enabled: canEdit,
                  onChanged: (v) => set('baseUrl', v.trim()),
                ),
              ],
            ),
          ),
          gapSection,
          AdminCard(
            title: l.admSitemap,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l.admSitemapHelp),
                gapField,
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: OPButton(
                    label: l.admDownloadSitemap,
                    icon: Icons.download_rounded,
                    variant: OPButtonVariant.secondary,
                    compact: true,
                    onPressed: '${d['baseUrl'] ?? ''}'.startsWith('http')
                        ? () => runWithToast(
                            context,
                            () => _sitemap(ref, '${d['baseUrl']}'),
                            success: l.admDownloaded,
                          )
                        : null,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
