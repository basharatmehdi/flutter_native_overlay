import 'dart:typed_data';
import 'flutter_native_overlay_platform_interface.dart';
import 'native_overlay_style.dart';

export 'native_overlay_style.dart';

class FlutterNativeOverlay {
  /// Check if the app has permission to draw system overlays (Android only)
  Future<bool> checkOverlayPermission() {
    return FlutterNativeOverlayPlatform.instance.checkOverlayPermission();
  }

  /// Request permission to draw system overlays (Android only)
  Future<bool> requestOverlayPermission() {
    return FlutterNativeOverlayPlatform.instance.requestOverlayPermission();
  }

  /// Show a true system overlay (Android only).
  /// You can either provide a text layout using [title], [content], and [style],
  /// or completely override the UI by providing [customImageBytes] (e.g. from an icon or RepaintBoundary).
  Future<bool> showOverlay({
    String? title, 
    String? content,
    NativeOverlayStyle? style,
    Uint8List? customImageBytes,
    bool isDraggable = true,
  }) {
    return FlutterNativeOverlayPlatform.instance.showOverlay(
      title: title, 
      content: content,
      style: style,
      customImageBytes: customImageBytes,
      isDraggable: isDraggable,
    );
  }

  /// Listen to events from the native overlay (e.g., button clicks)
  Stream<Map<String, dynamic>> get overlayEvents {
    return FlutterNativeOverlayPlatform.instance.overlayEvents;
  }

  /// Hide the system overlay (Android only)
  Future<bool> hideOverlay() {
    return FlutterNativeOverlayPlatform.instance.hideOverlay();
  }

  /// Start a Live Activity (iOS only)
  Future<bool> startLiveActivity({required String title, required String content}) {
    return FlutterNativeOverlayPlatform.instance.startLiveActivity(title: title, content: content);
  }

  /// Update the active Live Activity (iOS only)
  Future<bool> updateLiveActivity({required String content}) {
    return FlutterNativeOverlayPlatform.instance.updateLiveActivity(content: content);
  }

  /// End the active Live Activity (iOS only)
  Future<bool> endLiveActivity() {
    return FlutterNativeOverlayPlatform.instance.endLiveActivity();
  }

  /// Get precise native edge-to-edge padding (Insets)
  Future<Map<String, double>> getNativePadding() {
    return FlutterNativeOverlayPlatform.instance.getNativePadding();
  }
}
