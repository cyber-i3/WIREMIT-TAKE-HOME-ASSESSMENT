import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../core/storage/key_value_store.dart';

/// Composition root: every long-lived service is created here once and
/// handed down the tree, so tests can swap any of them for a fake.
class AppDependencies {
  AppDependencies({required this.store});

  final KeyValueStore store;

  static Future<AppDependencies> create() async {
    const secureStorage = FlutterSecureStorage();
    final store = await SecureKeyValueStore.load(secureStorage);
    return AppDependencies(store: store);
  }
}
