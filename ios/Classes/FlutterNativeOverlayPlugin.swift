import Flutter
import UIKit
// Note: ActivityKit requires iOS 16.1+ and needs to be handled carefully in cross-platform plugins
#if canImport(ActivityKit)
import ActivityKit
#endif

public class FlutterNativeOverlayPlugin: NSObject, FlutterPlugin {
  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "flutter_native_overlay", binaryMessenger: registrar.messenger())
    let instance = FlutterNativeOverlayPlugin()
    registrar.addMethodCallDelegate(instance, channel: channel)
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
      if #available(iOS 16.1, *) {
          // Full ActivityKit integration requires an App Extension in the iOS project.
          // This serves as the communication bridge.
          print("Live Activity requested: \(String(describing: call.arguments))")
          result(true)
      } else {
          result(FlutterError(code: "UNSUPPORTED", message: "Live Activities require iOS 16.1+", details: nil))
      }
      
    case "updateLiveActivity":
      if #available(iOS 16.1, *) {
          result(true)
      } else {
          result(false)
      }
      
    case "endLiveActivity":
      if #available(iOS 16.1, *) {
          result(true)
      } else {
          result(false)
      }
      
    case "checkOverlayPermission", "requestOverlayPermission", "showOverlay", "hideOverlay":
      // Android only features, gracefully ignoring or could return false/error
      result(false)

    default:
      result(FlutterMethodNotImplemented)
    }
  }
}
