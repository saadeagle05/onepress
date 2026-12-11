import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'local_store.dart';

/// The shopper's last few searches, newest first, kept between visits.
class RecentSearchesController extends Notifier<List<String>> {
  static const max = 6;

  @override
  List<String> build() {
    final store = ref.watch(localStoreProvider);
    listenSelf((_, list) => store.write(StoreKeys.recentSearches, list));
    final raw = jsonAs<List<dynamic>>(store.read(StoreKeys.recentSearches));
    return [
      for (final q in raw ?? const [])
        if (q is String && q.trim().isNotEmpty) q.trim(),
    ].take(max).toList();
  }

  /// Puts [query] first. Repeats (in any letter case) move to the front.
  void add(String query) {
    final q = query.trim();
    if (q.isEmpty) return;
    final rest = state.where((s) => s.toLowerCase() != q.toLowerCase());
    final next = [q, ...rest].take(max).toList();
    if (next.join('\n') != state.join('\n')) state = next;
  }

  void remove(String query) => state = state.where((s) => s != query).toList();

  void clear() => state = const [];
}

final recentSearchesProvider =
    NotifierProvider<RecentSearchesController, List<String>>(
      RecentSearchesController.new,
    );
