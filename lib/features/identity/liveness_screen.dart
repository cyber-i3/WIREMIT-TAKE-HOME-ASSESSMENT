import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../app/dependencies.dart';
import '../../app/routes.dart';
import '../../core/media/placeholder_image.dart';
import '../../domain/liveness.dart';
import 'camera_area.dart';
import 'identity_camera.dart';
import 'identity_flow_cubit.dart';
import 'liveness_cubit.dart';

/// Screen 5 and, when a check fails, "Liveness failed".
class LivenessScreen extends StatelessWidget {
  const LivenessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final detector = context.read<AppDependencies>().checkDetector;
    return BlocProvider(
      create: (_) => LivenessCubit(
        createSession: () => LivenessSession.random(detector: detector),
      ),
      child: const _LivenessView(),
    );
  }
}

class _LivenessView extends StatefulWidget {
  const _LivenessView();

  @override
  State<_LivenessView> createState() => _LivenessViewState();
}

class _LivenessViewState extends State<_LivenessView> {
  late final IdentityCamera _camera = IdentityCamera(
    permission: context.read<AppDependencies>().cameraPermission,
    lens: CameraLensDirection.front,
  );
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _camera.init();
    _lifecycle = AppLifecycleListener(
      onInactive: _camera.pause,
      onResume: _camera.recheck,
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _camera.dispose();
    super.dispose();
  }

  Future<void> _onPassed() async {
    final identity = context.read<IdentityFlowCubit>();
    final navigator = Navigator.of(context);
    final selfie = await _camera.capture() ?? await placeholderPhoto('Selfie');
    await _camera.pause();
    await identity.addSelfie(selfie);
    if (mounted) await navigator.pushReplacementNamed(AppRoutes.identityReview);
  }

  // Release the front camera before leaving, so the document screen can
  // open the back camera again straight away.
  Future<void> _close() async {
    final navigator = Navigator.of(context);
    await _camera.pause();
    navigator.pop();
  }

  void _announce(String message) => SemanticsService.sendAnnouncement(
    View.of(context),
    message,
    TextDirection.ltr,
  );

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        // Read each new prompt out for screen reader users.
        BlocListener<LivenessCubit, LivenessState>(
          listenWhen: (before, after) =>
              after.currentCheck != null &&
              (before.current != after.current || before.phase != after.phase),
          listener: (context, state) =>
              _announce(promptFor(state.currentCheck!)),
        ),
        // A light tap each time a check passes.
        BlocListener<LivenessCubit, LivenessState>(
          listenWhen: (before, after) => after.passed > before.passed,
          listener: (_, _) => HapticFeedback.lightImpact(),
        ),
        BlocListener<LivenessCubit, LivenessState>(
          listenWhen: (before, after) => before.phase != after.phase,
          listener: (context, state) {
            if (state.phase == LivenessPhase.passed) {
              HapticFeedback.mediumImpact();
              _announce('All checks passed');
              _onPassed();
            } else if (state.phase == LivenessPhase.failed) {
              _announce('We couldn’t confirm it’s you. Here’s what to try.');
            }
          },
        ),
      ],
      child: BlocBuilder<LivenessCubit, LivenessState>(
        builder: (context, state) => PopScope(
          // System back goes through _close too.
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _close();
          },
          child: Scaffold(
            appBar: AppBar(
              automaticallyImplyLeading: false,
              title: const Text('Selfie check'),
              actions: [
                WmIconButton(
                  glyph: WmIconGlyph.close,
                  semanticLabel: 'Close selfie check',
                  onPressed: _close,
                ),
              ],
            ),
            body: SafeArea(
              child: state.phase == LivenessPhase.failed
                  ? _FailedBody(
                      failure: state.failure!,
                      onRetry: context.read<LivenessCubit>().reset,
                      onClose: _close,
                    )
                  : _CheckBody(camera: _camera, state: state),
            ),
          ),
        ),
      ),
    );
  }
}

String promptFor(LivenessCheck check) => switch (check) {
  LivenessCheck.lookStraight => 'Look straight at the camera',
  LivenessCheck.blink => 'Blink slowly',
  LivenessCheck.turnLeft => 'Turn your head slowly to the left',
  LivenessCheck.turnRight => 'Turn your head slowly to the right',
  LivenessCheck.smile => 'Smile',
};

String _tagFor(LivenessCheck check) => switch (check) {
  LivenessCheck.lookStraight => 'Look straight',
  LivenessCheck.blink => 'Blink',
  LivenessCheck.turnLeft => 'Turn left',
  LivenessCheck.turnRight => 'Turn right',
  LivenessCheck.smile => 'Smile',
};

class _CheckBody extends StatelessWidget {
  const _CheckBody({required this.camera, required this.state});

