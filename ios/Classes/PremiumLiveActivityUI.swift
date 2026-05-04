import SwiftUI
import WidgetKit

#if canImport(ActivityKit)
import ActivityKit

@available(iOS 16.2, *)
struct NativeOverlayLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: NativeOverlayActivityAttributes.self) { context in
            // --- LOCK SCREEN UI ---
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    ZStack {
                        Circle()
                            .fill(LinearGradient(colors: [.blue, .purple], startPoint: .topLeading, endPoint: .bottomTrailing))
                            .frame(width: 38, height: 38)
                        Image(systemName: "bolt.fill")
                            .foregroundColor(.white)
                            .font(.system(size: 18, weight: .bold))
                    }
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text(context.state.title)
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.primary)
                        Text(context.state.content)
                            .font(.system(size: 14))
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                    
                    if let progress = context.state.progress {
                        Text("\(Int(progress * 100))%")
                            .font(.system(size: 18, weight: .black, design: .rounded))
                            .foregroundStyle(LinearGradient(colors: [.blue, .purple], startPoint: .leading, endPoint: .trailing))
                    }
                }
                
                if let progress = context.state.progress {
                    ProgressView(value: progress)
                        .progressViewStyle(PremiumProgressStyle())
                }
            }
            .padding()
            .background(Color.black.opacity(0.8)) // Compatible fallback for background
        } dynamicIsland: { context in
            DynamicIsland {
                // --- EXPANDED VIEW ---
                DynamicIslandExpandedRegion(.leading) {
                    HStack {
                        Image(systemName: "bolt.circle.fill")
                            .resizable()
                            .frame(width: 24, height: 24)
                            .foregroundStyle(.blue)
                        Text("Active")
                            .font(.system(size: 14, weight: .bold))
                    }
                }
                DynamicIslandExpandedRegion(.trailing) {
                    if let progress = context.state.progress {
                        Text("\(Int(progress * 100))%")
                            .font(.system(size: 14, weight: .bold))
                            .monospacedDigit()
                    }
                }
                DynamicIslandExpandedRegion(.bottom) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(context.state.title)
                            .font(.system(size: 18, weight: .semibold))
                        
                        if let progress = context.state.progress {
                            ProgressView(value: progress)
                                .progressViewStyle(PremiumProgressStyle())
                        }
                        
                        Text(context.state.content)
                            .font(.system(size: 14))
                            .foregroundColor(.secondary)
                    }
                    .padding(.top, 4)
                }
            } compactLeading: {
                Image(systemName: "bolt.fill")
                    .foregroundStyle(.blue)
            } compactTrailing: {
                if let progress = context.state.progress {
                    Text("\(Int(progress * 100))%")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(.blue)
                }
            } minimal: {
                Image(systemName: "bolt.fill")
                    .foregroundStyle(.blue)
            }
        }
    }
}

@available(iOS 16.2, *)
struct PremiumProgressStyle: ProgressViewStyle {
    func makeBody(configuration: Configuration) -> some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.gray.opacity(0.2))
                    .frame(height: 8)
                
                RoundedRectangle(cornerRadius: 10)
                    .fill(LinearGradient(colors: [.blue, .purple], startPoint: .leading, endPoint: .trailing))
                    .frame(width: CGFloat(configuration.fractionCompleted ?? 0) * geometry.size.width, height: 8)
                    .shadow(color: .blue.opacity(0.3), radius: 4, x: 0, y: 2)
            }
        }
        .frame(height: 8)
    }
}
#endif
