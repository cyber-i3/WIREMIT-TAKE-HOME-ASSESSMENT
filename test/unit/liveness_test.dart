import 'dart:async';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:wiremit/domain/liveness.dart';

/// Answers each check from a script. A missing answer never completes,
/// which is how a timeout looks.
class _ScriptedDetector implements CheckDetector {
  _ScriptedDetector(this.answers);

  final Map<LivenessCheck, bool> answers;
  final asked = <LivenessCheck>[];

  @override
  Future<bool> detect(LivenessCheck check) {
    asked.add(check);
    final answer = answers[check];
    if (answer == null) return Completer<bool>().future;
    return Future.value(answer);
  }
}

const _all = {
  LivenessCheck.lookStraight: true,
  LivenessCheck.blink: true,
  LivenessCheck.turnLeft: true,
  LivenessCheck.turnRight: true,
  LivenessCheck.smile: true,
};

void main() {
  group('LivenessSession.random', () {
    test('starts with look straight and includes every check once', () {
      final session = LivenessSession.random(
        detector: _ScriptedDetector(_all),
        random: Random(1),
      );
      expect(session.checks.first, LivenessCheck.lookStraight);
      expect(session.checks.toSet(), LivenessCheck.values.toSet());
      expect(session.checks.length, LivenessCheck.values.length);
    });

    test('order changes between sessions', () {
      final orders = {
        for (var seed = 0; seed < 20; seed++)
          LivenessSession.random(
            detector: _ScriptedDetector(_all),
            random: Random(seed),
          ).checks.join(','),
      };
      expect(orders.length, greaterThan(1));
    });
  });

  group('LivenessSession.run', () {
    test('passes when every check passes, in order', () async {
      final detector = _ScriptedDetector(_all);
      final session = LivenessSession(
        checks: LivenessCheck.values,
        detector: detector,
      );
      final started = <int>[];
      final passed = <int>[];

      final result = await session.run(
        onStart: started.add,
        onPassed: passed.add,
      );

      expect(result, isNull);
      expect(detector.asked, LivenessCheck.values);
      expect(started, [0, 1, 2, 3, 4]);
      expect(passed, [0, 1, 2, 3, 4]);
    });

    test('stops at the first failed check', () async {
      final detector = _ScriptedDetector({..._all, LivenessCheck.blink: false});
      final session = LivenessSession(
        checks: LivenessCheck.values,
        detector: detector,
      );
      final passed = <int>[];

      final result = await session.run(onPassed: passed.add);

      expect(result, LivenessFailure.checkFailed);
      expect(passed, [0]);
      expect(detector.asked, [LivenessCheck.lookStraight, LivenessCheck.blink]);
    });

    test('times out when a check never finishes', () async {
      final detector = _ScriptedDetector({LivenessCheck.lookStraight: true});
      final session = LivenessSession(
        checks: LivenessCheck.values,
        detector: detector,
        timeout: const Duration(milliseconds: 20),
      );

      final result = await session.run();

      expect(result, LivenessFailure.timedOut);
      expect(detector.asked, [LivenessCheck.lookStraight, LivenessCheck.blink]);
    });
  });
}
