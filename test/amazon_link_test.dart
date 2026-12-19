import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onepress/app/links.dart';
import 'package:onepress/app/theme.dart';
import 'package:onepress/l10n/app_localizations.dart';
import 'package:onepress/ui/components/components.dart';

void main() {
  OPTheme.useGoogleFonts = false;

  group('Amazon.com search link', () {
    test('goes to Amazon.com with the Store ID', () {
      final url = Uri.parse(amazonUsSearchUrl('  blue dress '));
      expect(url.scheme, 'https');
      expect(url.host, 'www.amazon.com');
      expect(url.path, '/s');
      expect(url.queryParameters, {'k': 'blue dress', 'tag': 'onepressapp-20'});
    });

    test('a long marketplace title becomes a short search', () {
      expect(
        amazonQueryFor(
          'Men\'s Casual Shirt 2026 (New) Long-Sleeve Cotton, Slim Fit Top',
        ),
        'Men\'s Casual Shirt 2026 New Long-Sleeve',
      );
      expect(amazonQueryFor('فستان صيفي'), 'فستان صيفي');
      expect(amazonQueryFor('   '), '');
    });
  });

  for (final width in [390.0, 1200.0]) {
    testWidgets('the card names Amazon.com and the search, at $width wide', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          theme: OPTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(
            body: Padding(
              padding: EdgeInsets.all(16),
              child: AmazonSearchCard(query: 'running shoes'),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Also look on Amazon.com'), findsOneWidget);
      expect(find.textContaining('“running shoes”'), findsOneWidget);
      expect(find.textContaining('affiliate link'), findsOneWidget);
      expect(find.text('Search Amazon.com'), findsOneWidget);
      // No price anywhere on the card.
      expect(find.textContaining(RegExp(r'[\$₺€]\s?\d')), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }
}
