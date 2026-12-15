import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wiremit/app/dependencies.dart';
import 'package:wiremit/core/auth/authenticator.dart';
import 'package:wiremit/core/debug/debug_flags.dart';
import 'package:wiremit/core/permissions/camera_permission.dart';
import 'package:wiremit/core/security/secure_image_store.dart';
import 'package:wiremit/core/storage/key_value_store.dart';
import 'package:wiremit/data/mock_card_repository.dart';
import 'package:wiremit/data/mock_wallet_provisioner.dart';
import 'package:wiremit/domain/liveness.dart';
import 'package:wiremit/domain/models.dart';
import 'package:wiremit/domain/repositories.dart';
import 'package:wiremit/features/account/account_status_cubit.dart';
import 'package:wiremit/features/dashboard/dashboard_cubit.dart';
import 'package:wm_ui/wm_ui.dart';

DashboardData sampleDashboard() => DashboardData(
  customer: const Customer(id: 'cus_0001', firstName: 'Rudo', lastName: 'Moyo'),
  balance: const Money(124050, 'USD'),
  card: const PaymentCard(
    id: 'card_0001',
    brand: 'visa',
    last4: '4417',
    expiryMonth: 8,
    expiryYear: 2029,
    holderName: 'Rudo Moyo',
    status: CardStatus.active,
  ),
  activity: [
    Activity(
      id: 'act_0001',
      title: 'Tariro M.',
      kind: ActivityKind.sent,
      amount: const Money(-10000, 'USD'),
      status: ActivityStatus.pending,
      occurredAt: DateTime.now().subtract(const Duration(hours: 1)),
    ),
  ],
);

/// Returns [sampleDashboard] straight away, or fails while [fail] is true.
class FakeDashboardRepository implements DashboardRepository {
  bool fail = false;
  int calls = 0;

  @override
  Future<DashboardData> load() async {
    calls++;
    if (fail) throw const DashboardLoadException('test');
    return sampleDashboard();
  }
}

// Not used by the screens under test.
class _NoAuthenticator implements Authenticator {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _NoCameraPermission implements CameraPermission {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _NoImageStore implements SecureImageStore {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _NoIdentityRepository implements IdentityRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _NoCheckDetector implements CheckDetector {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

AppDependencies testDependencies({
  required KeyValueStore store,
  required DashboardRepository dashboard,
}) {
  final flags = DebugFlags();
  return AppDependencies(
    store: store,
    debugFlags: flags,
    dashboardRepository: dashboard,
    cardRepository: MockCardRepository(),
    walletProvisioner: MockWalletProvisioner(
      flags: flags,
      delay: Duration.zero,
    ),
    authenticator: _NoAuthenticator(),
    cameraPermission: _NoCameraPermission(),
    imageStore: _NoImageStore(),
    identityRepository: _NoIdentityRepository(),
    checkDetector: _NoCheckDetector(),
  );
}

/// Puts [child] under the same providers and theme the app uses.
Widget testApp({
  required AppDependencies deps,
  required DashboardCubit dashboard,
  required Widget child,
  ThemeMode themeMode = ThemeMode.light,
}) {
  return RepositoryProvider.value(
    value: deps,
    child: MultiBlocProvider(
      providers: [
        BlocProvider.value(value: dashboard),
        BlocProvider(create: (_) => AccountStatusCubit(deps.store)),
      ],
      child: MaterialApp(
        theme: WmTheme.light(),
        darkTheme: WmTheme.dark(),
        themeMode: themeMode,
        home: child,
      ),
    ),
  );
}

/// Golden tests use the real font; the test default draws boxes.
Future<void> loadPoppins() async {
  final loader = FontLoader('packages/wm_ui/Poppins');
  for (final weight in ['Regular', 'Medium', 'SemiBold']) {
    loader.addFont(
      rootBundle.load('packages/wm_ui/assets/fonts/Poppins-$weight.ttf'),
    );
  }
  await loader.load();
}
