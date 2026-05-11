import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'biometric_authentication_platform_interface.dart';
import 'src/biometric_authenticate_options.dart';
import 'src/biometric_authenticate_result.dart';
import 'src/biometric_type.dart';

class MethodChannelBiometricAuthentication extends BiometricAuthenticationPlatform {
  @visibleForTesting
  final methodChannel = const MethodChannel('biometric_authentication');

  @override
  Future<String?> getPlatformVersion() async {
    return methodChannel.invokeMethod<String>('getPlatformVersion');
  }

  @override
  Future<bool> isDeviceSupported() async {
    final value = await methodChannel.invokeMethod<bool>('isDeviceSupported');
    return value ?? false;
  }

  @override
  Future<bool> canCheckBiometrics() async {
    final value = await methodChannel.invokeMethod<bool>('canCheckBiometrics');
    return value ?? false;
  }

  @override
  Future<List<BiometricType>> getAvailableBiometrics() async {
    final raw = await methodChannel.invokeMethod<List<dynamic>>('getAvailableBiometrics');
    if (raw == null) {
      return const [];
    }
    return raw
        .whereType<String>()
        .map(BiometricType.fromRaw)
        .where((t) => t != BiometricType.unknown)
        .toList();
  }

  @override
  Future<BiometricAuthenticateResult> authenticate(BiometricAuthenticateOptions options) async {
    final map = await methodChannel.invokeMethod<Map<Object?, Object?>>(
      'authenticate',
      options.toArgumentMap(),
    );
    if (map == null) {
      return const BiometricAuthenticateResult(success: false, errorCode: 'unknown');
    }
    return BiometricAuthenticateResult.fromMap(map);
  }
}
