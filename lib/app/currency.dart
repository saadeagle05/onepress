import 'market.dart';

/// The shop's currency: the one place that decides what money looks like.
///
/// It follows the build's [Market]: Turkish stores price in Turkish lira,
/// written the Turkish way (`₺1.234,50`); the East Africa shop prices in
/// US dollars (`$1,234.50`), as AliExpress is asked for them.
/// [OPFormat.price] in tokens.dart reads these values; no screen writes a
/// currency symbol or separator itself.
abstract final class AppCurrency {
  static const _usd = currentMarket == Market.eastAfrica;

  /// ISO 4217 code.
  static const code = _usd ? 'USD' : 'TRY';

  /// Written before the amount, with no space: `₺1.234,50`, `$1,234.50`.
  static const symbol = _usd ? r'$' : '₺';

  /// Groups thousands: `1.234` or `1,234`.
  static const thousandsSeparator = _usd ? ',' : '.';

  /// Separates the cents: `1.234,50` or `1,234.50`.
  static const decimalSeparator = _usd ? '.' : ',';
}
