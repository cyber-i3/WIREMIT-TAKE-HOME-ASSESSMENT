import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wiremit/core/storage/key_value_store.dart';
import 'package:wiremit/features/dashboard/dashboard_cubit.dart';
import 'package:wiremit/features/wallet/wallet_flow_screen.dart';

import '../test_support.dart';

// The mock's delays are zero, but each await still needs a tick.
// pumpAndSettle would wait on the resend countdown and cursor blink.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 1));
  }
}

void main() {
  late InMemoryKeyValueStore store;
  late DashboardCubit dashboard;

  setUp(() async {
    store = InMemoryKeyValueStore();
    final repository = FakeDashboardRepository();
    dashboard = DashboardCubit(repository, store);
    await dashboard.load();
  });

  tearDown(() => dashboard.close());

  Future<void> pumpFlow(WidgetTester tester) async {
    await tester.pumpWidget(
      testApp(
        deps: testDependencies(
          store: store,
          dashboard: FakeDashboardRepository(),
        ),
        dashboard: dashboard,
        child: const WalletFlowScreen(),
      ),
    );
    // Eligibility check and sending the code.
    await settle(tester);
  }

  Future<void> enterCode(WidgetTester tester, String code) async {
    await tester.enterText(find.byType(TextField), code);
    await tester.pump();
  }

  testWidgets('a wrong code shows an error, the right one adds the card', (
    tester,
  ) async {
    await pumpFlow(tester);
    expect(find.text('Confirm it’s you'), findsOneWidget);
    expect(
      find.text('We sent a 6-digit code to +263 77 *** 4567.'),
      findsOneWidget,
    );

    await tester.tap(find.byType(Checkbox));
    await enterCode(tester, '000000');
    await tester.tap(find.text('Verify and add card'));
    await settle(tester);

    expect(find.text('That code didn’t work. 2 tries left.'), findsOneWidget);

    await enterCode(tester, '123456');
    await tester.tap(find.text('Verify and add card'));
    await settle(tester);

    expect(find.text('Card added to Google Wallet'), findsOneWidget);
    expect(store.read('wallet_status'), 'googleWallet');
  });

  testWidgets('the button stays disabled until the terms are accepted', (
    tester,
  ) async {
    await pumpFlow(tester);
    await enterCode(tester, '123456');
    await tester.tap(find.text('Verify and add card'));
    await settle(tester);

    // Still on the code screen.
    expect(find.text('Confirm it’s you'), findsOneWidget);
  });
}
