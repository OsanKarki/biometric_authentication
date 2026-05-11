import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:biometric_authentication/biometric_authentication_method_channel.dart';
import 'package:biometric_authentication/src/biometric_authenticate_options.dart';
import 'package:biometric_authentication/src/biometric_type.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  MethodChannelBiometricAuthentication platform = MethodChannelBiometricAuthentication();
  const MethodChannel channel = MethodChannel('biometric_authentication');

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      channel,
      (MethodCall methodCall) async {
        switch (methodCall.method) {
          case 'getPlatformVersion':
            return '42';
          case 'isDeviceSupported':
          case 'canCheckBiometrics':
            return true;
          case 'getAvailableBiometrics':
            return <String>['fingerprint', 'face'];
          case 'authenticate':
            return <String, Object?>{
              'success': true,
            };
          default:
            return null;
        }
      },
    );
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null);
  });

  test('getPlatformVersion', () async {
    expect(await platform.getPlatformVersion(), '42');
  });

  test('isDeviceSupported', () async {
    expect(await platform.isDeviceSupported(), true);
  });

  test('getAvailableBiometrics maps strings', () async {
    final list = await platform.getAvailableBiometrics();
    expect(list, const [BiometricType.fingerprint, BiometricType.face]);
  });

  test('authenticate parses map', () async {
    final result = await platform.authenticate(
      const BiometricAuthenticateOptions(localizedReason: 'Because'),
    );
    expect(result.success, true);
  });
}
