import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'auth.dart';
import 'local_store.dart';
import 'preferences.dart';
import 'saved.dart';
import 'search_history.dart';

/// Keeps a signed-in shopper's saved items, saved looks, settings and recent
/// searches in their account (`users/<uid>` in Firestore), so they follow
/// them to other devices.
///
/// It works on the device store ([LocalStore]), where every controller
/// already keeps its data as JSON, so the controllers don't know about it:
///
/// - **While signed in**, each change to one of [syncedKeys] is uploaded
///   about a second later.
/// - **On sign in**, what was saved as a guest joins the account: saved
///   items, looks and searches are combined; the account's settings win.
/// - **When the app opens** signed in, the account's copy replaces the
///   device's, so changes from other devices arrive. Changes on this device
///   that hadn't uploaded yet win instead and are uploaded.
/// - **On log out**, the account's data is cleared from the device (the
///   language stays), so the next person doesn't see it.
class AccountSync {
  AccountSync({
    required this.store,
    required this.remote,
    required this.reloadControllers,
    this.delay = const Duration(seconds: 1),
  }) {
    _stopWatching = store.onChange(_onLocalWrite);
  }

  /// The data that follows the account. The model in the Outfit Builder and
  /// the light/dark choice stay with the device.
  static const syncedKeys = [
    StoreKeys.savedItems,
    StoreKeys.savedLooks,
    StoreKeys.preferences,
    StoreKeys.recentSearches,
  ];

  /// Set while device changes are waiting to upload: `{uid: <id>}`.
  static const pendingKey = 'sync.pending';

  final WatchedStore store;
  final UserDataRemote remote;

  /// Makes the controllers read the store again after it was changed here.
  final void Function() reloadControllers;

  /// How long to wait after a change before uploading, so a burst of
  /// changes goes up as one write.
  final Duration delay;

  late final void Function() _stopWatching;
  String? _uid;
  Timer? _timer;

  /// True while this class writes to the store itself, so those writes
  /// aren't uploaded straight back.
  bool _applying = false;

  /// Finishes when the latest sign in or app-open download is done. For
  /// tests.
  Future<void> get settled => _settled;
  Future<void> _settled = Future.value();

  /// Call with every change of the signed-in user, starting with the user
  /// the app opened with ([previous] null then, [opening] true).
  void onUserChanged(AppUser? previous, AppUser? user, {bool opening = false}) {
    final uid = (user == null || user.isGuest) ? null : user.uid;
    final oldUid = (previous == null || previous.isGuest) ? null : previous.uid;
    if (uid == _uid && !opening) return;

    if (_uid != null && uid != _uid) _signedOut();
    if (uid == null) return;
    // Signing in after using the app as a guest (or nobody): bring the
    // guest's data along. Opening the app already signed in: download.
    final fromGuest = !opening && oldUid == null;
    _uid = uid;
    _settled = _connect(uid, user!, merge: fromGuest);
  }

  Future<void> _connect(String uid, AppUser user, {required bool merge}) async {
    try {
      final account = await remote.read(uid);
      if (_uid != uid) return; // signed out meanwhile
      final pending = jsonAs<Map<String, dynamic>>(store.read(pendingKey));
      final local = {for (final k in syncedKeys) k: store.read(k)};

      Map<String, Object?> result;
      if (account == null) {
        // First time on this account: it starts with what's on the device.
        result = local;
      } else if (merge) {
        result = mergeAccountData(account: account, device: local);
      } else if (pending?['uid'] == uid) {
        // Changes made here before the app closed: keep them.
        result = local;
      } else {
        result = {for (final k in syncedKeys) k: account[k]};
      }

      _apply(result);
      await remote.write(uid, {
        for (final k in syncedKeys)
          if (result[k] != null) k: result[k],
        'displayName': user.name,
        if (user.email != null) 'email': user.email,
      }, creating: account == null);
      if (_uid == uid) store.write(pendingKey, null);
    } catch (e) {
      // Offline or refused: keep working on the device and try again on the
      // next change.
      debugPrint('Account sync: $e');
    }
  }

  void _signedOut() {
    final uid = _uid!;
    _uid = null;
    _timer?.cancel();
    // Upload anything not sent yet before clearing it from the device.
    if (store.read(pendingKey) != null) {
      unawaited(_upload(uid, {for (final k in syncedKeys) k: store.read(k)}));
    }
    final language = jsonAs<Map<String, dynamic>>(
      store.read(StoreKeys.preferences),
    )?['language'];
    _apply({
      for (final k in syncedKeys) k: null,
      StoreKeys.preferences: language == null ? null : {'language': language},
    });
    store.write(pendingKey, null);
  }

  void _onLocalWrite(String key) {
    final uid = _uid;
    if (_applying || uid == null || !syncedKeys.contains(key)) return;
    store.write(pendingKey, {'uid': uid});
    _timer?.cancel();
    _timer = Timer(delay, () {
      if (_uid != uid) return;
      unawaited(
        _upload(uid, {for (final k in syncedKeys) k: store.read(k)}).then((ok) {
          if (ok && _uid == uid) store.write(pendingKey, null);
        }),
      );
    });
  }

  Future<bool> _upload(String uid, Map<String, Object?> data) async {
    try {
      await remote.write(uid, {
        for (final e in data.entries)
          if (e.value != null) e.key: e.value,
      });
      return true;
    } catch (e) {
      debugPrint('Account sync: upload failed ($e)');
      return false;
    }
  }

