import 'package:flutter/painting.dart';

/// The position of the overlay on the screen.
enum OverlayPosition {
  /// Centered on the screen.
  center,

  /// Centered horizontally at the top of the screen.
  top,

  /// Centered horizontally at the bottom of the screen.
  bottom,

  /// Top-left corner of the screen.
  topLeft,

  /// Top-right corner of the screen.
  topRight,

  /// Bottom-left corner of the screen.
  bottomLeft,

  /// Bottom-right corner of the screen.
  bottomRight,
}

/// The shape of the overlay container.
enum OverlayShape {
  /// Uses [NativeContainerStyle.borderRadius] for corner rounding (default).
  rounded,

  /// Forces sharp corners (borderRadius = 0).
  square,

  /// Clips the overlay into a perfect circle.
  circle,
}

/// Defines the visual styling for the native overlay.
class NativeOverlayStyle {
  /// Container styling (background, shape, position, size, padding).
  final NativeContainerStyle container;

  /// Text styling (colors, font sizes).
  final NativeContentStyle content;

  /// Action button styling.
  final NativeButtonStyle button;

  /// Avatar/Leading image styling.
  final NativeAvatarStyle avatar;

  /// Progress bar styling for auto-dismiss overlays.
  final NativeProgressStyle progress;

  /// Creates a [NativeOverlayStyle] instance.
  const NativeOverlayStyle({
    this.container = const NativeContainerStyle(),
    this.content = const NativeContentStyle(),
    this.button = const NativeButtonStyle(),
    this.avatar = const NativeAvatarStyle(),
    this.progress = const NativeProgressStyle(),
  });

  /// Creates a copy of this style with the given fields replaced.
  NativeOverlayStyle copyWith({
    NativeContainerStyle? container,
    NativeContentStyle? content,
    NativeButtonStyle? button,
    NativeAvatarStyle? avatar,
    NativeProgressStyle? progress,
  }) {
    return NativeOverlayStyle(
      container: container ?? this.container,
      content: content ?? this.content,
      button: button ?? this.button,
      avatar: avatar ?? this.avatar,
      progress: progress ?? this.progress,
    );
  }

  /// Converts the style to a map for the MethodChannel.
  Map<String, dynamic> toMap() {
    return {
      ...container.toMap(),
      ...content.toMap(),
      ...button.toMap(),
      ...avatar.toMap(),
      ...progress.toMap(),
    };
  }
}

/// Styling for the overlay's outer container.
class NativeContainerStyle {
  /// The background color of the overlay card.
  final Color backgroundColor;

  /// The shape of the overlay container. Defaults to [OverlayShape.rounded].
  final OverlayShape shape;

  /// The corner radius of the overlay card. Only used for [OverlayShape.rounded].
  final double borderRadius;

  /// The gravity/position of the overlay on the screen.
  final OverlayPosition position;

  /// The horizontal offset from the defined position.
  final int xOffset;

  /// The vertical offset from the defined position.
  final int yOffset;

  /// Optional fixed width of the overlay in logical pixels.
  final double? width;

  /// Optional fixed height of the overlay in logical pixels.
  final double? height;

  /// The padding inside the container. Defaults to 16.0 on all sides.
  final NativeEdgeInsets padding;

  /// Creates a [NativeContainerStyle] instance.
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

  /// Creates a copy of this container style with the given fields replaced.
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

  /// Converts the container style to a map for the MethodChannel.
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

/// A simplified version of EdgeInsets for passing padding to the native layer.
class NativeEdgeInsets {
  /// Padding on the left side.
  final double left;

  /// Padding on the top side.
  final double top;

  /// Padding on the right side.
  final double right;

  /// Padding on the bottom side.
  final double bottom;

  /// Creates offsets where all sides are the same [value].
  const NativeEdgeInsets.all(double value)
      : left = value,
        top = value,
        right = value,
        bottom = value;

