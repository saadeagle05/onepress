import 'dart:convert';
import 'dart:io';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onepress/admin/core/admin_session.dart';
import 'package:onepress/admin/core/format.dart';
import 'package:onepress/admin/core/roles.dart';
import 'package:onepress/app/router.dart';
import 'package:onepress/app/theme.dart';
import 'package:onepress/data/local_store.dart';
import 'package:onepress/data/preferences.dart';
import 'package:onepress/l10n/app_localizations.dart';
import 'package:onepress/main.dart';

/// The admin panel without Firebase: a signed-in admin (any role), an
/// in-memory database with a little data, and no Cloud Functions.
AdminSession _session(AdminRole? role) => AdminSession(
  uid: 'u1',
  email: 'admin@example.com',
  name: 'Admin',
  role: role,
  mfaEnrolled: true,
  signedInWithMfa: true,
  mfaGraceUntil: null,
  lockedUntil: null,
);

/// Records nothing and calls no server.
class _NoServerAuth implements AdminAuth {
  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

Future<FakeFirebaseFirestore> _db() async {
  final db = FakeFirebaseFirestore();
  final now = DateTime.now();
  await db.doc('products/p1').set({
    'name': 'Linen shirt',
    'brand': 'Mango',
    'category': 'women',
    'subcategory': 'tops',
    'lowestPrice': 499.9,
    'imageUrl': '',
    'images': <String>[],
    'prices': {
      'trendyol': {
        'price': 499.9,
        'url': 'https://www.trendyol.com/x',
        'inStock': true,
      },
    },
  });
  await db.doc('statsDaily/${dayKey(now)}').set({
    'visitors': 120,
    'clicks': 31,
    'signups': 4,
    'searches': 50,
    'estimatedEarnings': 12.5,
    'countries': {'TR': 100, 'AF': 20},
    'devices': {'phone': 80, 'computer': 40},
    'clicksByStore': {'trendyol': 20, 'amazon': 11},
    'estimatedByStore': {'trendyol': 8.0, 'amazon': 4.5},
    'topProducts': [
      {'key': 'p1', 'count': 9},
    ],
    'topSearches': [
      {'key': 'ceket', 'count': 7},
    ],
    'noResultSearches': [
      {'key': 'zzz', 'count': 2},
    ],
  });
  await db.doc('supportMessages/m1').set({
    'name': 'Ayşe',
    'email': 'ayse@example.com',
    'subject': 'Price',
    'message': 'The price on Trendyol is different.',
    'status': 'new',
    'createdAt': now,
  });
  await db.doc('coupons/c1').set({
    'store': 'trendyol',
    'code': 'SAVE10',
    'title': {'en': '10% off'},
    'active': true,
    'expiresAt': now.add(const Duration(days: 3)),
  });
  await db.doc('admins/u1').set({
    'email': 'admin@example.com',
    'role': 'owner',
  });
  await db.doc('audit/a1').set({
    'by': 'u1',
    'byEmail': 'admin@example.com',
    'action': 'products.update',
    'target': 'products/p1',
    'before': {'name': 'Shirt'},
    'after': {'name': 'Linen shirt'},
    'at': now,
  });
  return db;
}

Future<ProviderContainer> _open(
  WidgetTester tester, {
  required AdminRole? role,
  bool signedIn = true,
  AppLanguage language = AppLanguage.english,
  bool dark = false,
  double width = 1440,
}) async {
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final db = await _db();
  final store = MemoryStore()
    ..write('admin.prefs.u1', {
      'theme': dark ? 'dark' : 'light',
      'language': language.name,
    });
  final container = ProviderContainer(
    overrides: [
      localStoreProvider.overrideWithValue(store),
      adminSessionProvider.overrideWith(
        (ref) => Stream.value(signedIn ? _session(role) : null),
      ),
      firestoreProvider.overrideWithValue(db),
      adminAuthProvider.overrideWithValue(_NoServerAuth()),
    ],
  );
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const OnePressApp()),
  );
  return container;
}

/// Closes the panel and its database streams, so no timer is left running.
Future<void> _close(WidgetTester tester, ProviderContainer c) async {
  await tester.pumpWidget(const SizedBox.shrink());
  c.dispose();
  await tester.pump(const Duration(seconds: 1));
}

Future<void> _go(WidgetTester tester, ProviderContainer c, String route) async {
  c.read(routerProvider).go(route);
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 300));
  }
}

