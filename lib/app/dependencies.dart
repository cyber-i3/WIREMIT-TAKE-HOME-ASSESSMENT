import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../core/debug/debug_flags.dart';
import '../core/storage/key_value_store.dart';
import '../data/mock_dashboard_repository.dart';
import '../domain/repositories.dart';

/// Composition root: every long-lived service is created here once and
/// handed down the tree, so tests can swap any of them for a fake.
class AppDependencies {
  AppDependencies({
    required this.store,
    required this.debugFlags,
    required this.dashboardRepository,
  });

  final KeyValueStore store;
  final DebugFlags debugFlags;
  final DashboardRepository dashboardRepository;

  static Future<AppDependencies> create() async {
    const secureStorage = FlutterSecureStorage();
    final store = await SecureKeyValueStore.load(secureStorage);
    final debugFlags = DebugFlags();
    return AppDependencies(
      store: store,
      debugFlags: debugFlags,
      dashboardRepository: MockDashboardRepository(
        bundle: rootBundle,
        flags: debugFlags,
      ),
    );
  }
}
