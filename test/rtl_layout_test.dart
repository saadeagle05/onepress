import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onepress/app/router.dart';
import 'package:onepress/app/theme.dart';
import 'package:onepress/data/preferences.dart';
import 'package:onepress/main.dart';

/// Every page in the final check, opened in English and Arabic, light and
/// dark, at phone and desktop width: no overflow or other error, Arabic laid
/// out right to left, and no English interface text left in Arabic.
void main() {
  OPTheme.useGoogleFonts = false;

  const routes = [
    Routes.home,
    '/search?q=blazer',
    '/search?q=zzqqxx',
    '/product/p51',
    Routes.saved,
    '/compare?ids=p51,p140,p141',
    '/compare?ids=p51,p120,p31',
    Routes.account,
    Routes.outfit,
    '/doesnotexist',
  ];

  // Interface text that exists only in English: if Arabic shows one of
  // these, it was hard-coded or left untranslated.
  final en = _arb('lib/l10n/app_en.arb');
  final ar = _arb('lib/l10n/app_ar.arb');
  final englishOnly = {
    for (final key in en.keys)
      if (!key.startsWith('@') &&
          !en[key]!.contains('{') &&
          en[key] != ar[key] &&
          RegExp('[A-Za-z]{3}').hasMatch(en[key]!))
        en[key]!,
  };

  for (final language in [AppLanguage.english, AppLanguage.arabic]) {
    for (final dark in [false, true]) {
      for (final width in [375.0, 1280.0]) {
        final name =
            '${language.label}, ${dark ? 'dark' : 'light'}, ${width.toInt()}px';
        testWidgets('every page lays out cleanly ($name)', (tester) async {
          tester.view.physicalSize = Size(width, 812);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);

          final container = ProviderContainer();
          addTearDown(container.dispose);
          container.read(preferencesProvider.notifier).setLanguage(language);
          container.read(themeModeProvider.notifier).setDark(dark);
          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: const OnePressApp(),
            ),
          );

          final english = <String>{};
          for (final route in routes) {
            container.read(routerProvider).go(route);
            await _frames(tester);
            expect(tester.takeException(), isNull, reason: route);

            final scrollables = find.byType(Scrollable);
            for (var i = 0; i < 6; i++) {
              _collect(tester, englishOnly, english);
              if (scrollables.evaluate().isEmpty) break;
              await tester.drag(
                scrollables.first,
                const Offset(0, -700),
                warnIfMissed: false,
              );
              await tester.pump(const Duration(milliseconds: 300));
              expect(tester.takeException(), isNull, reason: route);
            }

            if (language.isRtl) {
              final dir = Directionality.of(
                tester.element(find.byType(Scaffold).last),
              );
              expect(dir, TextDirection.rtl, reason: route);
            }
          }
          if (language == AppLanguage.arabic) {
            expect(english, isEmpty, reason: 'Untranslated: $english');
          }
          await tester.pumpWidget(const SizedBox.shrink());
        });
      }
    }
  }
}

Map<String, String> _arb(String path) => {
  for (final e in (jsonDecode(File(path).readAsStringSync()) as Map).entries)
    if (e.value is String) e.key as String: e.value as String,
};

/// Adds any on-screen text that is an English-only interface string.
void _collect(WidgetTester tester, Set<String> englishOnly, Set<String> out) {
  for (final e in find.byType(RichText).evaluate()) {
    final text = (e.widget as RichText).text.toPlainText().trim();
    if (englishOnly.contains(text)) out.add(text);
  }
}

Future<void> _frames(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
}
