import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onepress/app/router.dart';
import 'package:onepress/app/theme.dart';
import 'package:onepress/main.dart';
import 'package:onepress/ui/components/components.dart';

/// Scrolls the whole home page (including endless "For you" loading) at
/// phone, tablet and desktop widths. Any layout error fails the test.
void main() {
  // No network in tests: use the default test font instead of Google Fonts.
  OPTheme.useGoogleFonts = false;

  for (final width in [360.0, 768.0, 1440.0]) {
    testWidgets('home lays out without errors at ${width.toInt()}px', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const OnePressApp(),
        ),
      );
      container.read(routerProvider).go(Routes.home);
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 500));
      }

      // Bottom navigation only on phones.
      expect(
        find.byType(OPBottomNav),
        width < 600 ? findsOneWidget : findsNothing,
      );
      expect(
        find.byType(SiteHeader),
        width < 600 ? findsNothing : findsOneWidget,
      );
      // The hero is on screen at every size.
      // (The desktop headline is split into words that rise in, so find it
      // by what screen readers hear.)
      expect(
        width < 600
            ? find.textContaining('Dress the model.')
            : find.bySemanticsLabel('Your whole look, one press away.'),
        findsOneWidget,
      );

      final scrollable = find.byType(CustomScrollView);
      for (var i = 0; i < 20; i++) {
        await tester.drag(scrollable, const Offset(0, -800));
        await tester.pump(const Duration(milliseconds: 700));
      }

      // Unmount so countdown and loading timers are cancelled.
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
