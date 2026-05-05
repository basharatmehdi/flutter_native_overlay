import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import 'flutter_native_overlay_platform_interface.dart';
import 'native_overlay_style.dart';

export 'native_overlay_style.dart';

/// A Flutter plugin for displaying **truly native** overlays on Android and iOS.
///
/// ## Platform Differences
///
/// | Feature                  | Android | iOS |
/// |--------------------------|:-------:|:---:|
/// | Native overlay window    | ✅      | ✅  |
/// | Overlay permission check | ✅      | ❌  |
/// | Draggable overlays       | ✅      | ✅  |
/// | Auto-dismiss timer       | ✅      | ✅  |
/// | Progress bar             | ✅      | ✅  |
/// | Avatar image             | ✅      | ✅  |
/// | Custom Flutter widget    | ✅      | ✅  |
/// | Live Activity            | ❌      | ✅  |
///
/// ## Quick Start
///
/// ```dart
/// final overlay = FlutterNativeOverlay();
///
/// // Android: check permission first
/// if (Platform.isAndroid) {
///   final hasPermission = await overlay.checkOverlayPermission();
///   if (!hasPermission) await overlay.requestOverlayPermission();
/// }
///
/// // Show on both platforms
/// await overlay.showOverlay(title: 'Hello!');
/// ```
class FlutterNativeOverlay {
  /// Shows a native overlay with a [title], optional [content], and full
  /// [NativeOverlayStyle] customization.
  ///
  /// Works on both **Android** and **iOS**.
  ///
  /// ### Parameters
  ///
  /// - [title]: The main heading shown in the overlay.
  /// - [content]: Optional secondary text shown below the title.
  /// - [avatarBytes]: Optional image (e.g. contact photo) shown as a leading
  ///   avatar. Pass raw PNG/JPEG bytes as a [Uint8List].
  /// - [isDraggable]: Whether the user can drag the overlay around the screen.
  ///   Defaults to `true`.
  /// - [duration]: If provided, the overlay auto-dismisses after this duration.
  ///   A countdown progress bar is shown (requires `style.progress.showProgressBar`
  ///   to be `true`).
  /// - [style]: Full visual customization via [NativeOverlayStyle].
  ///
  /// Returns `true` if the overlay was displayed successfully.
  Future<bool> showOverlay({
    required String title,
    String? content,
    Uint8List? avatarBytes,
    NativeOverlayStyle style = const NativeOverlayStyle(),
    bool isDraggable = true,
    Duration? duration,
  }) {
    return FlutterNativeOverlayPlatform.instance.showOverlay(
      title: title,
      content: content,
      avatarBytes: avatarBytes,
      style: style,
      isDraggable: isDraggable,
      duration: duration,
    );
  }

  /// Shows a **custom Flutter widget** as a native overlay.
  ///
  /// Works on both **Android** and **iOS**.
  ///
  /// The [widget] is rendered off-screen, captured as a PNG image, and then
  /// displayed natively. This allows any Flutter widget to appear as an overlay.
  ///
  /// ### Parameters
  ///
  /// - [context]: A [BuildContext] with an [Overlay] ancestor (e.g. inside
  ///   a [MaterialApp]). Required to capture the widget.
  /// - [widget]: The Flutter widget to render as the overlay content.
  /// - [style]: Visual container customization. The [widget]'s rendered image
  ///   will be fitted inside the container shape defined here.
  /// - [isDraggable]: Whether the overlay can be dragged. Defaults to `true`.
  /// - [pixelRatio]: The resolution scale for capturing the widget.
  ///   Higher values produce sharper images. Defaults to `3.0`.
  /// - [duration]: Auto-dismiss the overlay after this duration.
  ///
  /// Returns `true` if the overlay was displayed successfully.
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

