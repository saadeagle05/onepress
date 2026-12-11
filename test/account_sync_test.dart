import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onepress/data/account_sync.dart';
import 'package:onepress/data/auth.dart';
import 'package:onepress/data/local_store.dart';
import 'package:onepress/data/preferences.dart';
import 'package:onepress/data/saved.dart';
import 'package:onepress/data/search_history.dart';

/// Accounts kept in memory, like Firestore's `users/<uid>`.
class _Accounts implements UserDataRemote {
  final docs = <String, Map<String, Object?>>{};
  int writes = 0;
  bool offline = false;

  @override
  Future<Map<String, Object?>?> read(String uid) async {
    if (offline) throw Exception('offline');
    final d = docs[uid];
    return d == null ? null : {...d};
  }

  @override
  Future<void> write(
    String uid,
    Map<String, Object?> fields, {
    bool creating = false,
  }) async {
    if (offline) throw Exception('offline');
    writes++;
    docs[uid] = {...?docs[uid], ...fields};
  }
}

const _sara = AppUser(name: 'Sara', email: 'sara@example.com', uid: 'sara');

void main() {
  late _Accounts accounts;
  late MemoryStore device;

  ProviderContainer open() {
    final c = ProviderContainer(
      overrides: [
        localStoreProvider.overrideWithValue(WatchedStore(device)),
        userDataRemoteProvider.overrideWithValue(accounts),
        authBackendProvider.overrideWithValue(
          MockAuthBackend(latency: Duration.zero),
        ),
      ],
    );
    addTearDown(c.dispose);
    c.read(accountSyncProvider);
    return c;
  }

  Future<void> settle(ProviderContainer c) async {
    await c.read(accountSyncProvider)!.settled;
    await pumpEventQueue();
  }

  /// Signs Sara in the way the login screen does.
  Future<void> signIn(ProviderContainer c) async {
    c.read(authProvider.notifier).state = _sara;
    await settle(c);
  }

  setUp(() {
    accounts = _Accounts();
    device = MemoryStore();
  });

  test('a guest’s saved items join a new account', () async {
    final c = open();
    c.read(authProvider.notifier).continueAsGuest();
    c.read(savedItemsProvider.notifier).toggle('p1');
    expect(accounts.writes, 0, reason: 'guests are never uploaded');

    await signIn(c);
    expect(accounts.docs['sara']?[StoreKeys.savedItems], ['p1']);
    expect(accounts.docs['sara']?['email'], 'sara@example.com');
  });

  test('signing in combines the guest’s data with the account’s', () async {
    accounts.docs['sara'] = {
      StoreKeys.savedItems: ['p9', 'p1'],
      StoreKeys.preferences: {'language': 'turkish', 'shoeSize': '39'},
      StoreKeys.recentSearches: ['linen'],
    };
    final c = open();
    c.read(savedItemsProvider.notifier)
      ..toggle('p1')
      ..toggle('p2');
    c.read(recentSearchesProvider.notifier).add('jeans');
    await signIn(c);

    expect(c.read(savedItemsProvider), ['p9', 'p1', 'p2']);
    expect(c.read(recentSearchesProvider), ['jeans', 'linen']);
    // The account's settings win.
    expect(c.read(preferencesProvider).language, AppLanguage.turkish);
    expect(c.read(preferencesProvider).shoeSize, '39');
    expect(accounts.docs['sara']?[StoreKeys.savedItems], ['p9', 'p1', 'p2']);
  });

  test('changes while signed in are uploaded after a moment', () async {
    final c = open();
    await signIn(c);
    final before = accounts.writes;
    c.read(savedItemsProvider.notifier)
      ..toggle('p3')
      ..toggle('p4');
    c.read(preferencesProvider.notifier).setSizes(shoe: '43');
    expect(accounts.writes, before, reason: 'waits, then sends one write');
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    expect(accounts.writes, before + 1);
    expect(accounts.docs['sara']?[StoreKeys.savedItems], ['p4', 'p3']);
    expect(
      (accounts.docs['sara']?[StoreKeys.preferences] as Map)['shoeSize'],
      '43',
    );
    expect(device.read(AccountSync.pendingKey), isNull);
  });

  test('opening the app downloads changes from other devices', () async {
    // Last visit on this device: signed in, everything uploaded.
    device
      ..write(StoreKeys.user, _sara.toJson())
      ..write(StoreKeys.savedItems, ['p1']);
    // Since then, Sara saved more on her phone.
    accounts.docs['sara'] = {
      StoreKeys.savedItems: ['p7', 'p1'],
    };
    final c = open();
    await settle(c);
    expect(c.read(savedItemsProvider), ['p7', 'p1']);
  });

  test('changes this device hadn’t uploaded win when the app opens', () async {
    device
      ..write(StoreKeys.user, _sara.toJson())
      ..write(StoreKeys.savedItems, ['p5'])
      ..write(AccountSync.pendingKey, {'uid': 'sara'});
    accounts.docs['sara'] = {
      StoreKeys.savedItems: ['p1'],
    };
    final c = open();
    await settle(c);
    expect(c.read(savedItemsProvider), ['p5']);
    expect(accounts.docs['sara']?[StoreKeys.savedItems], ['p5']);
  });

  test('log out clears the account’s data but keeps the language', () async {
    accounts.docs['sara'] = {
      StoreKeys.savedItems: ['p1'],
      StoreKeys.preferences: {'language': 'arabic', 'email': 'sara@x.co'},
      StoreKeys.recentSearches: ['abaya'],
    };
    final c = open();
    await signIn(c);
    expect(c.read(savedItemsProvider), ['p1']);

    c.read(authProvider.notifier).logOut();
    await pumpEventQueue();
    expect(c.read(savedItemsProvider), isEmpty);
    expect(c.read(recentSearchesProvider), isEmpty);
    expect(c.read(preferencesProvider).language, AppLanguage.arabic);
    expect(c.read(preferencesProvider).email, isNull);
    // The account still has it for next time.
    expect(accounts.docs['sara']?[StoreKeys.savedItems], ['p1']);
  });

  test('offline sign in keeps working on the device', () async {
    accounts.offline = true;
    final c = open();
    c.read(savedItemsProvider.notifier).toggle('p1');
    await signIn(c);
    expect(c.read(savedItemsProvider), ['p1']);
    expect(c.read(authProvider)?.uid, 'sara');
  });

  test('without an account store (tests, sample mode) nothing syncs', () {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    expect(c.read(accountSyncProvider), isNull);
  });

  group('merging looks', () {
    Map<String, Object?> look(String id, List<String> pieces, String at) => {
      'id': id,
      'name': 'Look',
      'pieces': pieces,
      'figure': 'woman',
      'savedAt': at,
    };

    test('guest looks get new ids, duplicates are dropped', () {
      final merged = mergeAccountData(
        account: {
          StoreKeys.savedLooks: [look('look-1', ['p1', 'p2'], '2026-12-01')],
        },
        device: {
          StoreKeys.savedLooks: [
            look('look-1', ['p3'], '2026-12-02'),
            look('look-2', ['p1', 'p2'], '2026-12-03'),
          ],
        },
      );
      final looks = merged[StoreKeys.savedLooks]! as List;
      expect([for (final l in looks) (l as Map)['id']], ['look-2', 'look-1']);
      expect((looks.first as Map)['pieces'], ['p3']);
    });
  });

  test('FirestoreUserData reads and writes users/<uid>', () async {
    final db = FakeFirebaseFirestore();
    final remote = FirestoreUserData(db);
    expect(await remote.read('sara'), isNull);
    await remote.write('sara', {
      StoreKeys.savedItems: ['p1'],
    }, creating: true);
    await remote.write('sara', {'displayName': 'Sara'});
    final doc = await remote.read('sara');
    expect(doc?[StoreKeys.savedItems], ['p1']);
    expect(doc?['displayName'], 'Sara');
    expect(doc?.containsKey('createdAt'), isTrue);
  });
}
