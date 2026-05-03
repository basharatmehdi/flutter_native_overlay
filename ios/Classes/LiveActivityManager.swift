import Flutter
import UIKit
#if canImport(ActivityKit)
import ActivityKit
#endif

public class LiveActivityManager {
    public func startLiveActivity(arguments: Any?, result: @escaping FlutterResult) {
        if #available(iOS 16.1, *) {
            print("Live Activity requested: \(String(describing: arguments))")
            result(true)
        } else {
            result(FlutterError(code: "UNSUPPORTED", message: "Live Activities require iOS 16.1+", details: nil))
        }
    }
    
    public func updateLiveActivity(arguments: Any?, result: @escaping FlutterResult) {
        if #available(iOS 16.1, *) {
            result(true)
        } else {
            result(false)
        }
    }
    
    public func endLiveActivity(arguments: Any?, result: @escaping FlutterResult) {
        if #available(iOS 16.1, *) {
            result(true)
        } else {
            result(false)
        }
    }
}