    return FlutterNativeOverlayPlatform.instance.showOverlay(
      customImageBytes: bytes,
      style: style,
      isDraggable: isDraggable,
      duration: duration,
    );
  }

  /// Hides and removes the currently active native overlay.
  ///
  /// Works on both **Android** and **iOS**.
  ///
  /// Returns `true` if an overlay was active and was successfully removed.
  Future<bool> hideOverlay() {
    return FlutterNativeOverlayPlatform.instance.hideOverlay();
  }

  /// A stream of interaction events from the native overlay.
  ///
  /// Works on both **Android** and **iOS**.
  ///
  /// Each event is a `Map<String, dynamic>` with at least an `event` key:
  ///
  /// | Event key          | Description                            |
  /// |--------------------|----------------------------------------|
  /// | `'overlay_clicked'`| The overlay body was tapped.           |
  /// | `'button_clicked'` | The action button was tapped.          |
  /// | `'drag_dismissed'` | The overlay was dragged to the dismiss zone. |
  ///
  /// ### Example
  ///
  /// ```dart
  /// final overlay = FlutterNativeOverlay();
  ///
  /// overlay.overlayEvents.listen((event) {
  ///   final type = event['event'];
  ///   if (type == 'button_clicked') {
  ///     print('Action button was pressed!');
  ///   }
  /// });
  /// ```
  Stream<Map<String, dynamic>> get overlayEvents {
    return FlutterNativeOverlayPlatform.instance.overlayEvents;
  }

  /// Returns the native inset padding in logical pixels for edge-to-edge layouts.
  ///
  /// Works on both **Android** and **iOS**.
  ///
  /// Useful for positioning overlays precisely relative to system bars
  /// (status bar, navigation bar, notch, Dynamic Island).
  ///
  /// Returns a map with keys: `'top'`, `'bottom'`, `'left'`, `'right'`.
  ///
  /// ### Example
  ///
  /// ```dart
  /// final padding = await overlay.getNativePadding();
  /// final topInset = padding['top'] ?? 0.0;
  /// ```
  Future<Map<String, double>> getNativePadding() {
    return FlutterNativeOverlayPlatform.instance.getNativePadding();
  }

  /// Checks whether the app has the `SYSTEM_ALERT_WINDOW` permission.
  ///
  /// **Android only.** On iOS, this always returns `true` as no permission is
  /// required for native overlays.
  ///
  /// You must call this before [showOverlay] on Android.
  ///
  /// ```dart
  /// if (Platform.isAndroid) {
  ///   final hasPermission = await overlay.checkOverlayPermission();
  ///   if (!hasPermission) await overlay.requestOverlayPermission();
  /// }
  /// ```
  Future<bool> checkOverlayPermission() {
    return FlutterNativeOverlayPlatform.instance.checkOverlayPermission();
  }

  /// Opens the Android system settings page to request the
  /// `SYSTEM_ALERT_WINDOW` (overlay) permission.
  ///
  /// **Android only.** On iOS, this is a no-op and returns `true`.
  ///
  /// This navigates the user to the OS settings screen. After the user grants
  /// or denies permission and returns to the app, call [checkOverlayPermission]
  /// again to verify the result.
  ///
  /// Returns `true` after navigating to the settings page.
  Future<bool> requestOverlayPermission() {
    return FlutterNativeOverlayPlatform.instance.requestOverlayPermission();
  }

  /// Starts an iOS Live Activity, displayed in the Dynamic Island and on the
  /// Lock Screen.
  ///
  /// **iOS only.** On Android, this is a no-op and returns `false`.
  ///
  /// Starts an iOS 16.2+ Live Activity shown on the Lock Screen.
  ///
  /// **iOS only.** On Android, this is a no-op.
  ///
  /// Requires a Widget Extension configured in your Xcode project.
  /// See the plugin README for setup instructions.
  ///
  /// - [title]: The primary heading shown on the lock screen.
  /// - [content]: The secondary description or status text.
  /// - [progress]: Optional 0.0–1.0 progress value.
  ///
  /// Returns the **activity ID** string on success, or `null` on failure.
  /// Save this ID — you'll need it to update or end the activity.
  ///
  /// ```dart
  /// final activityId = await overlay.startLiveActivity(
  ///   title: 'Your Order',
  ///   content: 'Arriving in 10 minutes',
  ///   progress: 0.4,
  /// );
  /// ```
  Future<String?> startLiveActivity({
    required String title,
    required String content,
    double? progress,
  }) {
    return FlutterNativeOverlayPlatform.instance.startLiveActivity(
      title: title,
      content: content,
      progress: progress,
    );
  }

  /// Updates the content of an active iOS Live Activity.
  ///
  /// **iOS only.** On Android, this is a no-op and returns `false`.
  ///
  /// - [activityId]: The ID returned by [startLiveActivity].
  /// - [title]: Updated heading (optional, keeps current if omitted).
  /// - [content]: Updated status text (optional, keeps current if omitted).
  /// - [progress]: Updated progress 0.0–1.0 (optional).
  ///
  /// ```dart
  /// await overlay.updateLiveActivity(
  ///   activityId: activityId!,
  ///   content: 'Arriving in 5 minutes',
  ///   progress: 0.8,
  /// );
  /// ```
  Future<bool> updateLiveActivity({
    required String activityId,
    String? title,
    String? content,
    double? progress,
  }) {
    return FlutterNativeOverlayPlatform.instance.updateLiveActivity(
      activityId: activityId,
      title: title,
      content: content,
      progress: progress,
    );
  }

  /// Ends and removes the active iOS Live Activity.
  ///
  /// **iOS only.** On Android, this is a no-op and returns `false`.
  ///
  /// - [activityId]: The ID returned by [startLiveActivity].
  ///   If omitted, ALL active Live Activities are ended.
  ///
  /// ```dart
  /// await overlay.endLiveActivity(activityId: activityId);
  /// // or end all:
  /// await overlay.endLiveActivity();
  /// ```
  Future<bool> endLiveActivity({String? activityId}) {
    return FlutterNativeOverlayPlatform.instance.endLiveActivity(
      activityId: activityId,
    );
  }

  /// Renders any Flutter [widget] off-screen and returns its raw PNG bytes.
  ///
  /// This is used internally by [showCustom] but can also be used directly
  /// if you want to pre-render a widget before displaying it.
  ///
  /// Requires a [BuildContext] that has an [Overlay] ancestor (e.g. inside a
  /// [MaterialApp] or [Navigator]).
  ///
  /// - [pixelRatio]: Rendering resolution multiplier. Defaults to `3.0`.
  ///
  /// Returns `null` if rendering fails.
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
        final boundary = repaintKey.currentContext?.findRenderObject()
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
