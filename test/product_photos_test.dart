// A product's pictures: `images` from the backend (the admin's product
// editor and the AliExpress API import write them), or its one `imageUrl`.
import 'package:flutter_test/flutter_test.dart';
import 'package:onepress/app/currency.dart';
import 'package:onepress/services/product_document.dart';

Map<String, Object?> doc({Object? images, Object? imageUrl}) => {
  'name': 'Linen shirt',
  'brand': 'Mavi',
  'category': 'men',
  'subcategory': 'menShirts',
  'imageUrl': ?imageUrl,
  'images': ?images,
  // AliExpress is shown in both shops, priced in the shop's currency.
  'prices': {
    'aliexpress': {
      'price': 499.0,
      'currency': AppCurrency.code,
      'inStock': true,
    },
  },
};

void main() {
  test('several pictures: all of them, main one first', () {
    final p = ProductDocument.decode(
      'p1',
      doc(
        imageUrl: 'https://img.example/a.jpg',
        images: [
          'https://img.example/a.jpg',
          'https://img.example/b.jpg',
          'not a link',
          42,
          'https://img.example/c.jpg',
        ],
      ),
    )!;
    expect(p.photos, [
      'https://img.example/a.jpg',
      'https://img.example/b.jpg',
      'https://img.example/c.jpg',
    ]);
  });

  test('one picture: just that one', () {
    final p = ProductDocument.decode(
      'p1',
      doc(imageUrl: 'https://img.example/a.jpg'),
    )!;
    expect(p.photos, ['https://img.example/a.jpg']);
    expect(
      ProductDocument.decode(
        'p1',
        doc(imageUrl: 'https://img.example/a.jpg', images: <Object>[]),
      )!.photos,
      ['https://img.example/a.jpg'],
    );
  });

  test('no web picture: none', () {
    expect(ProductDocument.decode('p1', doc())!.photos, isEmpty);
    expect(
      ProductDocument.decode('p1', doc(imageUrl: 'assets/x.webp'))!.photos,
      isEmpty,
    );
  });
}
