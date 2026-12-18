import 'dart:async';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/site.dart';
import 'preferences.dart';

/// What the admin panel publishes for the shop: changed texts, home page,
/// static pages, coupons, campaigns, settings. Read from Firestore; in
/// tests (no override) everything is empty and the built-in content shows.
final siteDbProvider = Provider<FirebaseFirestore?>((ref) => null);

Stream<Map<String, dynamic>?> _doc(Ref ref, String path) {
  final db = ref.watch(siteDbProvider);
  if (db == null) return Stream.value(null);
  return db
      .doc(path)
      .snapshots()
      .map((s) => s.data())
      .handleError((Object _) {});
}

/// Text changes for the current language (Admin → Translations).
final textOverridesProvider = StreamProvider<Map<String, String>>((ref) {
  final lang = ref.watch(preferencesProvider.select((p) => p.language.code));
  return _doc(ref, 'translations/$lang').map(
    (d) => {
      for (final e in ((d?['strings'] as Map?) ?? const {}).entries)
        if ('${e.value}'.trim().isNotEmpty) '${e.key}': '${e.value}',
    },
  );
});

/// `settings/public`: maintenance, cookie notice, KVKK text, tracking codes.
final publicSettingsProvider = StreamProvider<Map<String, dynamic>>(
  (ref) => _doc(ref, 'settings/public').map((d) => d ?? const {}),
);

/// `content/home`: banners, featured products, section order, outfit.
final homeContentProvider = StreamProvider<Map<String, dynamic>>(
  (ref) => _doc(ref, 'content/home').map((d) => d ?? const {}),
);

/// `catalog/categories`: order, hidden sections and icons.
final categorySettingsProvider = StreamProvider<Map<String, dynamic>>(
  (ref) => _doc(ref, 'catalog/categories').map((d) => d ?? const {}),
);

/// A published static page (`pages/{slug}`), or null for the built-in one.
final sitePageProvider = StreamProvider.family<Map<String, dynamic>?, String>(
  (ref, slug) =>
      _doc(ref, 'pages/$slug').map((d) => d?['published'] == true ? d : null),
);

/// A campaign landing page, or null when missing, hidden or out of dates.
final campaignProvider = StreamProvider.family<Map<String, dynamic>?, String>(
  (ref, slug) => _doc(
    ref,
    'campaigns/$slug',
  ).map((d) => d != null && isLive(d, 'endsAt') ? d : null),
);

/// Coupons that are switched on and inside their dates.
final liveCouponsProvider = StreamProvider<List<Map<String, dynamic>>>((ref) {
  final db = ref.watch(siteDbProvider);
  if (db == null) return Stream.value(const []);
  return db
      .collection('coupons')
      .where('active', isEqualTo: true)
      .snapshots()
      .map(
        (s) => [
          for (final d in s.docs)
            if (isLive(d.data(), 'expiresAt')) d.data(),
        ],
      )
      .handleError((Object _) {});
});

DateTime? _date(Object? v) => v is Timestamp
    ? v.toDate()
    : v is DateTime
    ? v
    : null;

/// Switched on and between its start and end dates.
bool isLive(Map<String, dynamic> d, String endField) {
  if (d['active'] == false) return false;
  final now = DateTime.now();
  final start = _date(d['startsAt'] ?? d['start']);
  final end = _date(d[endField] ?? d['end']);
  return (start == null || !start.isAfter(now)) &&
      (end == null || end.isAfter(now));
}

/// The text for [lang] from a `{en, tr, ar, fr, so}` map, falling back to
/// English.
String pick(Object? i18n, String lang) {
  if (i18n is! Map) return i18n is String ? i18n : '';
  final v = '${i18n[lang] ?? ''}'.trim();
  return v.isNotEmpty ? v : '${i18n['en'] ?? ''}'.trim();
}

/// The address shown on Contact, Privacy and Terms: Admin → Settings →
/// Contact email, else the one built in (`--dart-define=CONTACT_EMAIL`).
/// Null when neither is set (the Contact page then shows only its form).
final contactEmailProvider = Provider<String?>((ref) {
  final settings = ref.watch(publicSettingsProvider).value ?? const {};
  final fromAdmin = '${settings['contactEmail'] ?? ''}'.trim();
  if (fromAdmin.contains('@')) return fromAdmin;
  return OPSite.contactEmail.contains('@') ? OPSite.contactEmail : null;
});

/// The tracking code the admin set for a store (Admin → Stores), if any.
String? trackingCodeFor(Map<String, dynamic> settings, String storeKey) {
  final a = settings['affiliate'];
  final v = a is Map ? '${a[storeKey] ?? ''}'.trim() : '';
  return v.isEmpty ? null : v;
}

// ── Analytics ──────────────────────────────────────────────────────────────

/// Visits, store clicks, searches and sign-ins, for the admin dashboard.
/// No IP or personal data for guests: a random visit id, device type,
/// language and a country guessed from the time zone.
class Analytics {
  const Analytics();
  void startSession({required double width, required String lang}) {}
  void click({
    required String productId,
    required String store,
    String? category,
    String source = 'product',
    String? uid,
  }) {}
  void search(String query, int results, {String? category}) {}
  void signIn(String uid, String method) {}
}

/// Tests use the no-op [Analytics]; `main` puts in [FirestoreAnalytics].
final analyticsProvider = Provider<Analytics>((ref) => const Analytics());

String deviceFor(double width) => width < 600
    ? 'phone'
    : width < 1024
    ? 'tablet'
    : 'computer';

