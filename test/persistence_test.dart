import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onepress/app/theme.dart';
import 'package:onepress/data/auth.dart';
import 'package:onepress/data/local_store.dart';
import 'package:onepress/data/models/garment.dart';
import 'package:onepress/data/models/store.dart';
import 'package:onepress/data/outfit_state.dart';
import 'package:onepress/data/preferences.dart';
import 'package:onepress/data/providers.dart';
import 'package:onepress/data/saved.dart';

/// A "reload" is a new container over the same store.
ProviderContainer _open(LocalStore store) {
  final c = ProviderContainer(
    overrides: [localStoreProvider.overrideWithValue(store)],
  );
  addTearDown(c.dispose);
  return c;
}

void main() {
  test('first launch uses the defaults', () {
    final c = _open(MemoryStore());
    expect(c.read(authProvider), isNull);
    expect(c.read(themeModeProvider), ThemeMode.light);
    // No demo picks: the Saved tab starts empty.
    expect(c.read(savedItemsProvider), isEmpty);
    expect(c.read(savedLooksProvider), isEmpty);
  });

  test('state survives a reload', () async {
    final store = MemoryStore();
    final before = _open(store);
    await before.read(productsProvider.future);
    final lookup = before.read(productLookupProvider);
    final top = lookup('p120')!;

    before.read(authProvider.notifier).state = const AppUser(
      name: 'Layla',
      email: 'layla@example.com',
    );
    before.read(themeModeProvider.notifier).setDark(true);
    before.read(savedItemsProvider.notifier).toggle('p49');
    final prefs = before.read(preferencesProvider.notifier);
    prefs.toggleStore(Store.shein);
    prefs.setSizes(clothing: 'L', shoe: '43');
    final builder = before.read(outfitBuilderProvider.notifier);
    if (top.isGarment) builder.wear(top);
    builder.setSkinTone(SkinTone.deep);
    final look = before
        .read(savedLooksProvider.notifier)
        .save(before.read(outfitBuilderProvider).outfit, SkinTone.deep);

    final after = _open(store);
    await after.read(productsProvider.future);
    expect(after.read(authProvider)?.email, 'layla@example.com');
    expect(after.read(themeModeProvider), ThemeMode.dark);
    expect(after.read(savedItemsProvider), ['p49']);
    expect(
      after.read(preferencesProvider).stores,
      isNot(contains(Store.shein)),
    );
    expect(after.read(preferencesProvider).clothingSize, 'L');
    expect(after.read(outfitBuilderProvider).skinTone, SkinTone.deep);
    expect(
      after.read(outfitBuilderProvider).outfit,
      before.read(outfitBuilderProvider).outfit,
    );
    if (!look.outfit.isEmpty) {
      final looks = after.read(savedLooksProvider);
      expect(looks.single.id, look.id);
      expect(looks.single.outfit, look.outfit);
      // New looks don't reuse an id.
      final next = after
          .read(savedLooksProvider.notifier)
          .save(look.outfit, SkinTone.light);
      expect(next.id, isNot(look.id));
    }
  });

  test('saved looks and the model wait for the catalogue', () async {
    final store = MemoryStore();
    final first = _open(store);
    await first.read(productsProvider.future);
    final top = first.read(productLookupProvider)('p120')!;
    first.read(outfitBuilderProvider.notifier).wear(top);
    final look = first
        .read(savedLooksProvider.notifier)
        .save(first.read(outfitBuilderProvider).outfit, SkinTone.deep);
    expect(look.outfit.isEmpty, isFalse);

    // A reload: before the products arrive nothing can be rebuilt...
    final reload = _open(store);
    expect(reload.read(savedLooksProvider), isEmpty);
    expect(reload.read(outfitBuilderProvider).outfit.isEmpty, isTrue);
    // ...and a change made meanwhile must not save over the stored pieces.
    reload.read(outfitBuilderProvider.notifier).setSkinTone(SkinTone.light);
    expect((store.read(StoreKeys.savedLooks) as List), hasLength(1));

    await reload.read(productsProvider.future);
    expect(reload.read(savedLooksProvider).single.outfit, look.outfit);
    expect(reload.read(outfitBuilderProvider).outfit, look.outfit);
    expect(reload.read(outfitBuilderProvider).skinTone, SkinTone.light);
  });

  test('logging out is remembered', () {
    final store = MemoryStore();
    final c = _open(store);
    c.read(authProvider.notifier).continueAsGuest();
    c.read(authProvider.notifier).logOut();
    expect(_open(store).read(authProvider), isNull);
  });

  test('bad saved data falls back to defaults', () {
    final store = MemoryStore()
      ..write(StoreKeys.theme, 42)
      ..write(StoreKeys.preferences, {
        'stores': ['nope'],
        'clothingSize': 'XXXL',
      })
      ..write(StoreKeys.savedLooks, [
        {
          'id': 'look-1',
          'pieces': ['missing'],
        },
      ]);
    final c = _open(store);
    expect(c.read(themeModeProvider), ThemeMode.light);
    expect(c.read(preferencesProvider).stores, Store.values.toSet());
    expect(c.read(preferencesProvider).clothingSize, 'M');
    expect(c.read(savedLooksProvider), isEmpty);
  });
}
