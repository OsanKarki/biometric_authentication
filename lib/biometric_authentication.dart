import 'biometric_authentication_platform_interface.dart';
import 'src/biometric_authenticate_options.dart';
import 'src/biometric_authenticate_result.dart';
import 'src/biometric_type.dart';

export 'src/biometric_authenticate_options.dart';
export 'src/biometric_authenticate_result.dart';
export 'src/biometric_type.dart';

/// Cross-platform biometric authentication for Flutter apps.
///
/// **Android:** use `FlutterFragmentActivity` as the launcher activity so the system biometric
/// prompt can attach to a `FragmentActivity`.
///
/// **iOS:** add `NSFaceIDUsageDescription` to the app's `Info.plist` when Face ID may be used.
class BiometricAuthentication {
  Future<String?> getPlatformVersion() {
    return BiometricAuthenticationPlatform.instance.getPlatformVersion();
  }

  Future<bool> isDeviceSupported() {
    return BiometricAuthenticationPlatform.instance.isDeviceSupported();
  }

  Future<bool> canCheckBiometrics() {
    return BiometricAuthenticationPlatform.instance.canCheckBiometrics();
  }

  Future<List<BiometricType>> getAvailableBiometrics() {
    return BiometricAuthenticationPlatform.instance.getAvailableBiometrics();
  }

  Future<BiometricAuthenticateResult> authenticate(BiometricAuthenticateOptions options) {
    return BiometricAuthenticationPlatform.instance.authenticate(options);
  }
}