  void _apply(Map<String, Object?> values) {
    _applying = true;
    try {
      for (final e in values.entries) {
        store.write(e.key, e.value);
      }
    } finally {
      _applying = false;
    }
    reloadControllers();
  }

  void dispose() {
    _timer?.cancel();
    _stopWatching();
  }
}

/// Joins a guest's data ([device]) with the account's ([account]) when they
/// sign in. Saved items, looks and searches are combined, the account's
/// first; the account's settings win over the device's.
@visibleForTesting
Map<String, Object?> mergeAccountData({
  required Map<String, Object?> account,
  required Map<String, Object?> device,
}) {
  List<dynamic> list(Object? v) => jsonAs<List<dynamic>>(v) ?? const [];

  // Saved items: account's, then the guest's new ones.
  final items = <String>[
    ...list(account[StoreKeys.savedItems]).whereType<String>(),
  ];
  for (final id in list(device[StoreKeys.savedItems]).whereType<String>()) {
    if (!items.contains(id)) items.add(id);
  }

  // Looks: the account's, then the guest's that aren't already there (same
  // pieces on the same figure). Guest looks get new ids so none collide.
  final looks = <Map<String, dynamic>>[
    ...list(account[StoreKeys.savedLooks]).whereType<Map<String, dynamic>>(),
  ];
  String sameness(Map<String, dynamic> l) =>
      '${l['figure']}|${list(l['pieces']).join(',')}';
  final seen = {for (final l in looks) sameness(l)};
  var next = 1;
  for (final l in looks) {
    final n = int.tryParse('${l['id']}'.replaceFirst('look-', '')) ?? 0;
    if (n >= next) next = n + 1;
  }
  for (final l in list(
    device[StoreKeys.savedLooks],
  ).whereType<Map<String, dynamic>>()) {
    if (seen.add(sameness(l))) looks.add({...l, 'id': 'look-${next++}'});
  }
  looks.sort(
    (a, b) => '${b['savedAt'] ?? ''}'.compareTo('${a['savedAt'] ?? ''}'),
  );

  // Searches: the guest's are the most recent.
  final searches = <String>[];
  for (final q in [
    ...list(device[StoreKeys.recentSearches]),
    ...list(account[StoreKeys.recentSearches]),
  ].whereType<String>()) {
    if (!searches.any((s) => s.toLowerCase() == q.toLowerCase())) {
      searches.add(q);
    }
  }

  return {
    StoreKeys.savedItems: items,
    StoreKeys.savedLooks: looks,
    StoreKeys.preferences:
        account[StoreKeys.preferences] ?? device[StoreKeys.preferences],
    StoreKeys.recentSearches: searches
        .take(RecentSearchesController.max)
        .toList(),
  };
}

// ── Where account data is kept ───────────────────────────────────────────────

/// Reads and writes one shopper's account data.
abstract interface class UserDataRemote {
  /// The account's data, or null if it has none yet.
  Future<Map<String, Object?>?> read(String uid);

  /// Saves [fields], leaving other fields alone. [creating] adds a
  /// `createdAt` time.
  Future<void> write(String uid, Map<String, Object?> fields, {bool creating});
}

/// Account data in Firestore: one document per shopper, `users/<uid>`.
/// firestore.rules lets only that shopper read or write it.
class FirestoreUserData implements UserDataRemote {
  FirestoreUserData(this._db);
  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      _db.collection('users').doc(uid);

  @override
  Future<Map<String, Object?>?> read(String uid) async =>
      (await _doc(uid).get()).data();

  @override
  Future<void> write(
    String uid,
    Map<String, Object?> fields, {
    bool creating = false,
  }) => _doc(uid).set({
    ...fields,
    'updatedAt': FieldValue.serverTimestamp(),
    if (creating) 'createdAt': FieldValue.serverTimestamp(),
  }, SetOptions(merge: true));
}

// ── Store that reports its changes ───────────────────────────────────────────

/// A [LocalStore] that says which key changed after each write.
class WatchedStore implements LocalStore {
  WatchedStore(this._inner);
  final LocalStore _inner;
  final _listeners = <void Function(String key)>[];

  /// Calls [listener] with the key after each write. Returns a function that
  /// stops it.
  void Function() onChange(void Function(String key) listener) {
    _listeners.add(listener);
    return () => _listeners.remove(listener);
  }

  @override
  Object? read(String key) => _inner.read(key);

  @override
  void write(String key, Object? value) {
    _inner.write(key, value);
    for (final listener in [..._listeners]) {
      listener(key);
    }
  }
}

// ── Providers ────────────────────────────────────────────────────────────────

/// Overridden in `main` with [FirestoreUserData]. Null in tests: no sync.
final userDataRemoteProvider = Provider<UserDataRemote?>((ref) => null);

/// Starts syncing. Read once, from the app's root widget.
final accountSyncProvider = Provider<AccountSync?>((ref) {
  final remote = ref.watch(userDataRemoteProvider);
  final store = ref.watch(localStoreProvider);
  if (remote == null || store is! WatchedStore) return null;
  final sync = AccountSync(
    store: store,
    remote: remote,
    reloadControllers: () => ref
      ..invalidate(savedItemsProvider)
      ..invalidate(savedLooksProvider)
      ..invalidate(preferencesProvider)
      ..invalidate(recentSearchesProvider),
  );
  ref.onDispose(sync.dispose);
  sync.onUserChanged(null, ref.read(authProvider), opening: true);
  ref.listen(authProvider, (previous, user) {
    sync.onUserChanged(previous, user);
  });
  return sync;
});
