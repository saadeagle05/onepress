import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'support/mock/mock_catalog.dart';
import 'package:onepress/data/models/garment.dart';
import 'package:onepress/data/models/outfit.dart';
import 'package:onepress/data/models/product.dart';
import 'package:onepress/app/theme.dart';
import 'package:onepress/data/outfit_state.dart';
import 'package:onepress/features/outfit/outfit_sections.dart';
import 'package:flutter/material.dart'
    show MaterialApp, Scaffold, SingleChildScrollView;
import 'package:onepress/l10n/app_localizations.dart';
import 'package:onepress/ui/model/fashion_model.dart';
import 'package:onepress/data/model_art.dart';
import 'package:shared_preferences/shared_preferences.dart';

Product _first(Gender gender, GarmentSlot slot) =>
    MockCatalog.products.firstWhere(
      (p) => p.isGarment && p.gender == gender && p.garment!.slot == slot,
    );

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('pictures', artTests);
  group('layer fields', layerFieldTests);
  group('preview note', previewNoteTests);

  test('the woman can wear everything, the man only men\'s and unisex', () {
    final womens = _first(Gender.women, GarmentSlot.top);
    final mens = _first(Gender.men, GarmentSlot.top);
    expect(womens.wearableBy(ModelFigure.woman), isTrue);
    expect(mens.wearableBy(ModelFigure.woman), isTrue);
    expect(mens.wearableBy(ModelFigure.man), isTrue);
    expect(womens.wearableBy(ModelFigure.man), isFalse);
  });

  test('switching to the man takes off women\'s pieces only', () {
    final womensTop = _first(Gender.women, GarmentSlot.top);
    final mensShoes = _first(Gender.men, GarmentSlot.shoes);
    final look = Outfit.empty.wear(womensTop).wear(mensShoes);
    final forHim = look.wearableBy(ModelFigure.man);
    expect(forHim.top, isNull);
    expect(forHim.shoes, mensShoes);
  });

  test('wearing a women\'s piece on the man switches to the woman', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final controller = container.read(outfitBuilderProvider.notifier);
    controller.setFigure(ModelFigure.man);
    controller.wear(_first(Gender.women, GarmentSlot.bottom));
    expect(container.read(outfitBuilderProvider).figure, ModelFigure.woman);

    controller.setFigure(ModelFigure.man);
    expect(container.read(outfitBuilderProvider).outfit.isEmpty, isTrue);
    controller.wear(_first(Gender.men, GarmentSlot.bottom));
    expect(container.read(outfitBuilderProvider).figure, ModelFigure.man);
  });
}

/// Pictures for the medium-tone woman with long black hair, and for [pieces].
ModelArt _art(List<Product> pieces, {bool sunglasses = false}) => ModelArt({
  'assets/model/woman/body/medium-long-black.webp',
  'assets/model/woman/body/deep-hijab.png',
  for (final p in pieces) 'assets/model/woman/pieces/${p.id}.webp',
  if (sunglasses) 'assets/model/woman/extras/sunglasses.webp',
});

