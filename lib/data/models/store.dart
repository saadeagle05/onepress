/// The three stores OnePress searches, using each store's site for Turkey.
/// Every purchase happens on the store's own site through an affiliate link.
enum Store {
  amazonTr(
    key: 'amazon',
    label: 'Amazon.com.tr',
    searchUrl: 'https://www.amazon.com.tr/s?k=',
    affiliateSuffix: '&tag=onepress-21',
  ),
  trendyol(
    key: 'trendyol',
    label: 'Trendyol',
    searchUrl: 'https://www.trendyol.com/sr?q=',
    affiliateSuffix: '&utm_source=onepress',
  ),
  shein(
    key: 'shein',
    label: 'Shein',
    searchUrl: 'https://tr.shein.com/pdsearch/',
    affiliateSuffix: '/?ref=onepress',
  );

  const Store({
    required this.key,
    required this.label,
    required this.searchUrl,
    required this.affiliateSuffix,
  });

  /// The store's key in the database: `prices.amazon`, `lowestStore:
  /// "trendyol"`. Never change these once there is data.
  final String key;

  final String label;

  /// The store with database [key], if any.
  static Store? fromKey(Object? key) =>
      Store.values.where((s) => s.key == key).firstOrNull;

  /// Base search URL. Mock offers point to a store search for the product,
  /// since there are no real product pages yet.
  final String searchUrl;

  /// Placeholder affiliate tracking; replace with real partner IDs.
  final String affiliateSuffix;

  /// Affiliate link that searches this store for [query].
  String affiliateSearch(String query) =>
      '$searchUrl${Uri.encodeQueryComponent(query)}$affiliateSuffix';
}
