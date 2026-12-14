import 'package:flutter/foundation.dart';

/// Debug switches to make the mocks fail. Not persisted.
class DebugFlags extends ChangeNotifier {
  bool _failDashboard = false;
  bool _failLiveness = false;
  bool _cardNotEligible = false;

  bool get failDashboard => _failDashboard;
  bool get failLiveness => _failLiveness;
  bool get cardNotEligible => _cardNotEligible;

  set failDashboard(bool value) {
    _failDashboard = value;
    notifyListeners();
  }

  set failLiveness(bool value) {
    _failLiveness = value;
    notifyListeners();
  }

  set cardNotEligible(bool value) {
    _cardNotEligible = value;
    notifyListeners();
  }
}
