import 'dart:async';
import 'dart:math';

enum LivenessCheck { lookStraight, blink, turnLeft, turnRight, smile }

enum LivenessFailure { checkFailed, timedOut }

/// Decides whether the customer did what a check asked. The real one would
/// use face detection; this app uses a mock.
abstract interface class CheckDetector {
  /// Completes with true when the pose was held, false when it failed.
  Future<bool> detect(LivenessCheck check);
}

/// Runs the checks one after another.
class LivenessSession {
  LivenessSession({
    required this.checks,
    required this.detector,
    this.timeout = const Duration(seconds: 10),
  });

  /// "Look straight" first (it's the easy one), the rest shuffled so the
  /// order can't be predicted or replayed from a video.
  factory LivenessSession.random({
    required CheckDetector detector,
    Random? random,
    Duration timeout = const Duration(seconds: 10),
  }) {
    final rest = [
      LivenessCheck.blink,
      LivenessCheck.turnLeft,
      LivenessCheck.turnRight,
      LivenessCheck.smile,
    ]..shuffle(random ?? Random());
    return LivenessSession(
      checks: [LivenessCheck.lookStraight, ...rest],
      detector: detector,
      timeout: timeout,
    );
  }

  final List<LivenessCheck> checks;
  final CheckDetector detector;
  final Duration timeout;

  /// Runs every check. Returns null when all passed, otherwise why it failed.
  /// [onStart] and [onPassed] let the UI follow along.
  Future<LivenessFailure?> run({
    void Function(int index)? onStart,
    void Function(int index)? onPassed,
  }) async {
    for (var i = 0; i < checks.length; i++) {
      onStart?.call(i);
      final bool passed;
      try {
        passed = await detector.detect(checks[i]).timeout(timeout);
      } on TimeoutException {
        return LivenessFailure.timedOut;
      }
      if (!passed) return LivenessFailure.checkFailed;
      onPassed?.call(i);
    }
    return null;
  }
}
