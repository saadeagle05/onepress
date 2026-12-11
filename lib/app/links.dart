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

/// [url] with the built-in tracking suffix swapped for [code] (Admin →
/// Stores). Links without the built-in suffix are left as they are.
String withTrackingCode(String url, String builtIn, String? code) {
  if (code == null || code == builtIn || !url.endsWith(builtIn)) return url;
  return url.substring(0, url.length - builtIn.length) + code;
}
