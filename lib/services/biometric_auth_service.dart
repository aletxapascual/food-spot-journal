import 'package:local_auth/local_auth.dart';

/// Protects the journal with the device fingerprint, face or screen lock.
class BiometricAuthService {
  final LocalAuthentication _auth = LocalAuthentication();

  /// Returns true if the device has biometrics or a screen lock to use.
  Future<bool> canAuthenticate() async {
    try {
      final bool canCheckBiometrics = await _auth.canCheckBiometrics;
      return canCheckBiometrics || await _auth.isDeviceSupported();
    } catch (e) {
      return false;
    }
  }

  /// Shows the system fingerprint dialog. Returns true if the user was
  /// recognized, false if they cancelled. Throws an Exception with a
  /// readable message for any other failure.
  Future<bool> authenticateUser() async {
    try {
      return await _auth.authenticate(
        localizedReason: 'Unlock your food spot journal',
        persistAcrossBackgrounding: true,
      );
    } on LocalAuthException catch (e) {
      switch (e.code) {
        case LocalAuthExceptionCode.userCanceled:
        case LocalAuthExceptionCode.systemCanceled:
        case LocalAuthExceptionCode.timeout:
          return false;
        case LocalAuthExceptionCode.noBiometricsEnrolled:
        case LocalAuthExceptionCode.noCredentialsSet:
          throw Exception('No fingerprint or screen lock is set up on this device.');
        case LocalAuthExceptionCode.temporaryLockout:
        case LocalAuthExceptionCode.biometricLockout:
          throw Exception('Too many failed attempts. The sensor is locked, try again later.');
        default:
          throw Exception('Biometric error: ${e.description ?? e.code.name}');
      }
    }
  }
}
