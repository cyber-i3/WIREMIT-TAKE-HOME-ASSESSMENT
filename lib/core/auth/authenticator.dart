import 'package:local_auth/local_auth.dart';

enum AuthResult { success, cancelled, unavailable, lockedOut }

/// Wraps local_auth so the rest of the app (and tests) don't depend on it.
abstract interface class Authenticator {
  Future<AuthResult> authenticate(String reason);
}

class LocalAuthenticator implements Authenticator {
  LocalAuthenticator([LocalAuthentication? auth])
    : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  @override
  Future<AuthResult> authenticate(String reason) async {
    // Biometrics, or the device PIN/passcode as a fallback.
    if (!await _auth.isDeviceSupported()) return AuthResult.unavailable;
    try {
      final ok = await _auth.authenticate(localizedReason: reason);
      return ok ? AuthResult.success : AuthResult.cancelled;
    } on LocalAuthException catch (e) {
      return switch (e.code) {
        LocalAuthExceptionCode.temporaryLockout ||
        LocalAuthExceptionCode.biometricLockout => AuthResult.lockedOut,
        LocalAuthExceptionCode.noCredentialsSet ||
        LocalAuthExceptionCode.noBiometricHardware => AuthResult.unavailable,
        _ => AuthResult.cancelled,
      };
    }
  }
}
