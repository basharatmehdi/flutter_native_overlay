import Flutter

public class OverlayEventHandler: NSObject, FlutterStreamHandler {
    private(set) var currentSink: FlutterEventSink?

    public func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
        self.currentSink = events
        return nil
    }

    public func onCancel(withArguments arguments: Any?) -> FlutterError? {
        self.currentSink = nil
        return nil
    }

    public func sendEvent(event: [String: Any]) {
        currentSink?(event)
    }
}
