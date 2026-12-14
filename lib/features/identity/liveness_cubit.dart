import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/liveness.dart';

enum LivenessPhase { ready, running, passed, failed }

@immutable
class LivenessState {
  const LivenessState({
    this.phase = LivenessPhase.ready,
    this.checks = const [],
    this.current = 0,
    this.passed = 0,
    this.failure,
  });

  final LivenessPhase phase;
  final List<LivenessCheck> checks;

  /// Index of the check being shown.
  final int current;

  /// How many checks have passed so far.
  final int passed;
  final LivenessFailure? failure;

  double get progress => checks.isEmpty ? 0 : passed / checks.length;

  LivenessCheck? get currentCheck =>
      phase == LivenessPhase.running ? checks[current] : null;
}

class LivenessCubit extends Cubit<LivenessState> {
  LivenessCubit({required this.createSession}) : super(const LivenessState());

  /// A new session (and a new random order) for every attempt.
  final LivenessSession Function() createSession;

  Future<void> start() async {
    if (state.phase == LivenessPhase.running) return;
    final session = createSession();
    emit(LivenessState(phase: LivenessPhase.running, checks: session.checks));
    final failure = await session.run(
      onStart: (i) => _emit(
        LivenessState(
          phase: LivenessPhase.running,
          checks: session.checks,
          current: i,
          passed: i,
        ),
      ),
      onPassed: (i) => _emit(
        LivenessState(
          phase: LivenessPhase.running,
          checks: session.checks,
          current: i,
          passed: i + 1,
        ),
      ),
    );
    _emit(
      LivenessState(
        phase: failure == null ? LivenessPhase.passed : LivenessPhase.failed,
        checks: session.checks,
        current: state.current,
        passed: state.passed,
        failure: failure,
      ),
    );
  }

  /// Back to the start screen after a failure.
  void reset() => emit(const LivenessState());

  // The screen may close while a check is still running.
  void _emit(LivenessState next) {
    if (!isClosed) emit(next);
  }
}
