import 'package:flutter_test/flutter_test.dart';
import 'package:wiremit/core/storage/key_value_store.dart';
import 'package:wiremit/domain/models.dart';
import 'package:wiremit/domain/repositories.dart';
import 'package:wiremit/features/dashboard/dashboard_cubit.dart';

import '../test_support.dart';

void main() {
  late FakeDashboardRepository repository;
  late DashboardCubit cubit;

  setUp(() {
    repository = FakeDashboardRepository();
    cubit = DashboardCubit(repository, InMemoryKeyValueStore());
  });

  tearDown(() => cubit.close());

  test('uses the load started at launch instead of starting another', () async {
    await cubit.load(started: Future.value(sampleDashboard()));
    expect(cubit.state.status, LoadStatus.ready);
    expect(repository.calls, 0);
  });

  test('a launch load that failed early still shows the error state', () async {
    // Same as AppDependencies.create: the failure happens before the cubit
    // is listening, and ignore() keeps it from being reported as unhandled.
    final started = Future<DashboardData>.error(
      const DashboardLoadException('test'),
    )..ignore();
    await Future<void>.delayed(Duration.zero);

    await cubit.load(started: started);
    expect(cubit.state.status, LoadStatus.failure);
  });

  test('Try again starts a fresh load', () async {
    await cubit.load();
    expect(repository.calls, 1);
    expect(cubit.state.status, LoadStatus.ready);
  });
}
