import 'package:flutter_test/flutter_test.dart';

import 'package:biometric_authentication_example/main.dart';

void main() {
  testWidgets('Example app builds', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('Biometric plugin example'), findsOneWidget);
  });
}
