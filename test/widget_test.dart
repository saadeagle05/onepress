import 'package:flutter_test/flutter_test.dart';
import 'package:onepress/app/router.dart';
import 'package:onepress/app/tokens.dart';

void main() {
  group('OPFormat.price', () {
    test('whole amounts have no decimals', () {
      expect(OPFormat.plainPrice(129), '₺129');
      expect(OPFormat.plainPrice(1249), '₺1.249');
    });

    test('fractional amounts have two decimals', () {
      expect(OPFormat.plainPrice(89.5), '₺89,50');
      expect(OPFormat.plainPrice(1234567.891), '₺1.234.567,89');
      // The review's example: Turkish separators.
      expect(OPFormat.plainPrice(1234.5), '₺1.234,50');
    });

    test('prices are a left-to-right island, so ₺ stays before the '
        'number inside Arabic sentences', () {
      expect(OPFormat.price(1234.5), '\u2066₺1.234,50\u2069');
    });
  });

  group('Routes', () {
    test('build locations with parameters', () {
      expect(Routes.product('p01'), '/product/p01');
      expect(Routes.searchFor(' linen shirt '), '/search?q=linen+shirt');
      expect(Routes.compareIds(['p01', 'p02']), '/compare?ids=p01%2Cp02');
      expect(Routes.searchFor(''), '/search');
    });
  });
}