void artTests() {
  final top = _first(Gender.women, GarmentSlot.top);
  final shoes = _first(Gender.women, GarmentSlot.shoes);
  final bag = MockCatalog.products.firstWhere(
    (p) => p.subcategory == Subcategory.womenHandbags,
  );

  test('coats go in the jacket slot, bags in the accessory slot', () {
    final coat = MockCatalog.products.firstWhere(
      (p) => p.subcategory == Subcategory.womenCoats,
    );
    expect(coat.modelSlot, GarmentSlot.outerwear);
    expect(bag.modelSlot, GarmentSlot.accessory);
    expect(bag.garmentType, GarmentType.bag);
    final look = Outfit.empty.wear(top).wear(coat).wear(bag);
    expect(look.pieces, [top, coat, bag]);
    expect(look.remove(GarmentSlot.outerwear).outerwear, isNull);
  });

  test('pictures stack in the guide\'s order when every part has one', () {
    final art = _art([top, shoes, bag]);
    final layers = art.layers(
      outfit: Outfit.empty.wear(bag).wear(top).wear(shoes),
      figure: ModelFigure.woman,
      tone: SkinTone.medium,
      styling: ModelStyling.standard,
    )!;
    expect(layers.body, 'assets/model/woman/body/medium-long-black.webp');
    final order = [
      for (final slot in GarmentSlot.values)
        if (layers.pieces.containsKey(slot)) slot,
    ];
    expect(order, [GarmentSlot.shoes, GarmentSlot.top, GarmentSlot.accessory]);
  });

  test('a missing body falls back to the drawn model; a missing piece '
      'is left off and listed', () {
    final art = _art([top]);
    Object? layersFor(
      Outfit outfit, {
      SkinTone tone = SkinTone.medium,
      ModelStyling styling = ModelStyling.standard,
    }) => art.layers(
      outfit: outfit,
      figure: ModelFigure.woman,
      tone: tone,
      styling: styling,
    );

    expect(layersFor(Outfit.empty.wear(top)), isNotNull);
    // Shoes have no picture: the body and top still show, the shoes are
    // listed as "Preview coming soon".
    final partial = art.layers(
      outfit: Outfit.empty.wear(top).wear(shoes),
      figure: ModelFigure.woman,
      tone: SkinTone.medium,
      styling: ModelStyling.standard,
    )!;
    expect(partial.pieces.keys, [GarmentSlot.top]);
    expect(partial.missing, [shoes]);
    expect(
      art.notShown(
        outfit: Outfit.empty.wear(top).wear(shoes),
        figure: ModelFigure.woman,
        tone: SkinTone.medium,
        styling: ModelStyling.standard,
      ),
      [shoes],
    );
    expect(layersFor(Outfit.empty, tone: SkinTone.light), isNull);
    expect(
      layersFor(
        Outfit.empty,
        styling: const ModelStyling(hairColour: HairColour.blonde),
      ),
      isNull,
    );
    // Sunglasses without a picture are simply left off.
    expect(
      (layersFor(
        Outfit.empty,
        styling: const ModelStyling(sunglasses: true),
      ) as ModelLayers).extras,
      isEmpty,
    );
    // Any hijab colour uses the plain hijab picture.
    expect(
      layersFor(
        Outfit.empty,
        tone: SkinTone.deep,
        styling: const ModelStyling(hijab: true, hijabColour: HijabColour.sage),
      ),
      isNotNull,
    );
    expect(
      ModelArt.none.layers(
        outfit: Outfit.empty,
        figure: ModelFigure.woman,
        tone: SkinTone.medium,
        styling: ModelStyling.standard,
      ),
      isNull,
    );
  });

  test('once a figure has pictures, everything it may wear is offered', () {
    final art = _art([top, bag]);
    expect(art.offers(ModelFigure.woman, top), isTrue);
    expect(art.offers(ModelFigure.woman, bag), isTrue);
    // No picture yet: still offered, shown as "Preview coming soon".
    expect(art.offers(ModelFigure.woman, shoes), isTrue);
    // The man has no pictures: drawn men's pieces, never women's.
    final mensTop = _first(Gender.men, GarmentSlot.top);
    expect(art.offers(ModelFigure.man, mensTop), isTrue);
    expect(art.offers(ModelFigure.man, top), isFalse);
    // Without pictures the drawn model wears bags too.
    expect(ModelArt.none.offers(ModelFigure.woman, bag), isTrue);
  });

  test('bags and watches get "Try it on" on the drawn model', () {
    final watch = MockCatalog.products.firstWhere(
      (p) => p.subcategory == Subcategory.menWatches,
    );
    expect(ModelArt.none.canShow(top), isTrue);
    expect(ModelArt.none.canShow(bag), isTrue);
    expect(ModelArt.none.canShow(watch), isTrue);
    // A men's watch stays on whichever figure is showing.
    expect(ModelArt.none.figureFor([watch], ModelFigure.woman), ModelFigure.woman);
    expect(ModelArt.none.figureFor([watch], ModelFigure.man), ModelFigure.man);
  });

  test('trying on a women\'s bag switches the man to the woman', () {
    final art = _art([bag]);
    final container = ProviderContainer(
      overrides: [modelArtNowProvider.overrideWithValue(art)],
    );
    addTearDown(container.dispose);
    final controller = container.read(outfitBuilderProvider.notifier);
    controller.setFigure(ModelFigure.man);
    controller.wear(bag);
    final state = container.read(outfitBuilderProvider);
    expect(state.figure, ModelFigure.woman);
    expect(state.outfit.accessory, bag);

    // The drawn model (no pictures) wears it too.
    final bare = ProviderContainer();
    addTearDown(bare.dispose);
    bare.read(outfitBuilderProvider.notifier).wear(bag);
    expect(bare.read(outfitBuilderProvider).outfit.accessory, bag);
  });

  testWidgets('the model shows pictures at 2:3 when it has them all', (
    tester,
  ) async {
    Future<void> show(ModelArt art) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [modelArtNowProvider.overrideWithValue(art)],
          child: Localizations(
            locale: const Locale('en'),
            delegates: AppLocalizations.localizationsDelegates,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Center(
                child: SizedBox(
                  width: 400,
                  height: 600,
                  child: FashionModel(outfit: Outfit.empty.wear(top)),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    await show(_art([top]));
    expect(find.byType(Image), findsNWidgets(2));
    expect(tester.getSize(find.byType(FashionModel)), const Size(400, 600));
    // A missing file shows nothing rather than an error.
    expect(tester.takeException(), isNull);

    await show(ModelArt.none);
    expect(find.byType(Image), findsNothing);
  });
}

void layerFieldTests() {
  test('a product\'s own layer and layerImage win over the defaults', () {
    final tee = MockCatalog.products.firstWhere((p) => p.id == 'p02');
    expect(tee.modelSlot, GarmentSlot.top);
    expect(tee.layerImage[ModelFigure.woman], 'woman/pieces/p02.webp');
    final art = ModelArt({
      '${ModelArt.root}/woman/body/medium-long-black.webp',
      '${ModelArt.root}/woman/pieces/p02.webp',
    });
    expect(
      art.piece(ModelFigure.woman, tee),
      '${ModelArt.root}/woman/pieces/p02.webp',
    );
    // Named file missing: falls back to <figure>/pieces/<id>, then none.
    expect(art.piece(ModelFigure.man, tee), isNull);
  });

  test('the placeholder set lines up: one body and three layers', () {
    for (final path in [
      'assets/model_placeholder/woman/body/medium-long-black.webp',
      'assets/model_placeholder/woman/pieces/p02.webp',
      'assets/model_placeholder/woman/pieces/p51.webp',
      'assets/model_placeholder/woman/pieces/p09.webp',
    ]) {
      expect(File(path).existsSync(), isTrue, reason: path);
    }
  });
}

void previewNoteTests() {
  testWidgets('"Your look" marks pieces the model can\'t show yet', (
    tester,
  ) async {
    final tee = MockCatalog.products.firstWhere((p) => p.id == 'p02');
    final jeans = MockCatalog.products.firstWhere((p) => p.id == 'p51');
    for (final locale in const [Locale('en'), Locale('ar')]) {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: OPTheme.light,
            locale: locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: SingleChildScrollView(
                child: LookSummary(
                  outfit: Outfit.empty.wear(tee).wear(jeans),
                  notShown: {jeans},
                  onRemove: (_) {},
                  onOpenPiece: (_) {},
                  onAddSlot: (_) {},
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final l = lookupAppLocalizations(locale);
      expect(find.text(l.outfitPreviewComingSoon), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });
}
