import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:wm_ui/wm_ui.dart';

import 'identity_camera.dart';

/// What goes inside the camera frame for each [CameraPhase].
class CameraArea extends StatelessWidget {
  const CameraArea({
    super.key,
    required this.camera,
    required this.purpose,
    required this.placeholderLabel,
  });

  final IdentityCamera camera;

  /// Why we need the camera, e.g. "to photograph your document".
  final String purpose;
  final String placeholderLabel;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: camera,
      builder: (context, _) {
        final controller = camera.controller;
        return switch (camera.phase) {
          CameraPhase.checking || CameraPhase.starting => const Center(
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          CameraPhase.ready when controller != null => FittedBox(
            fit: BoxFit.cover,
            clipBehavior: Clip.hardEdge,
            child: SizedBox(
              // Preview size is reported landscape; the phone is portrait.
              width: controller.value.previewSize?.height ?? 1,
              height: controller.value.previewSize?.width ?? 1,
              child: CameraPreview(controller),
            ),
          ),
          CameraPhase.ready => const SizedBox.shrink(),
          CameraPhase.needsPermission => _Message(
            glyph: WmIconGlyph.camera,
            text:
                'We use your camera $purpose. Photos stay encrypted on this '
                'phone until you submit.',
            action: 'Allow camera',
            onAction: camera.requestAccess,
          ),
          CameraPhase.denied => _Message(
            glyph: WmIconGlyph.camera,
            text:
                'Camera access was declined. Allow it to continue, or upload '
                'a file instead.',
            action: 'Try again',
            onAction: camera.requestAccess,
          ),
          CameraPhase.permanentlyDenied => _Message(
            glyph: WmIconGlyph.lock,
            text:
                'Camera access is turned off for Wiremit. Turn it on in '
                'Settings, or upload a file instead.',
            action: 'Open settings',
            onAction: camera.openSettings,
          ),
          CameraPhase.unavailable => _Message(
            glyph: WmIconGlyph.image,
            text:
                'No camera found on this device. We’ll use a sample '
                '$placeholderLabel so you can carry on.',
          ),
        };
      },
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.glyph,
    required this.text,
    this.action,
    this.onAction,
  });

  final WmIconGlyph glyph;
  final String text;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    // Scrolls if a large text size makes it taller than the frame.
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(WmSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            WmIcon(glyph, color: c.textPrimary, size: 32),
            const SizedBox(height: WmSpacing.md),
            Semantics(
              liveRegion: true,
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: WmTypography.body.copyWith(color: c.textPrimary),
              ),
            ),
            if (action != null) ...[
              const SizedBox(height: WmSpacing.lg),
              WmButton(
                label: action!,
                variant: WmButtonVariant.secondary,
                expand: false,
                onPressed: onAction,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
