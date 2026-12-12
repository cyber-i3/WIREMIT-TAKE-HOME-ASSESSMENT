import 'package:flutter/foundation.dart';

/// Debug switches to make the mocks fail. Not persisted.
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
