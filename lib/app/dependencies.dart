import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../core/auth/authenticator.dart';
import '../core/debug/debug_flags.dart';
import '../core/permissions/camera_permission.dart';
import '../core/security/secure_image_store.dart';
import '../core/storage/key_value_store.dart';
import '../data/mock_card_repository.dart';
import '../data/mock_check_detector.dart';
import '../data/mock_dashboard_repository.dart';
import '../data/mock_identity_repository.dart';
import '../data/mock_wallet_provisioner.dart';
import '../domain/liveness.dart';
import '../domain/models.dart';
import '../domain/repositories.dart';

/// Creates the app's services once. Tests build their own with fakes.
class AppDependencies {
  AppDependencies({
    required this.store,
    required this.debugFlags,
    required this.dashboardRepository,
    required this.cardRepository,
    required this.walletProvisioner,
    required this.authenticator,
    required this.cameraPermission,
    required this.imageStore,
    required this.identityRepository,
    required this.checkDetector,
    this.firstDashboardLoad,
  });

  final KeyValueStore store;
  final DebugFlags debugFlags;
  final DashboardRepository dashboardRepository;
  final CardRepository cardRepository;
  final WalletProvisioner walletProvisioner;
  final Authenticator authenticator;
  final CameraPermission cameraPermission;
  final SecureImageStore imageStore;
  final IdentityRepository identityRepository;
  final CheckDetector checkDetector;

  /// The dashboard load started at launch, see [create].
  final Future<DashboardData>? firstDashboardLoad;

  static Future<AppDependencies> create() async {
    final debugFlags = DebugFlags();
    final dashboardRepository = MockDashboardRepository(
      bundle: rootBundle,
      flags: debugFlags,
    );
    // Reading secure storage takes over a second on a cold start. The
    // dashboard doesn't need it, so start loading the data now instead of
    // after it. The cubit picks this load up when the app starts.
    final firstDashboardLoad = dashboardRepository.load();
    // If it fails before the cubit is listening, that's handled there; this
    // only stops Dart reporting the error as unhandled in the meantime.
    firstDashboardLoad.ignore();

    const secureStorage = FlutterSecureStorage();
    final store = await SecureKeyValueStore.load(secureStorage);
    // App-private temp folder; files in it are encrypted anyway.
    final imageStore = AesGcmImageStore(
      storage: secureStorage,
      directory: Directory('${Directory.systemTemp.path}/identity'),
    );
    // Leftovers from a session that was killed mid-flow.
    await imageStore.deleteAll();
    return AppDependencies(
      store: store,
      debugFlags: debugFlags,
      dashboardRepository: dashboardRepository,
      cardRepository: MockCardRepository(),
      walletProvisioner: MockWalletProvisioner(flags: debugFlags),
      authenticator: LocalAuthenticator(),
      cameraPermission: DeviceCameraPermission(),
      imageStore: imageStore,
      identityRepository: MockIdentityRepository(),
      checkDetector: MockCheckDetector(flags: debugFlags),
      firstDashboardLoad: firstDashboardLoad,
    );
  }
}
