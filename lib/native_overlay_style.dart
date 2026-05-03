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
enum OverlayShape { rounded, square, circle }

/// Defines the visual styling for the native overlay.
class NativeOverlayStyle {
  /// Container styling (background, shape, position, size).
  final NativeContainerStyle container;

  /// Text styling (colors, font sizes).
  final NativeContentStyle content;

  /// Action button styling.
  final NativeButtonStyle button;

  /// Avatar/Leading image styling.
  final NativeAvatarStyle avatar;

  const NativeOverlayStyle({
    this.container = const NativeContainerStyle(),
    this.content = const NativeContentStyle(),
    this.button = const NativeButtonStyle(),
    this.avatar = const NativeAvatarStyle(),
  });

  /// Creates a copy of this style with the given fields replaced.
  NativeOverlayStyle copyWith({
    NativeContainerStyle? container,
    NativeContentStyle? content,
    NativeButtonStyle? button,
    NativeAvatarStyle? avatar,
  }) {
    return NativeOverlayStyle(
      container: container ?? this.container,
      content: content ?? this.content,
      button: button ?? this.button,
      avatar: avatar ?? this.avatar,
    );
  }

  /// Converts the style to a map for the MethodChannel.
  Map<String, dynamic> toMap() {
    return {
      ...container.toMap(),
      ...content.toMap(),
      ...button.toMap(),
      ...avatar.toMap(),
    };
  }
}

/// Styling for the overlay's outer container.
class NativeContainerStyle {
  final Color backgroundColor;
  final OverlayShape shape;
  final double borderRadius;
  final OverlayPosition position;
  final int xOffset;
  final int yOffset;
  final double? width;
  final double? height;
  final NativeEdgeInsets padding;

  const NativeContainerStyle({
    this.backgroundColor = const Color(0xFF121212),
    this.shape = OverlayShape.rounded,
    this.borderRadius = 16.0,
    this.position = OverlayPosition.top,
    this.xOffset = 0,
    this.yOffset = 100,
    this.width,
    this.height,
    this.padding = const NativeEdgeInsets.all(16.0),
  });

  NativeContainerStyle copyWith({
    Color? backgroundColor,
    OverlayShape? shape,
    double? borderRadius,
    OverlayPosition? position,
    int? xOffset,
    int? yOffset,
    double? width,
    double? height,
    NativeEdgeInsets? padding,
  }) {
    return NativeContainerStyle(
      backgroundColor: backgroundColor ?? this.backgroundColor,
      shape: shape ?? this.shape,
      borderRadius: borderRadius ?? this.borderRadius,
      position: position ?? this.position,
      xOffset: xOffset ?? this.xOffset,
      yOffset: yOffset ?? this.yOffset,
      width: width ?? this.width,
      height: height ?? this.height,
      padding: padding ?? this.padding,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'backgroundColor': backgroundColor.toARGB32(),
      'shape': shape.name,
      'borderRadius': borderRadius,
      'position': position.name,
      'xOffset': xOffset,
      'yOffset': yOffset,
      'paddingLeft': padding.left,
      'paddingTop': padding.top,
      'paddingRight': padding.right,
      'paddingBottom': padding.bottom,
      if (width != null) 'width': width,
      if (height != null) 'height': height,
    };
  }
}

/// A simplified version of EdgeInsets for native passing.
class NativeEdgeInsets {
  final double left;
  final double top;
  final double right;
  final double bottom;

  const NativeEdgeInsets.all(double value)
    : left = value,
      top = value,
      right = value,
      bottom = value;

  const NativeEdgeInsets.only({
    this.left = 0.0,
    this.top = 0.0,
    this.right = 0.0,
    this.bottom = 0.0,
  });

  const NativeEdgeInsets.symmetric({
    double horizontal = 0.0,
    double vertical = 0.0,
  }) : left = horizontal,
       right = horizontal,
       top = vertical,
       bottom = vertical;
}

/// Styling for the text content within the overlay.
class NativeContentStyle {
  final Color titleColor;
  final double titleFontSize;
  final Color textColor;
  final double contentFontSize;

  const NativeContentStyle({
    this.titleColor = const Color(0xFFFFFFFF),
    this.titleFontSize = 18.0,
    this.textColor = const Color(0xB3FFFFFF), // White70
    this.contentFontSize = 14.0,
  });

  NativeContentStyle copyWith({
    Color? titleColor,
    double? titleFontSize,
    Color? textColor,
    double? contentFontSize,
  }) {
    return NativeContentStyle(
      titleColor: titleColor ?? this.titleColor,
      titleFontSize: titleFontSize ?? this.titleFontSize,
      textColor: textColor ?? this.textColor,
      contentFontSize: contentFontSize ?? this.contentFontSize,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'titleColor': titleColor.toARGB32(),
      'titleFontSize': titleFontSize,
      'textColor': textColor.toARGB32(),
      'contentFontSize': contentFontSize,
    };
  }
}

/// Styling for the optional action button.
class NativeButtonStyle {
  final bool showButton;
  final String text;
  final Color backgroundColor;
  final Color textColor;
  final double fontSize;

  const NativeButtonStyle({
    this.showButton = false,
    this.text = 'Close',
    this.backgroundColor = const Color(0xFF424242), // Grey 800
    this.textColor = const Color(0xFFFFFFFF),
    this.fontSize = 14.0,
  });

  NativeButtonStyle copyWith({
    bool? showButton,
    String? text,
    Color? backgroundColor,
    Color? textColor,
    double? fontSize,
  }) {
    return NativeButtonStyle(
      showButton: showButton ?? this.showButton,
      text: text ?? this.text,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      textColor: textColor ?? this.textColor,
      fontSize: fontSize ?? this.fontSize,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'showButton': showButton,
      'buttonText': text,
      'buttonBackgroundColor': backgroundColor.toARGB32(),
      'buttonTextColor': textColor.toARGB32(),
      'buttonFontSize': fontSize,
    };
  }
}

/// Styling for the optional avatar/leading image.
class NativeAvatarStyle {
  final double size;
  final double borderRadius;

  const NativeAvatarStyle({this.size = 48.0, this.borderRadius = 24.0});

  NativeAvatarStyle copyWith({double? size, double? borderRadius}) {
    return NativeAvatarStyle(
      size: size ?? this.size,
      borderRadius: borderRadius ?? this.borderRadius,
    );
  }

  Map<String, dynamic> toMap() {
    return {'avatarSize': size, 'avatarBorderRadius': borderRadius};
  }
}
