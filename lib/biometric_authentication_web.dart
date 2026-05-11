// ignore: avoid_web_libraries_in_flutter

import 'package:flutter_web_plugins/flutter_web_plugins.dart';
import 'package:web/web.dart' as web;

import 'biometric_authentication_platform_interface.dart';
import 'src/biometric_authenticate_options.dart';
import 'src/biometric_authenticate_result.dart';
import 'src/biometric_type.dart';

class BiometricAuthenticationWeb extends BiometricAuthenticationPlatform {
  BiometricAuthenticationWeb();

  static void registerWith(Registrar registrar) {
    BiometricAuthenticationPlatform.instance = BiometricAuthenticationWeb();
  }

  @override
  Future<String?> getPlatformVersion() async {
    return web.window.navigator.userAgent;
  }

  @override
  Future<bool> isDeviceSupported() async => false;

  @override
  Future<bool> canCheckBiometrics() async => false;

  @override
  Future<List<BiometricType>> getAvailableBiometrics() async => const [];

  @override
  Future<BiometricAuthenticateResult> authenticate(BiometricAuthenticateOptions options) async {
    return const BiometricAuthenticateResult(
      success: false,
      errorCode: 'notSupported',
      errorMessage: 'Biometric authentication is not supported on web.',
    );
  }
}