const _pages = [
  '/admin',
  '/admin/reports',
  '/admin/products',
  '/admin/products/new',
  '/admin/products/p1',
  '/admin/products/import',
  '/admin/products/duplicates',
  '/admin/products/links',
  '/admin/categories',
  '/admin/collections',
  '/admin/brands',
  '/admin/home',
  '/admin/pages',
  '/admin/seo',
  '/admin/translations',
  '/admin/coupons',
  '/admin/campaigns',
  '/admin/newsletter',
  '/admin/notifications',
  '/admin/stores',
  '/admin/earnings',
  '/admin/sync',
  '/admin/users',
  '/admin/logins',
  '/admin/support',
  '/admin/support/m1',
  '/admin/team',
  '/admin/settings',
  '/admin/audit',
];

Map<String, String> _arb(String path) => {
  for (final e in (jsonDecode(File(path).readAsStringSync()) as Map).entries)
    if (e.value is String) e.key as String: e.value as String,
};

void main() {
  OPTheme.useGoogleFonts = false;

  // Admin texts that differ in Arabic: if one shows on an Arabic page, it
  // was hard-coded or left untranslated.
  final enArb = _arb('lib/l10n/app_en.arb');
  final arArb = _arb('lib/l10n/app_ar.arb');
  final englishOnly = {
    for (final k in enArb.keys)
      if (k.startsWith('adm') &&
          !enArb[k]!.contains('{') &&
          enArb[k] != arArb[k] &&
          RegExp('[A-Za-z]{3}').hasMatch(enArb[k]!))
        enArb[k]!,
  };

  for (final language in [AppLanguage.english, AppLanguage.arabic]) {
    for (final dark in [false, true]) {
      for (final width in [390.0, 1440.0]) {
        final name =
            '${language.label}, ${dark ? 'dark' : 'light'}, ${width.toInt()}px';
        testWidgets('every admin page opens cleanly for an owner ($name)', (
          tester,
        ) async {
          final c = await _open(
            tester,
            role: AdminRole.owner,
            language: language,
            dark: dark,
            width: width,
          );
          final reportError = FlutterError.onError;
          FlutterError.onError = (details) {
            // ignore: avoid_print
            print(
              details
                  .toString()
                  .split('\n')
                  .where(
                    (l) => l.contains('file:///') || l.contains('overflowed'),
                  )
                  .take(4)
                  .join('\n'),
            );
            reportError!(details);
          };
          for (final page in _pages) {
            await _go(tester, c, page);
            final error = tester.takeException();
            if (error is FlutterError) {
              // ignore: avoid_print
              print('$page: ${error.toStringDeep()}');
            }
            expect(error, isNull, reason: page);
            // The translations editor shows every language's text on purpose.
            if (language == AppLanguage.arabic &&
                page != '/admin/translations') {
              final shown = {
                for (final e in find.byType(RichText).evaluate())
                  (e.widget as RichText).text.toPlainText().trim(),
              }.intersection(englishOnly);
              expect(shown, isEmpty, reason: '$page shows English: $shown');
            }
            if (language.isRtl) {
              final dir = Directionality.of(
                tester.element(find.byType(Scaffold).last),
              );
              expect(dir, TextDirection.rtl, reason: page);
            }
          }
          FlutterError.onError = reportError;
          await _close(tester, c);
        });
      }
    }
  }

  group('access', () {
    final en = lookupAppLocalizations(const Locale('en'));

    testWidgets('a signed-out visitor sees only the sign-in form', (
      tester,
    ) async {
      final c = await _open(tester, role: null, signedIn: false);
      await _go(tester, c, '/admin/products');
      expect(find.text(en.admLoginTitle), findsOneWidget);
      expect(find.text(en.admNavProducts), findsNothing);
      await _close(tester, c);
    });

    testWidgets('a shopper without a role is told they are not an admin', (
      tester,
    ) async {
      final c = await _open(tester, role: null);
      await _go(tester, c, '/admin/users');
      expect(find.text(en.admLoginNotAdmin), findsOneWidget);
      expect(find.text(en.admNavUsers), findsNothing);
      await _close(tester, c);
    });

    for (final (role, allowed, denied) in [
      (AdminRole.manager, '/admin/audit', '/admin/team'),
      (AdminRole.editor, '/admin/products', '/admin/users'),
      (AdminRole.support, '/admin/support', '/admin/team'),
      (AdminRole.viewer, '/admin/reports', '/admin/settings'),
    ]) {
      testWidgets('${role.name} opens $allowed but not $denied', (
        tester,
      ) async {
        final c = await _open(tester, role: role);
        await _go(tester, c, allowed);
        expect(find.text(en.admErrorDeniedTitle), findsNothing);
        await _go(tester, c, denied);
        expect(find.text(en.admErrorDeniedTitle), findsOneWidget);
        await _close(tester, c);
      });
    }
  });
}