  /// Creates offsets where only the specified sides have non-zero values.
  const NativeEdgeInsets.only({
    this.left = 0.0,
    this.top = 0.0,
    this.right = 0.0,
    this.bottom = 0.0,
  });

  /// Creates offsets with symmetrical [horizontal] and [vertical] values.
  const NativeEdgeInsets.symmetric({
    double horizontal = 0.0,
    double vertical = 0.0,
  })  : left = horizontal,
        right = horizontal,
        top = vertical,
        bottom = vertical;
}

/// Styling for the text content within the overlay.
class NativeContentStyle {
  /// The color of the title text.
  final Color titleColor;

  /// The font size of the title text. Defaults to 18.0.
  final double titleFontSize;

  /// The color of the main content text.
  final Color textColor;

  /// The font size of the content text. Defaults to 14.0.
  final double contentFontSize;

  /// Creates a [NativeContentStyle] instance.
  const NativeContentStyle({
    this.titleColor = const Color(0xFFFFFFFF),
    this.titleFontSize = 18.0,
    this.textColor = const Color(0xB3FFFFFF), // White70
    this.contentFontSize = 14.0,
  });

  /// Creates a copy of this content style with the given fields replaced.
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

  /// Converts the content style to a map for the MethodChannel.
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
  /// Whether to show the action button. Defaults to false.
  final bool showButton;

  /// The text to display on the action button.
  final String text;

  /// The background color of the action button.
  final Color backgroundColor;

  /// The text color of the action button.
  final Color textColor;

  /// The font size of the button text. Defaults to 14.0.
  final double fontSize;

  /// Creates a [NativeButtonStyle] instance.
  const NativeButtonStyle({
    this.showButton = false,
    this.text = 'Close',
    this.backgroundColor = const Color(0xFF424242), // Grey 800
    this.textColor = const Color(0xFFFFFFFF),
    this.fontSize = 14.0,
  });

  /// Creates a copy of this button style with the given fields replaced.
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

  /// Converts the button style to a map for the MethodChannel.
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
  /// The size of the avatar/image in logical pixels. Defaults to 48.0.
  final double size;

  /// The corner radius of the avatar image. Defaults to 24.0 (circular).
  final double borderRadius;

  /// Creates a [NativeAvatarStyle] instance.
  const NativeAvatarStyle({
    this.size = 48.0,
    this.borderRadius = 24.0,
  });

  /// Creates a copy of this avatar style with the given fields replaced.
  NativeAvatarStyle copyWith({
    double? size,
    double? borderRadius,
  }) {
    return NativeAvatarStyle(
      size: size ?? this.size,
      borderRadius: borderRadius ?? this.borderRadius,
    );
  }

  /// Converts the avatar style to a map for the MethodChannel.
  Map<String, dynamic> toMap() {
    return {
      'avatarSize': size,
      'avatarBorderRadius': borderRadius,
    };
  }
}

/// Styling for the auto-dismiss progress bar.
class NativeProgressStyle {
  /// Whether to show the progress bar. Only works if a duration is provided.
  final bool showProgressBar;

  /// The color of the progress bar.
  final Color color;

  /// The height of the progress bar. Defaults to 4.0.
  final double height;

  /// Creates a [NativeProgressStyle] instance.
  const NativeProgressStyle({
    this.showProgressBar = true,
    this.color = const Color(0xFF4CAF50), // Green 500
    this.height = 4.0,
  });

  /// Creates a copy of this progress style with the given fields replaced.
  NativeProgressStyle copyWith({
    bool? showProgressBar,
    Color? color,
    double? height,
  }) {
    return NativeProgressStyle(
      showProgressBar: showProgressBar ?? this.showProgressBar,
      color: color ?? this.color,
      height: height ?? this.height,
    );
  }

  /// Converts the progress style to a map for the MethodChannel.
  Map<String, dynamic> toMap() {
    return {
      'showProgressBar': showProgressBar,
      'progressBarColor': color.toARGB32(),
      'progressBarHeight': height,
    };
  }
}
