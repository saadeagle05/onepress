import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onepress/data/local_store.dart';
import 'package:onepress/data/models/garment.dart';
import 'package:onepress/data/models/outfit.dart';
import 'package:onepress/data/outfit_state.dart';
import 'package:onepress/data/saved.dart';
import 'package:onepress/app/theme.dart';
import 'package:onepress/l10n/app_localizations.dart';
import 'package:onepress/ui/model/fashion_model.dart';
import 'package:onepress/ui/model/styling_picker.dart';

/// Directionality plus the app's English text, for widgets pumped bare.
class _Localized extends StatelessWidget {
  const _Localized({required this.textDirection, required this.child});

  final TextDirection textDirection;
  final Widget child;

  @override
  Widget build(BuildContext context) => ProviderScope(
    child: Localizations(
      locale: const Locale('en'),
      delegates: AppLocalizations.localizationsDelegates,
      child: Directionality(textDirection: textDirection, child: child),
    ),
  );
}

ProviderContainer _open(LocalStore store) {
  final c = ProviderContainer(
    overrides: [localStoreProvider.overrideWithValue(store)],
  );
  addTearDown(c.dispose);
  return c;
}

void main() {
  const styled = ModelStyling(
    hairColour: HairColour.auburn,
    hairStyle: HairStyle.alternate,
    sunglasses: true,
    jewellery: true,
    hijab: true,
    hijabColour: HijabColour.sage,
  );

  test('styling round-trips through JSON and ignores bad data', () {
    expect(ModelStyling.fromJson(styled.toJson()), styled);
    expect(ModelStyling.fromJson(null), ModelStyling.standard);
    expect(
      ModelStyling.fromJson({'hairColour': 'green', 'sunglasses': 'yes'}),
      ModelStyling.standard,
    );
  });

  test('hair and extras survive a reload, on the model and saved looks', () {
    final store = MemoryStore();
    final first = _open(store);
    first.read(outfitBuilderProvider.notifier).setStyling(styled);
    first
        .read(savedLooksProvider.notifier)
        .save(Outfit.empty, SkinTone.deep, styling: styled);

    final again = _open(store);
    expect(again.read(outfitBuilderProvider).styling, styled);
    // Empty looks are not reloaded, so check the stored record directly.
    final raw = store.read(StoreKeys.savedLooks) as List;
    expect(ModelStyling.fromJson((raw.first as Map)['styling']), styled);
  });

  testWidgets('every figure, haircut and extra draws', (tester) async {
    for (final figure in ModelFigure.values) {
      for (final cut in HairStyle.values) {
        for (final extras in [false, true]) {
          await tester.pumpWidget(
            _Localized(
              textDirection: TextDirection.ltr,
              child: Center(
                child: SizedBox(
                  width: 200,
                  height: 520,
                  child: FashionModel(
                    outfit: Outfit.empty,
                    figure: figure,
                    styling: ModelStyling(
                      hairStyle: cut,
                      hairColour: HairColour.blonde,
                      sunglasses: extras,
                      jewellery: extras,
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }
      }
    }
  });

  test('the hijab only shows on the woman', () {
    expect(styled.hijabOn(ModelFigure.woman), isTrue);
    expect(styled.hijabOn(ModelFigure.man), isFalse);
    expect(ModelStyling.standard.hijab, isFalse);
  });

  testWidgets('the model draws in every hijab colour and says so', (
    tester,
  ) async {
    for (final colour in HijabColour.values) {
      await tester.pumpWidget(
        _Localized(
          textDirection: TextDirection.ltr,
          child: Center(
            child: SizedBox(
              width: 200,
              height: 520,
              child: FashionModel(
                outfit: Outfit.empty,
                styling: ModelStyling(
                  hijab: true,
                  hijabColour: colour,
                  jewellery: true,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(
        find.bySemanticsLabel(RegExp('${colour.label.toLowerCase()} hijab')),
        findsOneWidget,
      );
    }
  });

  testWidgets('the picker swaps hair controls for hijab colours', (
    tester,
  ) async {
    var styling = ModelStyling.standard;
    Future<void> show(ModelFigure figure) => tester.pumpWidget(
      MaterialApp(
        theme: OPTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => ModelStylingPicker(
              figure: figure,
              styling: styling,
              onChanged: (s) => setState(() => styling = s),
            ),
          ),
        ),
      ),
    );

    await show(ModelFigure.woman);
    expect(find.bySemanticsLabel('Black hair'), findsOneWidget);
    await tester.tap(find.text('Hijab'));
    await tester.pumpAndSettle();
    expect(styling.hijab, isTrue);
    expect(find.bySemanticsLabel('Black hair'), findsNothing);
    await tester.tap(find.bySemanticsLabel('Sage hijab'));
    await tester.pumpAndSettle();
    expect(styling.hijabColour, HijabColour.sage);

    // The man's picker has no hijab chip and keeps his hair controls.
    await show(ModelFigure.man);
    expect(find.text('Hijab'), findsNothing);
    expect(find.bySemanticsLabel('Black hair'), findsOneWidget);
  });
}
