import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';

import '../../core/permissions/camera_permission.dart';

enum CameraPhase {
  checking,

  /// Not asked yet: show why we need the camera, then ask.
  needsPermission,
  denied,
  permanentlyDenied,
  starting,
  ready,

  /// No camera (e.g. a simulator). The flow continues with a placeholder.
  unavailable,
}

/// Camera permission and controller for one identity screen.
class IdentityCamera extends ChangeNotifier {
  IdentityCamera({required this.permission, required this.lens});

  final CameraPermission permission;
  final CameraLensDirection lens;

  CameraPhase phase = CameraPhase.checking;
  CameraController? controller;
  bool _disposed = false;

  /// Checks without asking. We only ask once the customer taps "Allow".
  Future<void> init() async {
    final access = await permission.status();
    if (access == CameraAccess.granted) {
      await _start();
    } else {
      _set(CameraPhase.needsPermission);
    }
  }

  Future<void> requestAccess() async {
    final access = await permission.request();
    switch (access) {
      case CameraAccess.granted:
        await _start();
      case CameraAccess.denied:
        _set(CameraPhase.denied);
      case CameraAccess.permanentlyDenied:
        _set(CameraPhase.permanentlyDenied);
    }
  }

  Future<void> openSettings() => permission.openSettings();

  /// After coming back from Settings, the customer may have allowed it.
  Future<void> recheck() async {
    if (phase == CameraPhase.permanentlyDenied || phase == CameraPhase.denied) {
      if (await permission.status() == CameraAccess.granted) await _start();
    } else if (phase == CameraPhase.ready && controller == null) {
      await _start();
    }
  }

  Future<void> _start() async {
    _set(CameraPhase.starting);
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) return _set(CameraPhase.unavailable);
      final camera = cameras.firstWhere(
        (c) => c.lensDirection == lens,
        orElse: () => cameras.first,
      );
      final next = CameraController(
        camera,
        ResolutionPreset.high,
        enableAudio: false,
      );
      await next.initialize();
      // The screen may have closed while the camera was starting.
      if (_disposed) return next.dispose();
      controller = next;
      _set(CameraPhase.ready);
    } on CameraException catch (e) {
      // Camera plugin codes, see its README.
      if (e.code == 'CameraAccessDenied' ||
          e.code == 'CameraAccessDeniedWithoutPrompt' ||
          e.code == 'CameraAccessRestricted') {
        _set(CameraPhase.permanentlyDenied);
      } else {
        _set(CameraPhase.unavailable);
      }
    }
  }

  /// Release the camera while the app is in the background.
  Future<void> pause() async {
    final old = controller;
    controller = null;
    notifyListeners();
    await old?.dispose();
  }

  /// Takes a photo and returns its bytes. The camera writes a plain file to
  /// the cache; it's deleted straight away so only the encrypted copy is
  /// kept.
  Future<Uint8List?> capture() async {
    final camera = controller;
    if (camera == null || !camera.value.isInitialized) return null;
    final file = await camera.takePicture();
    final bytes = await file.readAsBytes();
    await File(file.path).delete();
    return bytes;
  }

  void _set(CameraPhase next) {
    if (_disposed) return;
    phase = next;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    controller?.dispose();
    super.dispose();
  }
}
