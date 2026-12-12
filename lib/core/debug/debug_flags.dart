import 'package:flutter/foundation.dart';

/// Switches that make the mocks fail, so error states can be demonstrated.
/// They live in memory only and reset on every launch.
class DebugFlags extends ChangeNotifier {
  bool _failDashboard = false;
  bool _failLiveness = false;

  bool get failDashboard => _failDashboard;
  bool get failLiveness => _failLiveness;

  set failDashboard(bool value) {
    if (value == _failDashboard) return;
    _failDashboard = value;
    notifyListeners();
  }

  set failLiveness(bool value) {
    if (value == _failLiveness) return;
    _failLiveness = value;
    notifyListeners();
  }
}
