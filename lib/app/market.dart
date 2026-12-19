/// Which shoppers this build of OnePress is for. Chosen when building:
///
///   flutter build web                            Türkiye (the default)
///   flutter build web --dart-define=MARKET=eastAfrica
///
/// - **Türkiye**: Amazon.com.tr, Trendyol and Shein Turkey, in Turkish lira.
/// - **East Africa**: AliExpress products that ship to Kenya, imported by
///   the `importAliexpressDaily` function, in US dollars.
///
/// It decides the stores shoppers see ([Store.shown]) and the currency
/// ([AppCurrency]). Products of the other market's stores are not shown.
enum Market { turkey, eastAfrica }

const _marketName = String.fromEnvironment('MARKET', defaultValue: 'turkey');

/// This build's market.
const Market currentMarket = _marketName == 'eastAfrica'
    ? Market.eastAfrica
    : Market.turkey;

/// Where an East Africa shopper lives, picked on their first visit and
/// changed with the header's country button. Products are shown only if
/// they ship there ([shipTo] is matched against each product's `shipsTo`,
/// written by the AliExpress import).
///
/// Somaliland has its own entry for shoppers, but AliExpress lists it under
/// Somalia, so both use the same delivery code.
enum ShopCountry {
  kenya('KE'),
  djibouti('DJ'),
  somalia('SO'),
  somaliland('SO'),
  ethiopia('ET');

  const ShopCountry(this.shipTo);

  /// The AliExpress delivery country code.
  final String shipTo;
}