/// A rough country from the time zone (no IP lookup).
String countryGuess() {
  final offset = DateTime.now().timeZoneOffset.inMinutes;
  return switch (offset) {
    180 => 'TR',
    270 => 'AF',
    210 => 'IR',
    _ => '',
  };
}

class FirestoreAnalytics extends Analytics {
  FirestoreAnalytics(this.db);
  final FirebaseFirestore db;
  DocumentReference<Map<String, dynamic>>? _session;
  Timer? _beat;
  String _device = 'computer';
  final _searched = <String>{};

  @override
  void startSession({required double width, required String lang}) {
    if (_session != null) return;
    _device = deviceFor(width);
    final id =
        '${DateTime.now().millisecondsSinceEpoch}-${Random().nextInt(1 << 30)}';
    _session = db.collection('sessions').doc(id);
    final country = countryGuess();
    _session!
        .set({
          'startedAt': FieldValue.serverTimestamp(),
          'lastSeen': FieldValue.serverTimestamp(),
          'device': _device,
          'lang': lang,
          'country': ?(country.isEmpty ? null : country),
        })
        .catchError((Object _) {});
    // "Visitors now" on the dashboard: a heartbeat every 2 minutes.
    _beat = Timer.periodic(const Duration(minutes: 2), (_) {
      _session
          ?.update({'lastSeen': FieldValue.serverTimestamp()})
          .catchError((Object _) {});
    });
  }

  @override
  void click({
    required String productId,
    required String store,
    String? category,
    String source = 'product',
    String? uid,
  }) {
    final country = countryGuess();
    db
        .collection('clicks')
        .add({
          'productId': productId.length > 100
              ? productId.substring(0, 100)
              : productId,
          'store': store,
          'source': source,
          'device': _device,
          'createdAt': FieldValue.serverTimestamp(),
          'category': ?category,
          'uid': ?uid,
          'country': ?(country.isEmpty ? null : country),
        })
        .catchError((Object _) => db.collection('clicks').doc());
  }

  @override
  void search(String query, int results, {String? category}) {
    final q = query.trim().toLowerCase();
    if (q.length < 2 || q.length > 100 || !_searched.add('$q|$category')) {
      return;
    }
    db
        .collection('searches')
        .add({
          'q': q,
          'results': results,
          'createdAt': FieldValue.serverTimestamp(),
          'category': ?category,
        })
        .catchError((Object _) => db.collection('searches').doc());
  }

  @override
  void signIn(String uid, String method) {
    db
        .collection('loginHistory')
        .add({
          'uid': uid,
          'kind': 'shop',
          'device': _device,
          'method': method.length > 20 ? method.substring(0, 20) : method,
          'createdAt': FieldValue.serverTimestamp(),
        })
        .catchError((Object _) => db.collection('loginHistory').doc());
  }

  void dispose() => _beat?.cancel();
}

// ── Contact form and newsletter ────────────────────────────────────────────

/// Sends the contact form to Admin → Support. False without a database.
Future<bool> sendContactMessage(
  FirebaseFirestore? db, {
  required String name,
  required String email,
  required String subject,
  required String message,
  required String lang,
  String? uid,
}) async {
  if (db == null) return false;
  await db.collection('supportMessages').add({
    'name': name.trim(),
    'email': email.trim(),
    'subject': subject.trim(),
    'message': message.trim(),
    'lang': lang,
    'uid': ?uid,
    'status': 'new',
    'createdAt': FieldValue.serverTimestamp(),
  });
  return true;
}

/// Adds [email] to the newsletter with the date and text of the consent
/// (KVKK). Signing up again with the same address changes nothing.
Future<bool> subscribeNewsletter(
  FirebaseFirestore? db, {
  required String email,
  required String lang,
  required String consentText,
}) async {
  if (db == null) return false;
  final key = email.trim().toLowerCase();
  try {
    await db.collection('newsletter').doc(key).set({
      'email': key,
      'lang': lang,
      'status': 'subscribed',
      'consentText': consentText.length > 500
          ? consentText.substring(0, 500)
          : consentText,
      'consentAt': FieldValue.serverTimestamp(),
    });
  } on FirebaseException catch (e) {
    // Already on the list: only the team may change an existing entry.
    if (e.code != 'permission-denied') rethrow;
  }
  return true;
}

/// A published page's body split into an intro and sections: blank lines
/// separate paragraphs, "## " starts a section, "- " a bullet.
({
  List<String> intro,
  List<({String heading, List<String> paragraphs, List<String> bullets})>
  sections,
})
parsePageBody(String body) {
  final intro = <String>[];
  final sections =
      <({String heading, List<String> paragraphs, List<String> bullets})>[];
  for (final block in body.replaceAll('\r', '').split(RegExp(r'\n\s*\n'))) {
    final lines = block
        .trim()
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
    if (lines.isEmpty) continue;
    var rest = lines;
    if (lines.first.startsWith('## ')) {
      sections.add((
        heading: lines.first.substring(3).trim(),
        paragraphs: <String>[],
        bullets: <String>[],
      ));
      rest = lines.skip(1).toList();
    }
    final bullets = [
      for (final l in rest)
        if (l.startsWith('- ')) l.substring(2).trim(),
    ];
    final text = rest.where((l) => !l.startsWith('- ')).join(' ');
    if (sections.isEmpty) {
      if (text.isNotEmpty) intro.add(text);
      intro.addAll(bullets.map((b) => '• $b'));
    } else {
      if (text.isNotEmpty) sections.last.paragraphs.add(text);
      sections.last.bullets.addAll(bullets);
    }
  }
  return (intro: intro, sections: sections);
}
