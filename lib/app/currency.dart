/// The shop's currency: the one place that decides what money looks like.
///
/// OnePress shows Turkish stores (Amazon.com.tr, Trendyol, Shein Turkey), so
/// every price is in Turkish lira, written the Turkish way: `₺1.234,50`.
/// [OPFormat.price] in tokens.dart reads these values; no screen writes a
/// currency symbol or separator itself.
abstract final class AppCurrency {
  /// ISO 4217 code.
  static const code = 'TRY';

  /// Written before the amount, with no space: `₺1.234,50`.
  static const symbol = '₺';

  /// Groups thousands: `1.234`.
  static const thousandsSeparator = '.';

  /// Separates kuruş: `1.234,50`.
  static const decimalSeparator = ',';
}
