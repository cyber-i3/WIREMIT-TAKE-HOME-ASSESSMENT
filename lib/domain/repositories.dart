import 'models.dart';

abstract interface class DashboardRepository {
  /// Throws [DashboardLoadException] on failure.
  Future<DashboardData> load();
}

class DashboardLoadException implements Exception {
  const DashboardLoadException(this.message);

  final String message;

  @override
  String toString() => 'DashboardLoadException: $message';
}
