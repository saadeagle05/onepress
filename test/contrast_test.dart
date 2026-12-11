import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onepress/app/router.dart';
import 'package:onepress/app/theme.dart';
import 'package:onepress/main.dart';

/// WCAG contrast ratio between two opaque colours.
double contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  final hi = la > lb ? la : lb, lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  OPTheme.useGoogleFonts = false;

  test('primary buttons pass WCAG AA in both themes', () {
    for (final p in [OPPalette.light, OPPalette.dark]) {
      expect(contrast(p.onPrimary, p.primary), greaterThanOrEqualTo(4.5));
      expect(contrast(p.onPrimary, p.primaryHover), greaterThanOrEqualTo(4.5));
    }
  });

  for (final width in [375.0, 1440.0]) {
    testWidgets('dark mode "Log in or create account" text is readable at '
        '${width.toInt()}px', (tester) async {
      tester.view.physicalSize = Size(width, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final container = ProviderContainer();
      addTearDown(container.dispose);
      container.read(themeModeProvider.notifier).setDark(true);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const OnePressApp(),
        ),
      );
      container.read(routerProvider).go(Routes.account);
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 300));
      }

      final label = find.text('Log in or create account');
      expect(label, findsOneWidget);
      final paragraph = tester.renderObject<RenderParagraph>(label);
      final textColour = paragraph.text.style!.color!;

      final button = find.ancestor(
        of: label,
        matching: find.byType(FilledButton),
      );
      final context = tester.element(button.first);
      final widget = tester.widget<FilledButton>(button.first);
      final background =
          widget.style?.backgroundColor?.resolve({}) ??
          Theme.of(context).filledButtonTheme.style!.backgroundColor!
              .resolve({})!;

      expect(
        contrast(textColour, background),
        greaterThanOrEqualTo(4.5),
        reason: 'text $textColour on $background',
      );
    });
  }
}
