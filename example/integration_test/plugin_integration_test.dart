import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:biometric_authentication/biometric_authentication.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('plugin reports device support state', (WidgetTester tester) async {
    final BiometricAuthentication plugin = BiometricAuthentication();
    final bool supported = await plugin.isDeviceSupported();
    expect(supported, isA<bool>());
  });
}
