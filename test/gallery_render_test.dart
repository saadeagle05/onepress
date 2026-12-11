import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onepress/app/router.dart';
import 'package:onepress/app/theme.dart';
import 'package:onepress/main.dart';

/// Scrolls the whole /gallery page at phone, tablet and desktop widths.
/// Any layout error (overflow, unbounded constraints, ...) fails the test.
void main() {
  // No network in tests: use the default test font instead of Google Fonts.
  OPTheme.useGoogleFonts = false;

  for (final width in [360.0, 768.0, 1440.0]) {
    testWidgets('gallery lays out without errors at ${width.toInt()}px', (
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
      container.read(routerProvider).go(Routes.gallery);
      // The countdown ticks forever, so pump fixed frames instead of settling.
      // Route parsing is async; give it a few frames, then let the page
      // transition and the 600ms loading skeletons finish.
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 500));
      }
      expect(find.byType(CustomScrollView), findsOneWidget);

      for (var i = 0; i < 15; i++) {
        await tester.drag(find.byType(CustomScrollView), const Offset(0, -700));
        await tester.pump(const Duration(milliseconds: 500));
      }

      // Unmount so the countdown timer is cancelled before the test ends.
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
