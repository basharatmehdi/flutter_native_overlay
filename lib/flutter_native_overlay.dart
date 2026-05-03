import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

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

  /// Show a text-based overlay with optional avatar and button.
  ///
  /// This uses the native layout builder to ensure high performance and
  /// system-level integration.
  Future<bool> showText({
    required String title,
    String? content,
    String buttonText = 'Close',
    Uint8List? avatarBytes,
    NativeOverlayStyle style = const NativeOverlayStyle(),
    bool isDraggable = true,
    Duration? duration,
  }) {
    return showOverlay(
      title: title,
      content: content,
      buttonText: buttonText,
      avatarBytes: avatarBytes,
      style: style,
      isDraggable: isDraggable,
      duration: duration,
    );
  }

  /// Displays a custom Flutter widget as a native overlay.
  ///
  /// The [widget] is captured as a high-quality image and displayed natively.
  ///
  /// [pixelRatio] controls the quality of the captured image. Defaults to 3.0.
  /// [duration] if provided, the overlay will automatically dismiss after this time.
  Future<bool> showCustom({
    required BuildContext context,
    required Widget widget,
    NativeOverlayStyle style = const NativeOverlayStyle(),
    bool isDraggable = true,
    double pixelRatio = 3.0,
    Duration? duration,
  }) async {
    final bytes = await captureWidget(context, widget, pixelRatio: pixelRatio);
    if (bytes == null) return false;

    return showOverlay(
      customImageBytes: bytes,
      style: style,
      isDraggable: isDraggable,
      duration: duration,
    );
  }

  /// Low-level method to display a native overlay.
  /// Use [showText] or [showCustom] for a better developer experience.
  Future<bool> showOverlay({
    String? title,
    String? content,
    String? buttonText,
    Uint8List? customImageBytes,
    Uint8List? avatarBytes,
    NativeOverlayStyle? style,
    bool isDraggable = true,
    Duration? duration,
  }) {
    return FlutterNativeOverlayPlatform.instance.showOverlay(
      title: title,
      content: content,
      buttonText: buttonText,
      customImageBytes: customImageBytes,
      avatarBytes: avatarBytes,
      style: style,
      isDraggable: isDraggable,
      duration: duration,
    );
  }

  /// Listen to events from the native overlay (e.g., button clicks, drag dismiss)
  Stream<Map<String, dynamic>> get overlayEvents {
    return FlutterNativeOverlayPlatform.instance.overlayEvents;
  }

  /// Hide the system overlay (Android only)
  Future<bool> hideOverlay() {
    return FlutterNativeOverlayPlatform.instance.hideOverlay();
  }

  /// Start a Live Activity (iOS only)
  Future<bool> startLiveActivity({
    required String title,
    required String content,
  }) {
    return FlutterNativeOverlayPlatform.instance.startLiveActivity(
      title: title,
      content: content,
    );
  }

  /// Update the active Live Activity (iOS only)
  Future<bool> updateLiveActivity({required String content}) {
    return FlutterNativeOverlayPlatform.instance.updateLiveActivity(
      content: content,
    );
  }

  /// End the active Live Activity (iOS only)
  Future<bool> endLiveActivity() {
    return FlutterNativeOverlayPlatform.instance.endLiveActivity();
  }

  /// Get precise native edge-to-edge padding (Insets)
  Future<Map<String, double>> getNativePadding() {
    return FlutterNativeOverlayPlatform.instance.getNativePadding();
  }

  /// Renders any Flutter [widget] off-screen and returns its PNG bytes.
  ///
  /// Requires a [BuildContext] that has an [Overlay] ancestor (e.g., inside a
  /// [MaterialApp] or [Navigator]).
  /// The widget is rendered invisibly using an [OverlayEntry].
  Future<Uint8List?> captureWidget(
    BuildContext context,
    Widget widget, {
    double pixelRatio = 3.0,
  }) async {
    final GlobalKey repaintKey = GlobalKey();
    final Completer<Uint8List?> completer = Completer<Uint8List?>();

    final OverlayState? overlayState = Overlay.maybeOf(context);
    if (overlayState == null) {
      throw Exception(
        'No Overlay found in context. Make sure you pass a context '
        'that is a descendant of MaterialApp or Navigator.',
      );
    }

    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (context) => Positioned(
        left: -9999,
        top: -9999,
        child: RepaintBoundary(
          key: repaintKey,
          child: Material(color: const Color(0x00000000), child: widget),
        ),
      ),
    );

    overlayState.insert(entry);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        final boundary =
            repaintKey.currentContext?.findRenderObject()
                as RenderRepaintBoundary?;
        if (boundary != null) {
          final ui.Image image = await boundary.toImage(pixelRatio: pixelRatio);
          final ByteData? byteData = await image.toByteData(
            format: ui.ImageByteFormat.png,
          );
          completer.complete(byteData?.buffer.asUint8List());
        } else {
          completer.complete(null);
        }
      } catch (e) {
        completer.completeError(e);
      } finally {
        entry.remove();
      }
    });

    return completer.future;
  }
}
