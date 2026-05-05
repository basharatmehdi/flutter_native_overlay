import Flutter
import UIKit

#if canImport(ActivityKit)
import ActivityKit

/// Shared Activity Attributes for the NativeOverlay Live Activity.
@available(iOS 16.2, *)
public struct NativeOverlayActivityAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        public var title: String
        public var content: String
        public var progress: Double?

        public init(title: String, content: String, progress: Double? = nil) {
            self.title = title
            self.content = content
            self.progress = progress
        }
    }

    public var activityId: String
    public init(activityId: String = UUID().uuidString) {
        self.activityId = activityId
    }
}
#endif

public class LiveActivityManager {

    #if canImport(ActivityKit)
    @available(iOS 16.2, *)
    private var activities: [String: Activity<NativeOverlayActivityAttributes>] {
        get { _activities as? [String: Activity<NativeOverlayActivityAttributes>] ?? [:] }
        set { _activities = newValue }
    }
    #endif
    
    // Type-erased storage to avoid compilation errors when ActivityKit is missing
    private var _activities: Any = [String: AnyObject]()

    public func startLiveActivity(arguments: Any?, result: @escaping FlutterResult) {
        #if canImport(ActivityKit)
        guard #available(iOS 16.2, *) else {
            result(FlutterError(code: "UNSUPPORTED", message: "iOS 16.2+ required", details: nil))
            return
        }

        guard let args = arguments as? [String: Any] else {
            result(FlutterError(code: "INVALID_ARGS", message: "Arguments missing", details: nil))
            return
        }

        let title    = args["title"]    as? String ?? ""
        let content  = args["content"]  as? String ?? ""
        let progress = args["progress"] as? Double

        let attributes = NativeOverlayActivityAttributes()
        let initialState = NativeOverlayActivityAttributes.ContentState(title: title, content: content, progress: progress)

        do {
            let activity = try Activity<NativeOverlayActivityAttributes>.request(
                attributes: attributes,
                content: ActivityContent(state: initialState, staleDate: nil),
                pushType: nil
            )
            activities[activity.id] = activity
            result(activity.id)
        } catch {
            result(FlutterError(code: "START_FAILED", message: error.localizedDescription, details: nil))
        }
        #else
        result(FlutterError(code: "UNSUPPORTED", message: "ActivityKit not available", details: nil))
        #endif
    }

    public func updateLiveActivity(arguments: Any?, result: @escaping FlutterResult) {
        #if canImport(ActivityKit)
        guard #available(iOS 16.2, *) else {
            result(false)
            return
        }

        guard let args = arguments as? [String: Any],
              let activityId = args["activityId"] as? String,
              let activity = activities[activityId] else {
            result(false)
            return
        }

        let title    = args["title"]    as? String ?? activity.content.state.title
        let content  = args["content"]  as? String ?? activity.content.state.content
        let progress = args["progress"] as? Double

        let updatedState = NativeOverlayActivityAttributes.ContentState(title: title, content: content, progress: progress)

        Task {
            await activity.update(ActivityContent(state: updatedState, staleDate: nil))
            result(true)
        }
        #else
        result(false)
        #endif
    }

    public func endLiveActivity(arguments: Any?, result: @escaping FlutterResult) {
        #if canImport(ActivityKit)
        guard #available(iOS 16.2, *) else {
            result(false)
            return
        }

        if let args = arguments as? [String: Any],
           let activityId = args["activityId"] as? String,
           let activity = activities[activityId] {
            Task {
                await activity.end(nil, dismissalPolicy: .immediate)
                self.activities.removeValue(forKey: activityId)
                result(true)
            }
        } else {
            Task {
                for activity in Activity<NativeOverlayActivityAttributes>.activities {
                    await activity.end(nil, dismissalPolicy: .immediate)
                }
                self.activities.removeAll()
                result(true)
            }
        }
        #else
        result(false)
        #endif
    }
}
