import 'package:flutter/painting.dart';

/// The position of the overlay on the screen.
enum OverlayPosition {
  center,
  top,
  bottom,
  topLeft,
  topRight,
  bottomLeft,
  bottomRight,
}

/// The shape of the overlay container.
///
/// - [rounded]: Uses [NativeOverlayStyle.borderRadius] for corner rounding (default).
/// - [square]: Forces sharp corners (borderRadius = 0).
/// - [circle]: Clips the overlay into a perfect circle.
enum OverlayShape {
  rounded,
  square,
  circle,
}

/// Defines the visual styling for the native overlay.
class NativeOverlayStyle {
  /// The background color of the overlay card.
  final Color backgroundColor;

  /// The color of the title text.
  final Color titleColor;

  /// The color of the main content text.
  final Color textColor;

  /// The background color of the action button.
  final Color buttonBackgroundColor;

  /// The text color of the action button.
  final Color buttonTextColor;

  /// The corner radius of the overlay card and button.
  /// Only used when [shape] is [OverlayShape.rounded].
  final double borderRadius;

  /// The text to display on the action button.
  final String buttonText;

  /// Whether to show the action button. Defaults to false.
  final bool showButton;

  /// The gravity/position of the overlay on the screen.
  final OverlayPosition position;

  /// The horizontal offset from the defined position.
  final int xOffset;

  /// The vertical offset from the defined position.
  final int yOffset;

  /// The shape of the overlay container.
  /// Defaults to [OverlayShape.rounded].
  final OverlayShape shape;

  /// Optional fixed width of the overlay in logical pixels.
  /// If null, the overlay sizes itself to its content (WRAP_CONTENT).
  final double? width;

  /// Optional fixed height of the overlay in logical pixels.
  /// If null, the overlay sizes itself to its content (WRAP_CONTENT).
  final double? height;

  /// The font size of the title text. Defaults to 18.0.
  final double titleFontSize;

  /// The font size of the content text. Defaults to 14.0.
  final double contentFontSize;

  /// The font size of the button text. Defaults to 14.0.
  final double buttonFontSize;

  /// The size of the avatar/image if provided. Defaults to 48.0.
  final double avatarSize;

  /// The corner radius of the avatar image. Defaults to 24.0 (circular).
  final double avatarBorderRadius;

  const NativeOverlayStyle({
    this.backgroundColor = const Color(0xFF121212),
    this.titleColor = const Color(0xFFFFFFFF),
    this.textColor = const Color(0xB3FFFFFF), // White70
    this.buttonBackgroundColor = const Color(0xFF424242), // Grey 800
    this.buttonTextColor = const Color(0xFFFFFFFF),
    this.borderRadius = 16.0,
    this.buttonText = 'Close',
    this.showButton = false,
    this.position = OverlayPosition.top,
    this.xOffset = 0,
    this.yOffset = 100,
    this.shape = OverlayShape.rounded,
    this.width,
    this.height,
    this.titleFontSize = 18.0,
    this.contentFontSize = 14.0,
    this.buttonFontSize = 14.0,
    this.avatarSize = 48.0,
    this.avatarBorderRadius = 24.0,
  });

  /// Converts the style to a map for the MethodChannel.
  Map<String, dynamic> toMap() {
    return {
      'backgroundColor': backgroundColor.toARGB32(),
      'titleColor': titleColor.toARGB32(),
      'textColor': textColor.toARGB32(),
      'buttonBackgroundColor': buttonBackgroundColor.toARGB32(),
      'buttonTextColor': buttonTextColor.toARGB32(),
      'borderRadius': borderRadius,
      'buttonText': buttonText,
      'showButton': showButton,
      'position': position.name,
      'xOffset': xOffset,
      'yOffset': yOffset,
      'shape': shape.name,
      'titleFontSize': titleFontSize,
      'contentFontSize': contentFontSize,
      'buttonFontSize': buttonFontSize,
      'avatarSize': avatarSize,
      'avatarBorderRadius': avatarBorderRadius,
      if (width != null) 'width': width,
      if (height != null) 'height': height,
    };
  }
}
