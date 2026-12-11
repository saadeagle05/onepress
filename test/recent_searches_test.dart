import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onepress/data/local_store.dart';
import 'package:onepress/data/search_history.dart';

ProviderContainer _open(LocalStore store) {
  final c = ProviderContainer(
    overrides: [localStoreProvider.overrideWithValue(store)],
  );
  addTearDown(c.dispose);
  return c;
}

void main() {
  test('recent searches: newest first, no repeats, capped, kept', () {
    final store = MemoryStore();
    final c = _open(store);
    final n = c.read(recentSearchesProvider.notifier);
    for (final q in [
      'shirt',
      'boots',
      '  ',
      'SHIRT',
      'a',
      'b',
      'c',
      'd',
      'e',
    ]) {
      n.add(q);
    }
    expect(c.read(recentSearchesProvider), ['e', 'd', 'c', 'b', 'a', 'SHIRT']);

    final again = _open(store);
    expect(again.read(recentSearchesProvider).first, 'e');
    again.read(recentSearchesProvider.notifier).remove('e');
    expect(again.read(recentSearchesProvider).first, 'd');
    again.read(recentSearchesProvider.notifier).clear();
    expect(_open(store).read(recentSearchesProvider), isEmpty);
  });
}
