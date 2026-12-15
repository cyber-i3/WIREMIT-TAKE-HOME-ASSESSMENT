import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wiremit/core/storage/key_value_store.dart';
import 'package:wiremit/features/dashboard/dashboard_cubit.dart';
import 'package:wiremit/features/dashboard/dashboard_screen.dart';
import 'package:wm_ui/wm_ui.dart';

import '../test_support.dart';

void main() {
  late FakeDashboardRepository repository;
  late InMemoryKeyValueStore store;
  late DashboardCubit cubit;

  setUp(() {
    repository = FakeDashboardRepository();
    store = InMemoryKeyValueStore();
    cubit = DashboardCubit(repository, store);
  });

  tearDown(() => cubit.close());

  Future<void> pumpDashboard(WidgetTester tester) async {
    await tester.pumpWidget(
      testApp(
        deps: testDependencies(store: store, dashboard: repository),
        dashboard: cubit,
        child: Scaffold(
          body: DashboardScreen(onSeeAllActivity: () {}, onOpenProfile: () {}),
        ),
      ),
    );
  }

  testWidgets('shows a skeleton, then the balance and greeting', (
    tester,
  ) async {
    await pumpDashboard(tester);
    expect(find.byType(WmSkeleton), findsWidgets);

    await cubit.load();
    await tester.pump();

    expect(find.byType(WmSkeleton), findsNothing);
    expect(find.text('Rudo'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Available balance, 1,240 US dollars and 50 cents'),
      findsOneWidget,
    );
    expect(find.text('Tariro M.'), findsOneWidget);
  });

  testWidgets('hiding the balance hides it and remembers the choice', (
    tester,
  ) async {
    await cubit.load();
    await pumpDashboard(tester);

    await tester.tap(find.bySemanticsLabel('Hide balance'));
    await tester.pump();

    expect(find.bySemanticsLabel('Amount hidden'), findsOneWidget);
    expect(find.bySemanticsLabel('Show balance'), findsOneWidget);
    expect(store.read('balance_hidden'), 'true');
  });

  testWidgets('shows the error state and recovers with Try again', (
    tester,
  ) async {
    repository.fail = true;
    await cubit.load();
    await pumpDashboard(tester);

    expect(find.text("We couldn't load your account"), findsOneWidget);
    expect(find.byType(WmAmountDisplay), findsNothing);

    repository.fail = false;
    await tester.tap(find.text('Try again'));
    await tester.pump();

    expect(repository.calls, 2);
    expect(find.text("We couldn't load your account"), findsNothing);
    expect(
      find.bySemanticsLabel('Available balance, 1,240 US dollars and 50 cents'),
      findsOneWidget,
    );
  });
}
