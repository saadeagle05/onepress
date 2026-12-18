// Admin panel PREVIEW: look around every admin page on this computer,
// with made-up sample data. It opens on the sign-in page; press
// "Skip sign-in" to go in without an account.
//
//   flutter run -d chrome -t tool/admin_preview.dart
//
// Optional: --dart-define=ROLE=editor  (owner, manager, editor, support,
// viewer) to see the panel as that role.
//
// Safe by design: this file is NOT part of the website. `flutter build web`
// builds lib/main.dart only, so nobody can skip sign-in on the live site.
// Nothing here talks to the real database: changes are kept in memory and
// are gone when you close or reload the page. Buttons that need Cloud
// Functions (user list, invites, sync, backups…) show an error here.

import 'dart:async';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:onepress/admin/core/admin_session.dart';
import 'package:onepress/admin/core/format.dart';
import 'package:onepress/admin/core/roles.dart';
import 'package:onepress/app/router.dart';
import 'package:onepress/data/local_store.dart';
import 'package:onepress/main.dart';

const _roleName = String.fromEnvironment('ROLE', defaultValue: 'owner');

/// Signing out goes back to the sign-in page; MFA and other account
/// actions do nothing in the preview.
class _PreviewAuth implements AdminAuth {
  _PreviewAuth(this.onSignOut);
  final void Function() onSignOut;

  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #signOut) onSignOut();
    return Future<void>.value();
  }
}

Future<void> main() async {
  usePathUrlStrategy();
  WidgetsFlutterBinding.ensureInitialized();
  final role = AdminRole.parse(_roleName) ?? AdminRole.owner;
  final session = AdminSession(
    uid: 'preview',
    email: 'preview@onepress.local',
    name: 'Preview',
    role: role,
    mfaEnrolled: true,
    signedInWithMfa: true,
    mfaGraceUntil: null,
    lockedUntil: null,
  );
  // Starts signed out: the sign-in page shows, with a "Skip sign-in" button
  // (only here, never on the website) that signs in as the preview user.
  final sessions = StreamController<AdminSession?>.broadcast();
  AdminSession? current;
  void setSession(AdminSession? s) {
    current = s;
    sessions.add(s);
  }

  Stream<AdminSession?> sessionStream() async* {
    yield current;
    yield* sessions.stream;
  }

  final container = ProviderContainer(
    overrides: [
      localStoreProvider.overrideWithValue(MemoryStore()),
      adminSessionProvider.overrideWith((ref) => sessionStream()),
      firestoreProvider.overrideWithValue(await _sampleData(role)),
      adminAuthProvider.overrideWithValue(_PreviewAuth(() => setSession(null))),
      adminSkipSignInProvider.overrideWithValue(() => setSession(session)),
    ],
  );
  runApp(
    UncontrolledProviderScope(container: container, child: const OnePressApp()),
  );
  // Open the admin panel straight away.
  SchedulerBinding.instance.addPostFrameCallback((_) {
    final router = container.read(routerProvider);
    if (!router.routerDelegate.currentConfiguration.uri.path.startsWith(
      '/admin',
    )) {
      router.go('/admin');
    }
  });
}

/// A small made-up shop: products, two weeks of visits, messages, coupons…
Future<FakeFirebaseFirestore> _sampleData(AdminRole role) async {
  final db = FakeFirebaseFirestore();
  final now = DateTime.now();

  final products = [
    ('p1', 'Linen shirt', 'Mango', 'women', 'tops', 499.9, 'trendyol'),
    ('p2', 'Slim jeans', "Levi's", 'men', 'bottoms', 1299.0, 'amazon'),
    ('p3', 'Summer dress', 'Shein', 'women', 'dresses', 289.5, 'shein'),
    ('p4', 'Leather jacket', 'Zara', 'men', 'outerwear', 2499.0, 'trendyol'),
    ('p5', 'Running shoes', 'Nike', 'men', 'shoes', 1899.0, 'amazon'),
  ];
  for (final (id, name, brand, cat, sub, price, store) in products) {
    await db.doc('products/$id').set({
      'name': name,
      'brand': brand,
      'category': cat,
      'subcategory': sub,
      'lowestPrice': price,
      'imageUrl': '',
      'images': <String>[],
      'status': 'published',
      'updatedAt': now,
      'prices': {
        store: {
          'price': price,
          'url': 'https://example.com/$id',
          'inStock': true,
        },
      },
    });
  }

  // Two weeks of visits so the dashboard and reports have charts.
  for (var d = 0; d < 14; d++) {
    final day = now.subtract(Duration(days: d));
    final v = 80 + (d * 37) % 90;
    await db.doc('statsDaily/${dayKey(day)}').set({
      'visitors': v,
      'clicks': v ~/ 4,
      'signups': d % 5,
      'searches': v ~/ 2,
      'estimatedEarnings': v / 9,
      'countries': {'TR': v - 25, 'AF': 15, 'DE': 10},
      'devices': {'phone': v * 2 ~/ 3, 'computer': v - v * 2 ~/ 3},
      'clicksByStore': {'trendyol': v ~/ 8, 'amazon': v ~/ 12, 'shein': 3},
      'estimatedByStore': {'trendyol': v / 20, 'amazon': v / 30},
      'topProducts': [
        {'key': 'p1', 'count': 9},
        {'key': 'p4', 'count': 6},
      ],
      'topSearches': [
        {'key': 'ceket', 'count': 7},
        {'key': 'elbise', 'count': 5},
      ],
      'noResultSearches': [
        {'key': 'zzz', 'count': 2},
      ],
    });
  }

  await db.doc('supportMessages/m1').set({
    'name': 'Ayşe',
    'email': 'ayse@example.com',
    'subject': 'Price',
    'message': 'The price on Trendyol is different.',
    'status': 'new',
    'createdAt': now,
  });
  await db.doc('supportMessages/m2').set({
    'name': 'Ahmad',
    'email': 'ahmad@example.com',
    'subject': 'Language',
    'message': 'Thank you for the French version!',
    'status': 'done',
    'createdAt': now.subtract(const Duration(days: 2)),
  });
  await db.doc('coupons/c1').set({
    'store': 'trendyol',
    'code': 'SAVE10',
    'title': {'en': '10% off'},
    'active': true,
    'expiresAt': now.add(const Duration(days: 3)),
  });
  await db.doc('newsletter/n1').set({
    'email': 'reader@example.com',
    'status': 'subscribed',
    'lang': 'tr',
    'createdAt': now,
  });
  await db.doc('admins/preview').set({
    'email': 'preview@onepress.local',
    'role': role.name,
  });
  await db.doc('audit/a1').set({
    'by': 'preview',
    'byEmail': 'preview@onepress.local',
    'action': 'products.update',
    'target': 'products/p1',
    'before': {'name': 'Shirt'},
    'after': {'name': 'Linen shirt'},
    'at': now,
  });
  return db;
}
