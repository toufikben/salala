import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

/// The phone's fingerprint prompt, behind one seam.
///
/// The app never sees a fingerprint: the system prompt answers yes or no, and
/// the PIN remains the way in on every phone without the sensor. Everything
/// here answers `false` rather than throwing — a phone whose biometrics
/// subsystem refuses (no hardware, nothing enrolled, an OS update mid-flight)
/// must degrade to the PIN field, never to a dead lock screen.
class BiometricService {
  BiometricService([LocalAuthentication? auth])
    : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  /// Whether this phone can check biometrics at all.
  Future<bool> isAvailable() async {
    try {
      return await _auth.isDeviceSupported() &&
          await _auth.canCheckBiometrics;
    } on PlatformException {
      return false;
    }
  }

  /// Whether at least one fingerprint is enrolled on this phone.
  Future<bool> hasEnrolled() async {
    try {
      return (await _auth.getAvailableBiometrics()).isNotEmpty;
    } on PlatformException {
      return false;
    }
  }

  /// Shows the system prompt. [localizedReason] is the sentence the prompt
  /// carries, resolved by the caller in the app's language.
  Future<bool> authenticate(String localizedReason) async {
    try {
      return await _auth.authenticate(
        localizedReason: localizedReason,
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );
    } on PlatformException {
      return false;
    }
  }
}
