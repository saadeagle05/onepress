import 'package:flutter_test/flutter_test.dart';

import 'support/mock/mock_catalog.dart';

import 'package:onepress/data/models/garment.dart';
import 'package:onepress/data/models/outfit.dart';
import 'package:onepress/data/models/product.dart';

void main() {
  final products = MockCatalog.products;
  final byId = {for (final p in products) p.id: p};

  test('156 products with unique ids', () {
    expect(products, hasLength(156));
    expect(byId, hasLength(156));
  });

  // Groups that only hold imported products (AliExpress exports): the sample
  // catalogue has none for them.
  const importOnly = {
    Subcategory.womenClothing,
    Subcategory.womenAccessories,
    Subcategory.menCoats,
    Subcategory.menClothing,
    Subcategory.techGadgets,
    Subcategory.homeOutdoor,
  };
  final sampled = Subcategory.values.where((s) => !importOnly.contains(s));

  test('every section has its subcategories, with 6 products in each', () {
    expect(ProductCategory.values.map((c) => c.label), [
      'Women',
      'Men',
      'Tech',
      'Home',
    ]);
    for (final sub in sampled) {
      expect(
        products.where((p) => p.subcategory == sub),
        hasLength(6),
        reason: '${sub.section.label} › ${sub.label}',
      );
    }
    expect(
      ProductCategory.women.subcategories.map((s) => s.label),
      containsAllInOrder(['Dresses', 'Jeans', 'Activewear', 'Swimwear']),
    );
    expect(
      ProductCategory.men.subcategories.map((s) => s.label),
      containsAllInOrder(['Jeans', 'Shirts & Tees', 'Overshirts', 'Watches']),
    );
  });

  test(
    'gender matches the section or is unisex, so Women and Men never mix',
    () {
      for (final p in products) {
        expect(
          p.gender,
          anyOf(Gender.forSection(p.section), Gender.unisex),
          reason: p.title,
        );
        expect(p.category, p.subcategory.section, reason: p.title);
      }
      expect(
        products.where((p) => p.section == ProductCategory.women),
        everyElement(predicate<Product>((p) => p.gender != Gender.men)),
      );
      expect(
        products.where((p) => p.section == ProductCategory.men),
        everyElement(predicate<Product>((p) => p.gender != Gender.women)),
      );
    },
  );

  test('hoodies, plain tees and everyday sneakers are unisex', () {
    for (final id in ['p93', 'p172', 'p02', 'p09', 'p11', 'p73', 'p173']) {
      expect(byId[id]!.gender, Gender.unisex, reason: byId[id]!.title);
      expect(byId[id]!.title, startsWith('Unisex '));
    }
  });

  test('about a third of products show an old price', () {
    final onSale = products.where((p) => p.originalPrice != null).length;
    expect(onSale / products.length, inInclusiveRange(0.28, 0.4));
    for (final p in products) {
      expect(p.rating, inInclusiveRange(1, 5), reason: p.title);
      expect(p.reviewCount, greaterThan(0), reason: p.title);
      expect(p.price, greaterThan(0), reason: p.title);
    }
  });

  test('every subcategory has something trending', () {
    for (final sub in sampled) {
      expect(
        products.where((p) => p.subcategory == sub && p.trending),
        isNotEmpty,
        reason: sub.label,
      );
    }
  });

  test('wearable pieces, with plenty in every slot for her and for him', () {
    final pieces = products.where((p) => p.isGarment).toList();
    expect(pieces.length, greaterThanOrEqualTo(45));
    for (final figure in ModelFigure.values) {
      for (final slot in [
        GarmentSlot.top,
        GarmentSlot.bottom,
        GarmentSlot.shoes,
      ]) {
        expect(
          pieces.where((p) => p.wearableBy(figure) && p.modelSlot == slot),
          hasLength(greaterThanOrEqualTo(4)),
          reason: '${figure.label} ${slot.label}',
        );
      }
    }
  });

  test('clothing titles say who it is for', () {
    const untitled = {Subcategory.womenBeauty, Subcategory.menGrooming};
    for (final p in products.where(
      (p) =>
          (p.gender == Gender.women || p.gender == Gender.men) &&
          !untitled.contains(p.subcategory),
    )) {
      final prefix = p.gender == Gender.women ? "Women's " : "Men's ";
      expect(p.title.startsWith(prefix), isTrue, reason: p.title);
    }
  });

  test('the demo products use most garment templates, in every layer', () {
    final types = products
        .map((p) => p.garmentType)
        .whereType<GarmentType>()
        .toSet();
    expect(types.length, greaterThanOrEqualTo(28));
    for (final slot in GarmentSlot.values) {
      expect(types.where((t) => t.slot == slot), isNotEmpty, reason: slot.name);
    }
  });

  test('subcategory links round-trip through their slug', () {
    for (final sub in Subcategory.values) {
      expect(Subcategory.fromSlug(sub.section, sub.slug), sub);
    }
    expect(Subcategory.fromSlug(ProductCategory.men, 'dresses'), isNull);
  });

  test('cheapest offer wins across stores', () {
    final tee = byId['p02']!;
    expect(tee.onMultipleStores, isTrue);
    // AED 49 → \$13.34 → sample lira (the sample rate), ,99.
    expect(tee.price, 573.99);
    expect(tee.store.label, 'Shein');
  });

  test('5 collections that only reference real products', () {
    expect(MockCatalog.collections, hasLength(5));
    for (final c in MockCatalog.collections) {
      for (final id in c.productIds) {
        expect(byId.containsKey(id), isTrue, reason: '${c.title} → $id');
      }
    }
  });

  test('a dress or kaftan replaces the bottoms, and bottoms replace it', () {
    final shirt = byId['p93']!; // a hoodie: a top, not a jacket
    final trousers = byId['p51']!;
    final sneakers = byId['p09']!;
    final abaya = byId['p158']!;
    final dress = byId['p48']!;
    expect(abaya.garment!.fullLength, isTrue);
    expect(dress.garmentType, GarmentType.maxiDress);

    var look = Outfit.empty.wear(shirt).wear(trousers).wear(sneakers);
    look = look.wear(abaya);
    expect(look.top, abaya);
    expect(look.bottom, isNull);
    expect(look.shoes, sneakers);
    expect(look.isFullLength, isTrue);
    expect(look.total, abaya.price + sneakers.price);

    look = look.wear(dress); // one full-length piece swaps for another
    expect(look.pieces, [dress, sneakers]);

    look = look.wear(trousers); // bottoms take the dress off
    expect(look.top, isNull);
    expect(look.bottom, trousers);
    expect(look.isFullLength, isFalse);

    // A normal top keeps the bottoms.
    expect(look.wear(shirt).pieces, [shirt, trousers, sneakers]);
  });

  test('outfit wear, toggle, total and stores', () {
    final shirt = byId['p93']!;
    final tee = byId['p145']!;
    final trousers = byId['p51']!;

    var look = Outfit.empty.wear(shirt).wear(trousers);
    expect(look.pieces, [shirt, trousers]);
    expect(look.total, shirt.price + trousers.price);

    look = look.wear(tee); // replaces the shirt
    expect(look.top, tee);

    look = look.toggle(tee); // takes it off
    expect(look.top, isNull);
    expect(look.stores, {trousers.store});

    // A blazer goes over the top as a jacket, not instead of it.
    final blazer = byId['p120']!;
    look = look.wear(shirt).wear(blazer);
    expect(look.top, shirt);
    expect(look.outerwear, blazer);
    expect(look.pieces, [shirt, blazer, trousers]);
  });
}
