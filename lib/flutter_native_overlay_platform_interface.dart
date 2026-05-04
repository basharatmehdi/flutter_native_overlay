import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'flutter_native_overlay_method_channel.dart';
import 'native_overlay_style.dart';

abstract class FlutterNativeOverlayPlatform extends PlatformInterface {
  /// Constructs a FlutterNativeOverlayPlatform.
  FlutterNativeOverlayPlatform() : super(token: _token);

  static final Object _token = Object();

  static FlutterNativeOverlayPlatform _instance = MethodChannelFlutterNativeOverlay();

  /// The default instance of [FlutterNativeOverlayPlatform] to use.
  ///
  /// Defaults to [MethodChannelFlutterNativeOverlay].
  static FlutterNativeOverlayPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [FlutterNativeOverlayPlatform] when
  /// they register themselves.
  static set instance(FlutterNativeOverlayPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<bool> checkOverlayPermission() {
    throw UnimplementedError('checkOverlayPermission() has not been implemented.');
  }

  Future<bool> requestOverlayPermission() {
    throw UnimplementedError('requestOverlayPermission() has not been implemented.');
  }

  Future<bool> showOverlay({
    String? title, 
    String? content,
    String? buttonText,
    NativeOverlayStyle? style,
    dynamic customImageBytes, 
    dynamic avatarBytes,
    bool isDraggable = true,
    Duration? duration,
  }) {
    throw UnimplementedError('showOverlay() has not been implemented.');
  }

  /// A stream of events from the native overlay (e.g. button clicks).
  Stream<Map<String, dynamic>> get overlayEvents {
    throw UnimplementedError('overlayEvents has not been implemented.');
  }

  Future<bool> hideOverlay() {
    throw UnimplementedError('hideOverlay() has not been implemented.');
  }

  Future<String?> startLiveActivity({
    required String title,
    required String content,
    double? progress,
  }) {
    throw UnimplementedError('startLiveActivity() has not been implemented.');
  }

  Future<bool> updateLiveActivity({
    required String activityId,
    String? title,
    String? content,
    double? progress,
  }) {
    throw UnimplementedError('updateLiveActivity() has not been implemented.');
  }

  Future<bool> endLiveActivity({String? activityId}) {
    throw UnimplementedError('endLiveActivity() has not been implemented.');
  }

  Future<Map<String, double>> getNativePadding() {
    throw UnimplementedError('getNativePadding() has not been implemented.');
  }
}
