import 'package:permission_handler/permission_handler.dart';

enum CameraAccess { granted, denied, permanentlyDenied }

/// Wraps permission_handler so screens and tests don't depend on it.
abstract interface class CameraPermission {
  Future<CameraAccess> status();

  Future<CameraAccess> request();

  Future<void> openSettings();
}

class DeviceCameraPermission implements CameraPermission {
  @override
  Future<CameraAccess> status() async => _map(await Permission.camera.status);

  @override
  Future<CameraAccess> request() async =>
      _map(await Permission.camera.request());

  @override
  Future<void> openSettings() => openAppSettings();

  static CameraAccess _map(PermissionStatus status) {
    if (status.isGranted || status.isLimited) return CameraAccess.granted;
    // iOS "restricted" (parental controls) can't be changed by the customer
    // either, so it's handled like permanently denied.
    if (status.isPermanentlyDenied || status.isRestricted) {
      return CameraAccess.permanentlyDenied;
    }
    return CameraAccess.denied;
  }
}
