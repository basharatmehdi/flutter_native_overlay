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
    };
  }
}
