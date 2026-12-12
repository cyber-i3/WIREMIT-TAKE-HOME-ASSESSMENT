import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Small key-value store for user preferences (theme, hidden balance,
/// wallet and identity status).
///
/// Values are cached in memory after [SecureKeyValueStore.load], so reads are
/// synchronous and screens never wait on a platform channel to build.
abstract interface class KeyValueStore {
  String? read(String key);

  Future<void> write(String key, String? value);
}

/// Adapter over `flutter_secure_storage` (Keychain on iOS, Keystore-backed
/// AES-GCM on Android). We already need secure storage for the image
/// encryption key, so preferences live there too instead of adding
/// `shared_preferences` as another dependency.
class SecureKeyValueStore implements KeyValueStore {
  SecureKeyValueStore._(this._storage, this._cache);

  static const _prefix = 'pref.';

  final FlutterSecureStorage _storage;
  final Map<String, String> _cache;

  /// Reads every preference in one platform call at startup.
  static Future<SecureKeyValueStore> load(FlutterSecureStorage storage) async {
    Map<String, String> all;
    try {
      all = await storage.readAll();
    } on Exception {
      // A corrupted store must not stop the app from starting; fall back to
      // defaults and let the next write repair it.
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

/// In-memory store used by tests and as a fallback.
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
