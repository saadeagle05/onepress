import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'admin_session.dart';
import 'format.dart';

/// A Firestore document as the admin pages use it: id + raw data.
@immutable
class AdminDoc {
  const AdminDoc(this.id, this.data, {this.path = ''});

  factory AdminDoc.of(DocumentSnapshot<Map<String, dynamic>> d) =>
      AdminDoc(d.id, d.data() ?? const {}, path: d.reference.path);

  final String id;
  final Map<String, dynamic> data;
  final String path;

  Object? operator [](String key) => pathGet(data, key);

  String str(String key) => (this[key] as String?) ?? '';
  num? numOr(String key) => this[key] as num?;
  bool flag(String key) => this[key] == true;
  DateTime? date(String key) => asDate(this[key]);
}

/// Which documents to watch.
@immutable
class DocsQuery {
  const DocsQuery(
    this.collection, {
    this.orderBy,
    this.descending = false,
    this.limit,
    this.whereField,
    this.whereValue,
  });

  final String collection;
  final String? orderBy;
  final bool descending;
  final int? limit;
  final String? whereField;
  final Object? whereValue;

  @override
  bool operator ==(Object other) =>
      other is DocsQuery &&
      other.collection == collection &&
      other.orderBy == orderBy &&
      other.descending == descending &&
      other.limit == limit &&
      other.whereField == whereField &&
      other.whereValue == whereValue;

  @override
  int get hashCode => Object.hash(
    collection,
    orderBy,
    descending,
    limit,
    whereField,
    whereValue,
  );
}

/// Live list of documents.
final docsProvider = StreamProvider.autoDispose
    .family<List<AdminDoc>, DocsQuery>((ref, q) {
      Query<Map<String, dynamic>> query = ref
          .watch(firestoreProvider)
          .collection(q.collection);
      if (q.whereField != null) {
        query = query.where(q.whereField!, isEqualTo: q.whereValue);
      }
      if (q.orderBy != null) {
        query = query.orderBy(q.orderBy!, descending: q.descending);
      }
      if (q.limit != null) query = query.limit(q.limit!);
      return query.snapshots().map((s) => s.docs.map(AdminDoc.of).toList());
    });

/// Live single document (`settings/public`), or an empty one.
final docProvider = StreamProvider.autoDispose.family<AdminDoc, String>((
  ref,
  path,
) {
  return ref
      .watch(firestoreProvider)
      .doc(path)
      .snapshots()
      .map((d) => AdminDoc(d.id, d.data() ?? const {}, path: d.reference.path));
});

/// Saves fields into [path], signed by the admin (the rules require
/// `updatedBy`, and the audit log records the change).
Future<void> saveDoc(
  WidgetRef ref,
  String path,
  Map<String, dynamic> data, {
  bool merge = true,
}) {
  final uid = ref.read(adminSessionProvider).value!.uid;
  return ref.read(firestoreProvider).doc(path).set({
    ...data,
    'updatedBy': uid,
    'updatedAt': FieldValue.serverTimestamp(),
  }, SetOptions(merge: merge));
}

Future<String> addDoc(
  WidgetRef ref,
  String collection,
  Map<String, dynamic> data,
) async {
  final uid = ref.read(adminSessionProvider).value!.uid;
  final d = await ref.read(firestoreProvider).collection(collection).add({
    ...data,
    'updatedBy': uid,
    'createdAt': FieldValue.serverTimestamp(),
    'updatedAt': FieldValue.serverTimestamp(),
  });
  return d.id;
}

Future<void> deleteDoc(WidgetRef ref, String path) =>
    ref.read(firestoreProvider).doc(path).delete();

/// Calls an admin Cloud Function and returns its data.
Future<Map<String, dynamic>> callAdmin(
  WidgetRef ref,
  String name, [
  Map<String, dynamic> data = const {},
]) => callFunction(ref.read(functionsProvider), name, data);

/// [callAdmin] for providers, which have a `Ref` instead of a `WidgetRef`.
Future<Map<String, dynamic>> callFunction(
  FirebaseFunctions functions,
  String name, [
  Map<String, dynamic> data = const {},
]) async {
  final res = await functions
      .httpsCallable(name, options: HttpsCallableOptionsCompat.long)
      .call<Object?>(data);
  final out = res.data;
  return out is Map ? Map<String, dynamic>.from(out) : const {};
}

// ── Date ranges and daily stats ───────────────────────────────────────────

@immutable
class DayRange {
  const DayRange(this.from, this.to);

  /// The last [days] days, today included.
  factory DayRange.last(int days) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return DayRange(today.subtract(Duration(days: days - 1)), today);
  }

  final DateTime from;
  final DateTime to;

  int get days => to.difference(from).inDays + 1;

  List<DateTime> get each => [
    for (var i = 0; i < days; i++) from.add(Duration(days: i)),
  ];

  @override
  bool operator ==(Object other) =>
      other is DayRange && other.from == from && other.to == to;

  @override
  int get hashCode => Object.hash(from, to);
}

/// `statsDaily` documents for every day of the range (missing days empty).
final statsProvider = StreamProvider.autoDispose
    .family<List<AdminDoc>, DayRange>((ref, range) {
      final keys = [
        for (final d in range.each) dayKey(d.add(const Duration(hours: 12))),
      ];
      return ref
          .watch(firestoreProvider)
          .collection('statsDaily')
          .where(FieldPath.documentId, isGreaterThanOrEqualTo: keys.first)
          .where(FieldPath.documentId, isLessThanOrEqualTo: keys.last)
          .snapshots()
          .map((s) {
            final byId = {for (final d in s.docs) d.id: AdminDoc.of(d)};
            return [for (final k in keys) byId[k] ?? AdminDoc(k, const {})];
          });
    });

/// Sums a number field over [days].
num sumOf(List<AdminDoc> days, String field) =>
    days.fold<num>(0, (t, d) => t + (d.numOr(field) ?? 0));

/// Adds up `{key: count}` maps over [days].
Map<String, num> mergeCounts(List<AdminDoc> days, String field) {
  final out = <String, num>{};
  for (final d in days) {
    final m = d[field];
    if (m is Map) {
      for (final e in m.entries) {
        out['${e.key}'] = (out['${e.key}'] ?? 0) + ((e.value as num?) ?? 0);
      }
    }
  }
  return out;
}

/// Adds up `[{key, count}]` lists over [days].
Map<String, num> mergeTop(List<AdminDoc> days, String field) {
  final out = <String, num>{};
  for (final d in days) {
    final list = d[field];
    if (list is List) {
      for (final e in list.whereType<Map>()) {
        final k = '${e['key']}';
        out[k] = (out[k] ?? 0) + ((e['count'] as num?) ?? 0);
      }
    }
  }
  return out;
}

List<(String, double)> ranked(Map<String, num> m, {int max = 10}) {
  final list = m.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
  return [for (final e in list.take(max)) (e.key, e.value.toDouble())];
}

/// Number of documents matching a query (a cheap count() aggregate).
Future<int> countWhere(
  WidgetRef ref,
  Query<Map<String, dynamic>> Function(FirebaseFirestore db) build,
) async {
  final snap = await build(ref.read(firestoreProvider)).count().get();
  return snap.count ?? 0;
}

/// Longer timeouts for functions that sync or check many links.
abstract final class HttpsCallableOptionsCompat {
  static final long = HttpsCallableOptions(timeout: const Duration(minutes: 9));
}
