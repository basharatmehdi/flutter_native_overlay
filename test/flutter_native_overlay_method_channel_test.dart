import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_native_overlay/flutter_native_overlay_method_channel.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  MethodChannelFlutterNativeOverlay platform =
      MethodChannelFlutterNativeOverlay();
  const MethodChannel channel = MethodChannel('flutter_native_overlay');

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      channel,
      (MethodCall methodCall) async {
        if (methodCall.method == 'checkOverlayPermission') {
          return true;
        } else if (methodCall.method == 'getNativePadding') {
          return {'top': 10.0, 'bottom': 20.0, 'left': 0.0, 'right': 0.0};
        }
        return false;
      },
    );
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('checkOverlayPermission', () async {
    expect(await platform.checkOverlayPermission(), true);
  });

  test('getNativePadding', () async {
    final padding = await platform.getNativePadding();
    expect(padding['top'], 10.0);
    expect(padding['bottom'], 20.0);
  });
}
