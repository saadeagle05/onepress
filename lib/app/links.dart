import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/auth.dart';
import '../data/models/product.dart';
import '../data/site_content.dart';
import '../ui/components/feedback.dart';
import '../ui/components/op_icons.dart';

/// Opens a store's affiliate link in a new tab (web) or the browser / store
/// app (mobile). Shows a toast if it can't be opened.
///
/// Counts the click for the admin dashboard ([product], [source]: product,
/// outfit or compare; no personal data for guests) and uses the tracking
/// code set in Admin → Stores instead of the built-in one.
Future<void> openStoreLink(
  BuildContext context,
  StoreOffer offer, {
  Product? product,
  String source = 'product',
}) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final settings = container.read(publicSettingsProvider).value ?? const {};
  final url = withTrackingCode(
    offer.url,
    offer.store.affiliateSuffix,
    trackingCodeFor(settings, offer.store.key),
  );
  if (product != null) {
    final user = container.read(authProvider);
    container
        .read(analyticsProvider)
        .click(
          productId: product.id,
          store: offer.store.key,
          category: product.category.name,
          source: source,
          uid: user?.uid,
        );
  }
  var opened = false;
  try {
    opened = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
      webOnlyWindowName: '_blank',
    );
  } catch (_) {
    opened = false;
  }
  if (!opened && context.mounted) {
    showOPToast(
      context,
      'Couldn’t open ${offer.store.label}. Please try again.',
      icon: OPIcons.info,
    );
  }
}

/// OnePress's Amazon Associates Store ID for Amazon.com (the US programme).
/// Not a secret: it is part of every link. It earns nothing on Amazon's
/// other sites (Amazon.com.tr has its own programme).
const amazonUsStoreId = 'onepressapp-20';

/// The words to search Amazon.com with for a product called [title]: its
/// first few words, since a whole marketplace title finds nothing there.
String amazonQueryFor(String title) => title
    .replaceAll(RegExp(r"[^\p{L}\p{N}\s'’-]", unicode: true), ' ')
    .trim()
    .split(RegExp(r'\s+'))
    .take(6)
    .join(' ');

/// Amazon.com's search results for [query], credited to OnePress.
///
/// A plain link, with no price beside it: Amazon lets a site show its
/// prices only through Amazon's own links or its API (Associates Program
/// Policies).
String amazonUsSearchUrl(String query) => Uri.https('www.amazon.com', '/s', {
  'k': query.trim(),
  'tag': amazonUsStoreId,
}).toString();

/// Opens Amazon.com's results for [query] in a new tab (web) or the browser
/// (mobile). Shows a toast if it can't be opened.
Future<void> openAmazonUsSearch(BuildContext context, String query) async {
  var opened = false;
  try {
    opened = await launchUrl(
      Uri.parse(amazonUsSearchUrl(query)),
      mode: LaunchMode.externalApplication,
      webOnlyWindowName: '_blank',
    );
  } catch (_) {
    opened = false;
  }
  if (!opened && context.mounted) {
    showOPToast(
      context,
      'Couldn’t open Amazon.com. Please try again.',
      icon: OPIcons.info,
    );
  }
}

/// OnePress's AliExpress affiliate short key (AliExpress Portals → Tools →
/// Link Generator). Not a secret: it is the end of the public tracking link
/// https://s.click.aliexpress.com/e/_c3WatsFL.
const aliexpressShortKey = '_c3WatsFL';

/// AliExpress's search results for [query], credited to OnePress; its
/// home page when [query] is empty.
///
/// A plain link, with no price beside it: prices come only from the
/// AliExpress API, once OnePress has its keys.
String aliexpressSearchUrl(String query) {
  final words = query.trim();
  if (words.isEmpty) {
    return 'https://s.click.aliexpress.com/e/$aliexpressShortKey';
  }
  final target = Uri.https('www.aliexpress.com', '/wholesale', {
    'SearchText': words,
  });
  return Uri.https('s.click.aliexpress.com', '/deep_link.htm', {
    'aff_short_key': aliexpressShortKey,
    'dl_target_url': target.toString(),
  }).toString();
}

/// Opens AliExpress's results for [query] in a new tab (web) or the browser
/// (mobile). Shows a toast if it can't be opened.
Future<void> openAliexpressSearch(BuildContext context, String query) async {
  var opened = false;
  try {
    opened = await launchUrl(
      Uri.parse(aliexpressSearchUrl(query)),
      mode: LaunchMode.externalApplication,
      webOnlyWindowName: '_blank',
    );
  } catch (_) {
    opened = false;
  }
  if (!opened && context.mounted) {
    showOPToast(
      context,
      'Couldn’t open AliExpress. Please try again.',
      icon: OPIcons.info,
    );
  }
}

/// [url] with the built-in tracking suffix swapped for [code] (Admin →
/// Stores). Links without the built-in suffix are left as they are.
String withTrackingCode(String url, String builtIn, String? code) {
  if (code == null || code == builtIn || !url.endsWith(builtIn)) return url;
  return url.substring(0, url.length - builtIn.length) + code;
}
