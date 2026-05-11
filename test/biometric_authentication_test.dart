import 'package:flutter_test/flutter_test.dart';
import 'package:biometric_authentication/biometric_authentication.dart';
import 'package:biometric_authentication/biometric_authentication_platform_interface.dart';
import 'package:biometric_authentication/biometric_authentication_method_channel.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockBiometricAuthenticationPlatform
    with MockPlatformInterfaceMixin
    implements BiometricAuthenticationPlatform {
  @override
  Future<String?> getPlatformVersion() => Future.value('42');

  @override
  Future<bool> isDeviceSupported() => Future.value(true);

  @override
  Future<bool> canCheckBiometrics() => Future.value(true);

  @override
  Future<List<BiometricType>> getAvailableBiometrics() =>
      Future.value(const [BiometricType.fingerprint]);

  @override
  Future<BiometricAuthenticateResult> authenticate(BiometricAuthenticateOptions options) {
    return Future.value(const BiometricAuthenticateResult(success: true));
  }
}

void main() {
  final BiometricAuthenticationPlatform initialPlatform = BiometricAuthenticationPlatform.instance;

  test('$MethodChannelBiometricAuthentication is the default instance', () {
    expect(initialPlatform, isA<MethodChannelBiometricAuthentication>());
  });

  test('delegates to platform implementation', () async {
    final BiometricAuthentication plugin = BiometricAuthentication();
    final MockBiometricAuthenticationPlatform fakePlatform = MockBiometricAuthenticationPlatform();
    BiometricAuthenticationPlatform.instance = fakePlatform;

    expect(await plugin.getPlatformVersion(), '42');
    expect(await plugin.isDeviceSupported(), true);
    expect(await plugin.canCheckBiometrics(), true);
    expect(await plugin.getAvailableBiometrics(), const [BiometricType.fingerprint]);
    expect(
      (await plugin.authenticate(const BiometricAuthenticateOptions(localizedReason: 'test'))).success,
      true,
    );
  });
}
