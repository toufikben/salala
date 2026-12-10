import 'package:companion/services/biometric_service.dart';

/// The fingerprint prompt as a test runner sees it: a scripted yes or no.
///
/// [available] and [enrolled] are what the lock screen reads before it offers
/// anything; [answer] is what the prompt returns when tapped. The defaults
/// describe a phone with no sensor at all, which is what every pre-existing
/// lock test was written against.
class FakeBiometricService extends BiometricService {
  FakeBiometricService({
    this.available = false,
    this.enrolled = false,
    this.answer = false,
  });

  bool available;
  bool enrolled;
  bool answer;
  int requests = 0;
  String? lastReason;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<bool> hasEnrolled() async => enrolled;

  @override
  Future<bool> authenticate(String localizedReason) async {
    requests++;
    lastReason = localizedReason;
    return answer;
  }
}
