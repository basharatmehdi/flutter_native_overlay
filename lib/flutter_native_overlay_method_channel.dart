import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'flutter_native_overlay_platform_interface.dart';
import 'native_overlay_style.dart';

/// An implementation of [FlutterNativeOverlayPlatform] that uses method channels.
class MethodChannelFlutterNativeOverlay extends FlutterNativeOverlayPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('flutter_native_overlay');
  
  /// The event channel used to receive events from the native overlay.
  @visibleForTesting
  final eventChannel = const EventChannel('flutter_native_overlay_events');

  @override
  Stream<Map<String, dynamic>> get overlayEvents {
    return eventChannel.receiveBroadcastStream().map((dynamic event) => Map<String, dynamic>.from(event));
  }

  @override
  Future<bool> checkOverlayPermission() async {
    final result = await methodChannel.invokeMethod<bool>('checkOverlayPermission');
    return result ?? false;
  }

  @override
  Future<bool> requestOverlayPermission() async {
    final result = await methodChannel.invokeMethod<bool>('requestOverlayPermission');
    return result ?? false;
  }

  @override
  Future<bool> showOverlay({
    String? title,
    String? content,
    String? buttonText,
    NativeOverlayStyle? style,
    dynamic customImageBytes,
    dynamic avatarBytes,
    bool isDraggable = true,
    Duration? duration,
  }) async {
    final Map<String, dynamic> arguments = {
      'title': title,
      'content': content,
      'buttonText': buttonText,
      'isDraggable': isDraggable,
      'durationMs': duration?.inMilliseconds,
    };
    
    if (customImageBytes != null) {
      arguments['customImageBytes'] = customImageBytes;
    }

    if (avatarBytes != null) {
      debugPrint('Sending avatarBytes to native: ${avatarBytes.length} bytes');
      arguments['avatarBytes'] = avatarBytes;
    }
    
    if (style != null) {
      arguments.addAll(style.toMap());
    }

    final result = await methodChannel.invokeMethod<bool>('showOverlay', arguments);
    return result ?? false;
  }

  @override
  Future<bool> hideOverlay() async {
    final result = await methodChannel.invokeMethod<bool>('hideOverlay');
    return result ?? false;
  }

  @override
  Future<String?> startLiveActivity({
    required String title,
    required String content,
    double? progress,
  }) async {
    final result = await methodChannel.invokeMethod<String>('startLiveActivity', {
      'title': title,
      'content': content,
      if (progress != null) 'progress': progress,
    });
    return result; // Returns the activity ID string, or null on failure
  }

  @override
  Future<bool> updateLiveActivity({
    required String activityId,
    String? title,
    String? content,
    double? progress,
  }) async {
    final result = await methodChannel.invokeMethod<bool>('updateLiveActivity', {
      'activityId': activityId,
      if (title != null) 'title': title,
      if (content != null) 'content': content,
      if (progress != null) 'progress': progress,
    });
    return result ?? false;
  }

  @override
  Future<bool> endLiveActivity({String? activityId}) async {
    final result = await methodChannel.invokeMethod<bool>('endLiveActivity', {
      if (activityId != null) 'activityId': activityId,
    });
    return result ?? false;
  }

  @override
  Future<Map<String, double>> getNativePadding() async {
    final result = await methodChannel.invokeMapMethod<String, double>('getNativePadding');
    return result ?? {};
  }
}
