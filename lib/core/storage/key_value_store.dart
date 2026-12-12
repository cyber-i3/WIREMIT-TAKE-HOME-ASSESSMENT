import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Stores small user preferences (theme, hidden balance, statuses).
abstract interface class KeyValueStore {
  String? read(String key);

  Future<void> write(String key, String? value);
}

/// Uses flutter_secure_storage, which we need anyway for the image key,
/// so there's no need for shared_preferences as well.
class SecureKeyValueStore implements KeyValueStore {
  SecureKeyValueStore._(this._storage, this._cache);

  static const _prefix = 'pref.';

  final FlutterSecureStorage _storage;
  final Map<String, String> _cache;

  /// Reads everything once at startup so later reads are sync.
  static Future<SecureKeyValueStore> load(FlutterSecureStorage storage) async {
    Map<String, String> all;
    try {
      all = await storage.readAll();
    } on Exception {
      // Don't block startup on a broken store, just use defaults.
      all = const {};
    }
    final prefs = <String, String>{
      for (final entry in all.entries)
        if (entry.key.startsWith(_prefix))
          entry.key.substring(_prefix.length): entry.value,
    };
    return SecureKeyValueStore._(storage, prefs);
  }

  @override
  String? read(String key) => _cache[key];

  @override
  Future<void> write(String key, String? value) async {
    if (value == null) {
      _cache.remove(key);
      await _storage.delete(key: '$_prefix$key');
    } else {
      _cache[key] = value;
      await _storage.write(key: '$_prefix$key', value: value);
    }
  }
}

/// For tests.
class InMemoryKeyValueStore implements KeyValueStore {
  InMemoryKeyValueStore([Map<String, String>? initial])
    : _values = {...?initial};

  final Map<String, String> _values;

  @override
  String? read(String key) => _values[key];

  @override
  Future<void> write(String key, String? value) async {
    if (value == null) {
      _values.remove(key);
    } else {
      _values[key] = value;
    }
  }
}
