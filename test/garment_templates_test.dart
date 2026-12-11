import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:onepress/data/model_art.dart';
import 'package:onepress/data/models/garment.dart';
import 'package:onepress/data/models/outfit.dart';
import 'package:onepress/data/models/product.dart';
import 'package:onepress/data/models/store.dart';
import 'package:onepress/services/product_document.dart';
import 'package:onepress/ui/model/figure/figure.dart';

Product _piece(
  String id, {
  GarmentSpec? garment,
  GarmentSlot? layer,
  Gender gender = Gender.women,
  Subcategory sub = Subcategory.womenDresses,
}) => Product(
  id: id,
  title: id,
  brand: 'B',
  subcategory: sub,
  gender: gender,
  offers: const [StoreOffer(store: Store.shein, price: 100, url: 'u')],
  rating: 4,
  reviewCount: 1,
  art: const ProductArtSpec(ArtKind.tee, Color(0xFF000000)),
  description: '',
  garment: garment,
  layer: layer,
);

void main() {
  test('every template paints on both figures in every pattern', () {
    for (final figure in ModelFigure.values) {
      for (final type in GarmentType.values) {
        for (final pattern in GarmentPattern.values) {
          final rec = PictureRecorder();
          paintGarment(
            Canvas(rec),
            type,
            const Color(0xFF8A5A44),
            pattern: pattern,
            figure: figure,
          );
          rec.endRecording().dispose();
        }
        expect(garmentBounds(type, figure).isEmpty, isFalse, reason: '$type');
      }
    }
  });

  test('every template has a layer, and only dresses replace the bottoms', () {
    for (final t in GarmentType.values) {
      expect(t.fullLength, t.name.endsWith('Dress') || t == GarmentType.robe);
    }
    expect(GarmentType.blazer.slot, GarmentSlot.outerwear);
    expect(GarmentType.cap.slot, GarmentSlot.accessory);
  });

  test('old style and layer names still read', () {
    expect(GarmentType.parse('tee'), GarmentType.tshirt);
    expect(GarmentType.parse('knit'), GarmentType.sweater);
    expect(GarmentType.parse('dress'), GarmentType.midiDress);
    expect(GarmentType.parse('skirt'), GarmentType.midiSkirt);
    expect(GarmentType.parse('wideLegJeans'), GarmentType.wideLegJeans);
    expect(GarmentType.parse('cape'), isNull);
    expect(GarmentSlot.parse('jacket'), GarmentSlot.outerwear);
    expect(GarmentPattern.parse('nope'), GarmentPattern.plain);
  });

  group('product documents', () {
    Map<String, Object?> doc(Map<String, Object?> extra) => {
      'name': 'Dress',
      'subcategory': 'womenDresses',
      'prices': {
        'shein': {'price': 10, 'url': 'https://shein.com/x'},
      },
      ...extra,
    };

    test('read garmentType, colorHex, pattern and layer', () {
      final p = ProductDocument.decode(
        'x',
        doc({
          'garmentType': 'shirtDress',
          'colorHex': '#2E3B53',
          'pattern': 'check',
          'layer': 'top',
        }),
      )!;
      expect(p.garmentType, GarmentType.shirtDress);
      expect(p.garment!.colour.color, const Color(0xFF2E3B53));
      expect(p.pattern, GarmentPattern.check);
      expect(p.modelSlot, GarmentSlot.top);
    });

    test('read the old garment map', () {
      final p = ProductDocument.decode(
        'x',
        doc({
          'garment': {
            'style': 'knit',
            'colour': {'name': 'Sage', 'hex': '#9AA58B'},
          },
          'layer': 'jacket',
        }),
      )!;
      expect(p.garmentType, GarmentType.sweater);
      expect(p.garment!.colour.name, 'Sage');
      expect(p.layer, GarmentSlot.outerwear);
    });

    test('write the new fields and read them back', () {
      final p = _piece(
        'w',
        garment: const GarmentSpec(
          GarmentType.wideLegJeans,
          Fabric.denim,
          GarmentPattern.denim,
        ),
      );
      final data = ProductDocument.encode(p, now: DateTime(2026));
      expect(data['garmentType'], 'wideLegJeans');
      expect(data['colorHex'], '#5E7491');
      expect(data['pattern'], 'denim');
      final back = ProductDocument.decode('w', data)!;
      expect(back.garment, p.garment);
    });
  });

  group('wearing', () {
    const art = ModelArt.none;

    test('a piece without a template is worn but not drawn', () {
      final bag = _piece('bag', sub: Subcategory.womenHandbags);
      expect(bag.modelSlot, GarmentSlot.accessory);
      expect(art.offers(ModelFigure.woman, bag), isTrue);
      final look = Outfit.empty.wear(bag);
      expect(
        art.notShown(
          outfit: look,
          figure: ModelFigure.woman,
          tone: SkinTone.medium,
          styling: ModelStyling.standard,
        ),
        [bag],
      );
    });

    test('a cap is not drawn over a hijab', () {
      final cap = _piece(
        'cap',
        gender: Gender.unisex,
        garment: const GarmentSpec(GarmentType.cap, Fabric.navy),
      );
      final look = Outfit.empty.wear(cap);
      List<Product> hidden(bool hijab) => art.notShown(
        outfit: look,
        figure: ModelFigure.woman,
        tone: SkinTone.medium,
        styling: ModelStyling(hijab: hijab),
      );
      expect(hidden(false), isEmpty);
      expect(hidden(true), [cap]);
    });

    test('she wears anything; he wears men\'s and unisex', () {
      final hers = _piece(
        'h',
        garment: const GarmentSpec(GarmentType.miniDress, Fabric.black),
      );
      final his = _piece(
        'm',
        gender: Gender.men,
        sub: Subcategory.menShirts,
        garment: const GarmentSpec(GarmentType.shirt, Fabric.white),
      );
      expect(hers.wearableBy(ModelFigure.woman), isTrue);
      expect(hers.wearableBy(ModelFigure.man), isFalse);
      expect(his.wearableBy(ModelFigure.woman), isTrue);
      expect(his.wearableBy(ModelFigure.man), isTrue);
    });

    test('a dress replaces the top and the bottoms', () {
      final tee = _piece('t',
          garment: const GarmentSpec(GarmentType.tshirt, Fabric.white));
      final jeans = _piece('j',
          garment: const GarmentSpec(GarmentType.straightJeans, Fabric.denim));
      final dress = _piece('d',
          garment: const GarmentSpec(GarmentType.maxiDress, Fabric.sage));
      final look = Outfit.empty.wear(tee).wear(jeans).wear(dress);
      expect(look.top, dress);
      expect(look.bottom, isNull);
      expect(look.wear(jeans).top, isNull);
    });
  });
}
