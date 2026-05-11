import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'biometric_authentication_method_channel.dart';
import 'src/biometric_authenticate_options.dart';
import 'src/biometric_authenticate_result.dart';
import 'src/biometric_type.dart';

abstract class BiometricAuthenticationPlatform extends PlatformInterface {
  BiometricAuthenticationPlatform() : super(token: _token);

  static final Object _token = Object();

  static BiometricAuthenticationPlatform _instance = MethodChannelBiometricAuthentication();

  static BiometricAuthenticationPlatform get instance => _instance;

  static set instance(BiometricAuthenticationPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<String?> getPlatformVersion() {
    throw UnimplementedError('getPlatformVersion has not been implemented.');
  }

  Future<bool> isDeviceSupported() {
    throw UnimplementedError('isDeviceSupported has not been implemented.');
  }

  Future<bool> canCheckBiometrics() {
    throw UnimplementedError('canCheckBiometrics has not been implemented.');
  }

  Future<List<BiometricType>> getAvailableBiometrics() {
    throw UnimplementedError('getAvailableBiometrics has not been implemented.');
  }

  Future<BiometricAuthenticateResult> authenticate(BiometricAuthenticateOptions options) {
    throw UnimplementedError('authenticate has not been implemented.');
  }
}
