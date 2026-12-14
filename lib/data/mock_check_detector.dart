import '../core/debug/debug_flags.dart';
import '../domain/liveness.dart';

/// Pretends each pose was held for [hold]. With the debug switch on, every
/// check after "look straight" fails, so the second check always fails.
class MockCheckDetector implements CheckDetector {
  MockCheckDetector({
    required this.flags,
    this.hold = const Duration(milliseconds: 2500),
  });

  final DebugFlags flags;
  final Duration hold;

  @override
  Future<bool> detect(LivenessCheck check) async {
    await Future<void>.delayed(hold);
    return !(flags.failLiveness && check != LivenessCheck.lookStraight);
  }
}