  final IdentityCamera camera;
  final LivenessState state;

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    final check = state.currentCheck;
    final ready = state.phase == LivenessPhase.ready;
    final title = switch (state.phase) {
      LivenessPhase.ready => 'Fit your face in the oval',
      LivenessPhase.passed => 'All done',
      _ => promptFor(check!),
    };

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(WmSpacing.screen),
            children: [
              const WmStepIndicator(current: 2, total: 3, label: 'Liveness'),
              const SizedBox(height: WmSpacing.xl),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 260),
                  child: WmFaceFrame(
                    progress: state.progress,
                    child: CameraArea(
                      camera: camera,
                      purpose: 'to check it’s really you',
                      placeholderLabel: 'selfie',
                    ),
                  ),
                ),
              ),
              const SizedBox(height: WmSpacing.xl),
              Text(
                title,
                textAlign: TextAlign.center,
                style: WmTypography.title.copyWith(color: c.textPrimary),
              ),
              const SizedBox(height: WmSpacing.xs),
              Text(
                'Good light, no glasses or hat',
                textAlign: TextAlign.center,
                style: WmTypography.caption.copyWith(color: c.textSecondary),
              ),
              const SizedBox(height: WmSpacing.lg),
              if (state.checks.isNotEmpty)
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: WmSpacing.sm,
                  runSpacing: WmSpacing.sm,
                  children: [
                    for (var i = 0; i < state.checks.length; i++)
                      WmTag(
                        _tagFor(state.checks[i]),
                        state: i < state.passed
                            ? WmTagState.done
                            : i == state.current
                            ? WmTagState.active
                            : WmTagState.idle,
                      ),
                  ],
                ),
            ],
          ),
        ),
        if (ready)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              WmSpacing.screen,
              0,
              WmSpacing.screen,
              WmSpacing.lg,
            ),
            child: ListenableBuilder(
              listenable: camera,
              builder: (context, _) => WmButton(
                label: 'Start',
                // Wait for the camera (or for us to know there isn't one).
                onPressed:
                    camera.phase == CameraPhase.ready ||
                        camera.phase == CameraPhase.unavailable
                    ? context.read<LivenessCubit>().start
                    : null,
              ),
            ),
          ),
      ],
    );
  }
}

/// "Liveness failed" (not in the wireframes). Calm, specific advice and one
/// clear way forward.
class _FailedBody extends StatelessWidget {
  const _FailedBody({
    required this.failure,
    required this.onRetry,
    required this.onClose,
  });

  final LivenessFailure failure;
  final VoidCallback onRetry;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    final reason = switch (failure) {
      LivenessFailure.checkFailed =>
        'We couldn’t see that movement clearly. This happens a lot and is '
            'easy to fix.',
      LivenessFailure.timedOut =>
        'That took a little longer than expected. Take your time and follow '
            'each prompt slowly.',
    };
    const tips = [
      'Face a window or a bright light',
      'Take off glasses, hats or anything covering your face',
      'Hold your phone at eye level',
      'Move slowly when asked to turn',
    ];

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(WmSpacing.screen),
            children: [
              const WmStepIndicator(current: 2, total: 3, label: 'Liveness'),
              const SizedBox(height: WmSpacing.xxl),
              Center(
                child: Container(
                  width: 72,
                  height: 72,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: c.warningSurface,
                    shape: BoxShape.circle,
                  ),
                  child: WmIcon(
                    WmIconGlyph.refresh,
                    color: c.warning,
                    size: 36,
                  ),
                ),
              ),
              const SizedBox(height: WmSpacing.xl),
              Semantics(
                header: true,
                child: Text(
                  'Let’s try that again',
                  textAlign: TextAlign.center,
                  style: WmTypography.title.copyWith(color: c.textPrimary),
                ),
              ),
              const SizedBox(height: WmSpacing.sm),
              Text(
                reason,
                textAlign: TextAlign.center,
                style: WmTypography.body.copyWith(color: c.textSecondary),
              ),
              const SizedBox(height: WmSpacing.xl),
              Container(
                padding: const EdgeInsets.all(WmSpacing.lg),
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(WmRadius.card),
                  border: Border.all(color: c.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final tip in tips)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: WmSpacing.xs,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            WmIcon(
                              WmIconGlyph.check,
                              color: c.success,
                              size: 20,
                            ),
                            const SizedBox(width: WmSpacing.sm),
                            Expanded(
                              child: Text(
                                tip,
                                style: WmTypography.body.copyWith(
                                  color: c.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            WmSpacing.screen,
            0,
            WmSpacing.screen,
            WmSpacing.lg,
          ),
          child: Column(
            children: [
              WmButton(label: 'Try again', onPressed: onRetry),
              const SizedBox(height: WmSpacing.xs),
              WmButton(
                label: 'Not now',
                variant: WmButtonVariant.text,
                onPressed: onClose,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
