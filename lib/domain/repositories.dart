import 'models.dart';

/// Screens and cubits depend on these interfaces only. Today the
/// implementations are mocks; a real API client would replace them without
/// touching the UI.
abstract interface class DashboardRepository {
  /// Throws [DashboardLoadException] when the data cannot be loaded.
  Future<DashboardData> load();
}

class DashboardLoadException implements Exception {
  const DashboardLoadException(this.message);

  final String message;

  @override
  String toString() => 'DashboardLoadException: $message';
}
