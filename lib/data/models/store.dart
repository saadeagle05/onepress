import '../../app/market.dart';

/// The stores OnePress shows. Amazon, Trendyol and Shein use each store's
/// site for Turkey; AliExpress is for the East Africa shop (see [Market]).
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
  ),

  /// AliExpress. In the East Africa shop: products that ship to the
  /// shopper's country, in US dollars. In the Türkiye shop: products that
  /// ship to Türkiye, in lira. Each product carries its own affiliate link
  /// (`prices.aliexpress.url`) and its price's currency; a price in another
  /// currency than the shop's is not shown (ProductDocument.decode).
  aliexpress(
    key: 'aliexpress',
    label: 'AliExpress',
    searchUrl: 'https://www.aliexpress.com/w/wholesale-',
    affiliateSuffix: '.html',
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

  /// The stores this build's shoppers see, in order. Products only sold at
  /// other stores are not shown.
  static const List<Store> shown = currentMarket == Market.eastAfrica
      ? [aliexpress]
      : [amazonTr, trendyol, shein, aliexpress];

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
