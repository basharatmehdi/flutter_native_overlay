import Flutter
import UIKit

public class FlutterNativeOverlayPlugin: NSObject, FlutterPlugin {
  private let liveActivityManager = LiveActivityManager()
  private let eventHandler = OverlayEventHandler()

  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "flutter_native_overlay", binaryMessenger: registrar.messenger())
    let eventChannel = FlutterEventChannel(name: "flutter_native_overlay_events", binaryMessenger: registrar.messenger())
    
    let instance = FlutterNativeOverlayPlugin()
    registrar.addMethodCallDelegate(instance, channel: channel)
    eventChannel.setStreamHandler(instance.eventHandler)
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "getNativePadding":
      var insets = UIEdgeInsets.zero
      if #available(iOS 13.0, *) {
          let window = UIApplication.shared.windows.first { $0.isKeyWindow }
          insets = window?.safeAreaInsets ?? UIEdgeInsets.zero
      } else {
          insets = UIApplication.shared.keyWindow?.safeAreaInsets ?? UIEdgeInsets.zero
      }
      result([
        "top": Double(insets.top),
        "bottom": Double(insets.bottom),
        "left": Double(insets.left),
        "right": Double(insets.right)
      ])
      
    case "startLiveActivity":
      liveActivityManager.startLiveActivity(arguments: call.arguments, result: result)
      
    case "updateLiveActivity":
      liveActivityManager.updateLiveActivity(arguments: call.arguments, result: result)
      
    case "endLiveActivity":
      liveActivityManager.endLiveActivity(arguments: call.arguments, result: result)
      
    case "checkOverlayPermission", "requestOverlayPermission", "showOverlay", "hideOverlay":
      // Android only features, gracefully ignoring
      result(false)

    default:
      result(FlutterMethodNotImplemented)
    }
  }
}
