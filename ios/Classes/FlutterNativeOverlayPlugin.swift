import Flutter
import UIKit

public class FlutterNativeOverlayPlugin: NSObject, FlutterPlugin {
    private let liveActivityManager = LiveActivityManager()
    private let eventHandler = OverlayEventHandler()
    private let overlayManager = NativeOverlayManager()

    public static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(name: "flutter_native_overlay", binaryMessenger: registrar.messenger())
        let eventChannel = FlutterEventChannel(name: "flutter_native_overlay_events", binaryMessenger: registrar.messenger())
        
        let instance = FlutterNativeOverlayPlugin()
        registrar.addMethodCallDelegate(instance, channel: channel)
        eventChannel.setStreamHandler(instance.eventHandler)
    }

    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        // Forward the event sink into the overlay manager
        overlayManager.eventSink = eventHandler.currentSink

        switch call.method {

        // MARK: - Safe area padding
        case "getNativePadding":
            var insets = UIEdgeInsets.zero
            if #available(iOS 13.0, *) {
                let window = UIApplication.shared.windows.first { $0.isKeyWindow }
                insets = window?.safeAreaInsets ?? .zero
            } else {
                insets = UIApplication.shared.keyWindow?.safeAreaInsets ?? .zero
            }
            result([
                "top": Double(insets.top),
                "bottom": Double(insets.bottom),
                "left": Double(insets.left),
                "right": Double(insets.right),
            ])

        // MARK: - Overlay permission (iOS doesn't need it)
        case "checkOverlayPermission":
            result(true)

        case "requestOverlayPermission":
            result(true)

        // MARK: - Show overlay
        case "showOverlay":
            guard let args = call.arguments as? [String: Any] else {
                result(FlutterError(code: "INVALID_ARGS", message: "Arguments missing", details: nil))
                return
            }
            overlayManager.showOverlay(
                title:              args["title"] as? String,
                content:            args["content"] as? String,
                buttonText:         args["buttonText"] as? String,
                customImageBytes:   args["customImageBytes"] as? FlutterStandardTypedData,
                backgroundColor:    args["backgroundColor"] as? Int ?? 0xFF121212,
                titleColor:         args["titleColor"] as? Int ?? 0xFFFFFFFF,
                textColor:          args["textColor"] as? Int ?? 0xFFFFFFFF,
                buttonBgColor:      args["buttonBackgroundColor"] as? Int ?? 0xFF444444,
                buttonTextColor:    args["buttonTextColor"] as? Int ?? 0xFFFFFFFF,
                borderRadius:       args["borderRadius"] as? Double ?? 16,
                position:           args["position"] as? String ?? "top",
                xOffset:            args["xOffset"] as? Int ?? 0,
                yOffset:            args["yOffset"] as? Int ?? 16,
                showButton:         args["showButton"] as? Bool ?? false,
                shape:              args["shape"] as? String ?? "rounded",
                width:              args["width"] as? Double,
                height:             args["height"] as? Double,
                titleFontSize:      args["titleFontSize"] as? Double ?? 18,
                contentFontSize:    args["contentFontSize"] as? Double ?? 14,
                buttonFontSize:     args["buttonFontSize"] as? Double ?? 14,
                avatarBytes:        args["avatarBytes"] as? FlutterStandardTypedData,
                avatarSize:         args["avatarSize"] as? Double ?? 48,
                avatarBorderRadius: args["avatarBorderRadius"] as? Double ?? 24,
                paddingLeft:        args["paddingLeft"] as? Double ?? 16,
                paddingTop:         args["paddingTop"] as? Double ?? 16,
                paddingRight:       args["paddingRight"] as? Double ?? 16,
                paddingBottom:      args["paddingBottom"] as? Double ?? 16,
                isDraggable:        args["isDraggable"] as? Bool ?? true,
                durationMs:         args["durationMs"] as? Int,
                showProgressBar:    args["showProgressBar"] as? Bool ?? true,
                progressBarColor:   args["progressBarColor"] as? Int ?? 0xFF4CAF50,
                progressBarHeight:  args["progressBarHeight"] as? Double ?? 4
            )
            result(true)

        // MARK: - Hide overlay
        case "hideOverlay":
            overlayManager.hideOverlay()
            result(true)

        // MARK: - Live Activities
        case "startLiveActivity":
            liveActivityManager.startLiveActivity(arguments: call.arguments, result: result)

        case "updateLiveActivity":
            liveActivityManager.updateLiveActivity(arguments: call.arguments, result: result)

        case "endLiveActivity":
            liveActivityManager.endLiveActivity(arguments: call.arguments, result: result)

        default:
            result(FlutterMethodNotImplemented)
        }
    }
}
