import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_native_overlay/flutter_native_overlay.dart';
import 'package:flutter_native_overlay/flutter_native_overlay_platform_interface.dart';
import 'package:flutter_native_overlay/flutter_native_overlay_method_channel.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockFlutterNativeOverlayPlatform
    with MockPlatformInterfaceMixin
    implements FlutterNativeOverlayPlatform {
  @override
  Future<bool> checkOverlayPermission() => Future.value(true);

  @override
  Future<bool> requestOverlayPermission() => Future.value(true);

  @override
  Future<bool> showOverlay({
    String? title,
    String? content,
    String? buttonText,
    NativeOverlayStyle? style,
    dynamic customImageBytes,
    dynamic avatarBytes,
    Duration? duration,
    bool isDraggable = true,
  }) =>
      Future.value(true);

  @override
  Stream<Map<String, dynamic>> get overlayEvents => const Stream.empty();

  @override
  Future<bool> hideOverlay() => Future.value(true);

  @override
  Future<String?> startLiveActivity({
    required String title,
    required String content,
    double? progress,
  }) =>
      Future.value('test_id');

  @override
  Future<bool> updateLiveActivity({
    required String activityId,
    String? title,
    String? content,
    double? progress,
  }) =>
      Future.value(true);

  @override
  Future<bool> endLiveActivity({String? activityId}) => Future.value(true);

  @override
  Future<Map<String, double>> getNativePadding() => Future.value({'top': 10.0});
}

void main() {
  final FlutterNativeOverlayPlatform initialPlatform =
      FlutterNativeOverlayPlatform.instance;

  test('$MethodChannelFlutterNativeOverlay is the default instance', () {
    expect(initialPlatform, isInstanceOf<MethodChannelFlutterNativeOverlay>());
  });

  test('checkOverlayPermission', () async {
    FlutterNativeOverlay flutterNativeOverlayPlugin = FlutterNativeOverlay();
    MockFlutterNativeOverlayPlatform fakePlatform =
        MockFlutterNativeOverlayPlatform();
    FlutterNativeOverlayPlatform.instance = fakePlatform;

    expect(await flutterNativeOverlayPlugin.checkOverlayPermission(), true);
  });
}
