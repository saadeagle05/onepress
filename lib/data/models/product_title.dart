import 'product.dart';

/// Shorter product names for tight spaces.
extension ProductShortTitle on Product {
  static final _forWhom = RegExp(r"^(Women's|Men's|Unisex)\s+");

  /// The title without its "Women's " / "Men's " / "Unisex " prefix, so the
  /// part that says what it is stays visible when space is short:
  /// "Women's Black Tailored Blazer" → "Black Tailored Blazer".
  String get shortTitle {
    final short = title.replaceFirst(_forWhom, '');
    return short.isEmpty ? title : short;
  }
}
