// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_native_overlay_example/main.dart';

void main() {
  testWidgets('Verify Native Overlay Demo UI', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that the title is present.
    expect(find.text('Native Overlay Demo'), findsOneWidget);

    // Verify some section headers are present.
    expect(find.text('Edge-to-Edge Native Padding'), findsOneWidget);
    expect(find.text('Android System Overlay'), findsOneWidget);
  });
}
