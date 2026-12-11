import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onepress/app/router.dart';
import 'package:onepress/app/theme.dart';
import 'package:onepress/main.dart';

/// Countdowns and animations never settle, so pump fixed frames.
Future<void> _frames(WidgetTester tester, [int count = 5]) async {
  for (var i = 0; i < count; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
}

/// Every node a screen reader can act on must say what it is.
List<String> _unlabelled(WidgetTester tester) {
  final problems = <String>[];
  void visit(SemanticsNode node) {
    final data = node.getSemanticsData();
    final tappable = data.hasAction(SemanticsAction.tap);
    final textField = data.flagsCollection.isTextField;
    final described =
        data.label.trim().isNotEmpty ||
        data.value.trim().isNotEmpty ||
        data.tooltip.trim().isNotEmpty ||
        data.hint.trim().isNotEmpty;
    if ((tappable || textField) && !described && !node.isInvisible) {
      problems.add(
        '${textField ? 'text field' : 'tappable'} '
        '${node.rect.size.width.round()}x${node.rect.size.height.round()} '
        'inside "${_context(node)}"',
      );
    }
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  final root = tester.view.semanticsOwnerRoot;
  expect(root, isNotNull, reason: 'Semantics tree is missing');
  var count = 0;
  void countNodes(SemanticsNode n) {
    count++;
    n.visitChildren((c) {
      countNodes(c);
      return true;
    });
  }

  countNodes(root!);
  expect(count, greaterThan(3), reason: 'Semantics tree is nearly empty');
  visit(root);
  return problems;
}

/// The nearest ancestor label, to help find an unlabelled node.
String _context(SemanticsNode node) {
  var parent = node.parent;
  while (parent != null) {
    final label = parent.getSemanticsData().label.trim();
    if (label.isNotEmpty) return label.split('\n').first;
    parent = parent.parent;
  }
  return '(no labelled ancestor)';
}

extension on TestFlutterView {
  SemanticsNode? get semanticsOwnerRoot {
    for (final view in RendererBinding.instance.renderViews) {
      if (view.flutterView == this || view.flutterView.viewId == viewId) {
        return view.owner?.semanticsOwner?.rootSemanticsNode;
      }
    }
    return null;
  }
}

void main() {
  OPTheme.useGoogleFonts = false;

  const routes = [
    Routes.home,
    Routes.search,
    '/product/p120',
    Routes.outfit,
    Routes.saved,
    Routes.compare,
    Routes.account,
    Routes.login,
    Routes.gallery,
  ];

  for (final width in [390.0, 1440.0]) {
    for (final route in routes) {
      testWidgets('every control on $route has a label at ${width.toInt()}px', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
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
        container.read(routerProvider).go(route);
        await _frames(tester);

        // Check the page as it opens, then again after scrolling to the end.
        final problems = {..._unlabelled(tester)};
        final scrollables = find.byType(Scrollable);
        if (scrollables.evaluate().isNotEmpty) {
          for (var i = 0; i < 8; i++) {
            await tester.drag(
              scrollables.first,
              const Offset(0, -700),
              warnIfMissed: false,
            );
            await tester.pump(const Duration(milliseconds: 300));
            problems.addAll(_unlabelled(tester));
          }
        }
        expect(problems, isEmpty, reason: problems.join('\n'));

        await tester.pumpWidget(const SizedBox.shrink());
        semantics.dispose();
      });
    }
  }
}
