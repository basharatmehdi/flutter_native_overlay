// This is a basic Flutter integration test.
//
// Since integration tests run in a full Flutter application, they can interact
// with the host side of a plugin implementation, unlike Dart unit tests.
//
// For more information about Flutter integration tests, please see
// https://flutter.dev/to/integration-testing

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:flutter_native_overlay/flutter_native_overlay.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('checkOverlayPermission test', (WidgetTester tester) async {
    final FlutterNativeOverlay plugin = FlutterNativeOverlay();
    
    // In an integration test, we can't reliably know if permission is granted,
    // but we CAN verify that the platform call doesn't throw and returns a bool.
    final bool hasPermission = await plugin.checkOverlayPermission();
    expect(hasPermission, isNotNull);
  });

  testWidgets('getNativePadding test', (WidgetTester tester) async {
    final FlutterNativeOverlay plugin = FlutterNativeOverlay();
    
    // Ensure the method successfully communicates with native and returns a map
    final Map<String, double> padding = await plugin.getNativePadding();
    
    expect(padding.containsKey('top'), true);
    expect(padding.containsKey('bottom'), true);
    expect(padding.containsKey('left'), true);
    expect(padding.containsKey('right'), true);
  });
}
