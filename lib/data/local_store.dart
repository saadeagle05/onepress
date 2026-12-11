import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Small key/value store that keeps the shopper's state between visits
/// (saved items, looks, settings, theme, sign-in). Values are JSON.
///
/// The app opens a [SharedPreferences]-backed store in `main`; everywhere
/// else (tests included) gets a fresh in-memory one.
abstract class LocalStore {
  Object? read(String key);
  void write(String key, Object? value);

  /// Opens the device / browser store.
  static Future<LocalStore> open() async =>
      _PrefsStore(await SharedPreferences.getInstance());
}

class MemoryStore implements LocalStore {
  final _values = <String, String>{};

  @override
  Object? read(String key) {
    final raw = _values[key];
    return raw == null ? null : jsonDecode(raw);
  }

  @override
  void write(String key, Object? value) {
    if (value == null) {
      _values.remove(key);
    } else {
      _values[key] = jsonEncode(value);
    }
  }
}

class _PrefsStore implements LocalStore {
  _PrefsStore(this._prefs);
  final SharedPreferences _prefs;

  static const _prefix = 'onepress.';

  @override
  Object? read(String key) {
    final raw = _prefs.getString('$_prefix$key');
    if (raw == null) return null;
    try {
      return jsonDecode(raw);
    } catch (_) {
      return null; // Corrupt value: start fresh rather than crash.
    }
  }

  @override
  void write(String key, Object? value) {
    if (value == null) {
      _prefs.remove('$_prefix$key');
    } else {
      _prefs.setString('$_prefix$key', jsonEncode(value));
    }
  }
}

/// Overridden in `main` with [LocalStore.open].
final localStoreProvider = Provider<LocalStore>((ref) => MemoryStore());

/// Keys, in one place so nothing collides.
abstract final class StoreKeys {
  static const theme = 'theme';
  static const user = 'user';
  static const preferences = 'preferences';
  static const savedItems = 'savedItems';
  static const savedLooks = 'savedLooks';
  static const outfit = 'outfit';
  static const recentSearches = 'recentSearches';
}

/// Reads a value of type [T] from decoded JSON, or null if the shape is off.
T? jsonAs<T>(Object? value) => value is T ? value : null;

/// Finds an enum value by name, or null.
E? enumByName<E extends Enum>(List<E> values, Object? name) {
  for (final v in values) {
    if (v.name == name) return v;
  }
  return null;
}
