//
//  fischwidgetLiveActivity.swift
//  fischwidget
//
//  Created by jody on 25/06/26.
//

import ActivityKit
import WidgetKit
import SwiftUI
import Foundation

/// same palette as DesignColors.swift in the main app target -- duplicated here as plain RGB values since the
/// widget extension can't see the main target's Color(hex:) extension, and Live Activities need to stay self-contained
private extension Color {
    static let fischCream = Color(red: 0.988, green: 0.937, blue: 0.816) // FCEFD0
    static let fischSage = Color(red: 0.435, green: 0.686, blue: 0.561) // 6FAF8F
    static let fischHoney = Color(red: 0.949, green: 0.875, blue: 0.702) // F2DFB3
    static let fischCoral = Color(red: 0.910, green: 0.420, blue: 0.420) // E86B6B
    static let fischInk = Color(red: 0.180, green: 0.180, blue: 0.180) // 2E2E2E
}

struct fischwidgetLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: FocusActivityAttributes.self) { context in
            FocusLockScreenView(context: context)
                .activityBackgroundTint(Color.fischCream)
                .activitySystemActionForegroundColor(Color.fischInk)

        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    petBadge(context.attributes.petImageName, size: 46)
                        .padding(.leading, 6)
                }

                DynamicIslandExpandedRegion(.trailing) {
                    timerStack(context, alignment: .trailing)
                        .padding(.trailing, 6)
                }

                DynamicIslandExpandedRegion(.center) {
                    VStack(spacing: 2) {
                        Text(context.attributes.petName)
                            .font(.custom("Pixelify Sans", size: 16))
                            .foregroundStyle(.white)
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)

                        Text(context.state.isCompleted ? "session complete" : context.state.isPaused ? "taking a break" : "focus mode")
                            .font(.custom("Pixelify Sans", size: 11))
                            .foregroundStyle(.white.opacity(0.62))
                            .lineLimit(1)
                    }
                    .frame(maxWidth: .infinity)
                }

                DynamicIslandExpandedRegion(.bottom) {
                    if context.state.isCompleted {
                        Link(destination: URL(string: "fisch://done")!) {
                            HStack {
                                Image(systemName: "checkmark.circle.fill")
                                Text("Tap to open Fisch")
                            }
                            .font(.custom("Pixelify Sans", size: 14))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity, minHeight: 36)
                            .background(Color.fischSage, in: Capsule())
                        }
                    } else {
                        HStack(spacing: 10) {
                            HStack(spacing: 10) {
                                Link(destination: URL(string: "fisch://pause")!) {
                                    islandControlLabel(
                                        context.state.isPaused ? "Resume" : "Pause",
                                        systemImage: context.state.isPaused ? "play.fill" : "pause.fill"
                                    )
                                }
                                .foregroundStyle(.white)
                                .background(Color.fischSage, in: Capsule())
                                Link(destination: URL(string: "fisch://stop")!) {
                                    islandControlLabel("Stop", systemImage: "stop.fill")
                                }
                                .foregroundStyle(.white)
                                .background(Color.fischCoral, in: Capsule())
                            }
                            .padding(.horizontal, 6)
                            .padding(.top, 8)
                        }
                    }
                }

            } compactLeading: {
                petBadge(context.attributes.petImageName, size: 22)

            } compactTrailing: {
                remainingTimeText(context)
                    .font(.custom("Pixelify Sans", size: 15).monospacedDigit())
                    .fontWeight(.semibold)
                    .frame(width: 46, alignment: .trailing)

            } minimal: {
                petBadge(context.attributes.petImageName, size: 20)
            }
        }
    }

    @ViewBuilder
    private func petBadge(_ imageName: String, size: CGFloat) -> some View {
        Image(imageName)
            .resizable()
            .interpolation(.none)
            .scaledToFit()
            .frame(width: size, height: size)
            .padding(size * 0.16)
            .background(Circle().fill(Color.fischHoney))
    }

    private func timerStack(
        _ context: ActivityViewContext<FocusActivityAttributes>,
        alignment: HorizontalAlignment
    ) -> some View {
        VStack(alignment: alignment, spacing: 2) {
            Text(context.state.isCompleted ? "Finished!" : context.state.isPaused ? "Paused" : "Time left")
                .font(.custom("Pixelify Sans", size: 11))
                .foregroundStyle(.white.opacity(0.6))
                .frame(width: 66, alignment: .center)

            remainingTimeText(context)
                .font(.custom("Pixelify Sans", size: 19).monospacedDigit())
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .frame(width: 55, alignment: .center)
        }
    }

    private func islandControlLabel(_ title: String, systemImage: String) -> some View {
        Label(title, systemImage: systemImage)
            .font(.custom("Pixelify Sans", size: 13))
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .frame(maxWidth: .infinity, minHeight: 34)
            .padding(.horizontal, 4)
    }

    @ViewBuilder
    private func remainingTimeText(
        _ context: ActivityViewContext<FocusActivityAttributes>
    ) -> some View {
        if context.state.isCompleted {
            Text("DONE!")
        }
        else if context.state.isPaused {
            Text(formatSeconds(context.state.pausedRemainingSeconds ?? 0))
        }
        else {
            Text(timerInterval: Date.now...context.state.endDate,
                 countsDown: true)
        }
    }

    private func formatSeconds(_ seconds: TimeInterval) -> String {
        let total = max(0, Int(seconds))
        let minutes = total / 60
        let seconds = total % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

struct FocusLockScreenView: View {
    let context: ActivityViewContext<FocusActivityAttributes>

    var body: some View {
        HStack(spacing: 14) {
            petBadge

            VStack(alignment: .leading, spacing: 5) {
                Text(context.attributes.petName)
                    .font(.custom("Pixelify Sans", size: 19))
                    .foregroundStyle(Color.fischInk)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)

                Text(context.state.isCompleted ? "Finished!" : context.state.isPaused ? "Paused" : "Focusing")
                    .font(.custom("Pixelify Sans", size: 12))
                    .foregroundStyle(Color.fischInk.opacity(0.55))
                    .background(Capsule().fill(Color.white.opacity(0.55)))

                remainingTimeText
                    .font(.custom("Pixelify Sans", size: 25).monospacedDigit())
                    .foregroundStyle(Color.fischInk)
                    .lineLimit(1)
            }

            Spacer(minLength: 4)

            if context.state.isCompleted {
                Text("Tap to return to fisch")
                    .font(.custom("Pixelify Sans", size: 13))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(Color.fischInk)
            }
            else {
                controls
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }

    private var petBadge: some View {
        Image(context.attributes.petImageName)
            .resizable()
            .interpolation(.none)
            .scaledToFit()
            .frame(width: 52, height: 52)
            .padding(8)
            .background(Circle().fill(Color.fischHoney))
    }

    private var controls: some View {
        HStack(spacing: 8) {
            Link(destination: URL(string: "fisch://pause")!) {
                Image(systemName: context.state.isPaused ? "play.fill" : "pause.fill")
                    .font(.system(size: 13, weight: .bold))
                    .frame(width: 34, height: 34)
                    .foregroundStyle(.white)
                    .background(Color.fischSage, in: Circle())
            }

            Link(destination: URL(string: "fisch://stop")!) {
                Image(systemName: "stop.fill")
                    .font(.system(size: 13, weight: .bold))
                    .frame(width: 34, height: 34)
                    .foregroundStyle(.white)
                    .background(Color.fischCoral, in: Circle())
            }
        }
    }

    @ViewBuilder
    private var remainingTimeText: some View {
        if context.state.isCompleted {
            Text("DONE!")
        } else if context.state.isPaused {
            Text(formatSeconds(context.state.pausedRemainingSeconds ?? 0))
        } else {
            Text(
                timerInterval: Date.now...context.state.endDate,
                countsDown: true,
                showsHours: false
            )
        }
    }
    
    private func formatMinutes(_ seconds: Int) -> String {
        String(format: "%02d", seconds / 60)
    }

    private func formatSeconds(_ seconds: TimeInterval) -> String {
        let total = max(0, Int(seconds))
        let minutes = total / 60
        let seconds = total % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

extension FocusActivityAttributes {
    static var preview: FocusActivityAttributes {
        FocusActivityAttributes(
            petName: "Chicky Balls",
            petImageName: "bird1",
            totalDurationSeconds: 7200
        )
    }
}

extension FocusActivityAttributes.ContentState {
    static var runningPreview: FocusActivityAttributes.ContentState {
        FocusActivityAttributes.ContentState(
            endDate: Date().addingTimeInterval(3600),
            pausedRemainingSeconds: nil,
            isPaused: false,
            isCompleted: false,
            statusText: "Focusing"
        )
    }

    static var pausedPreview: FocusActivityAttributes.ContentState {
        FocusActivityAttributes.ContentState(
            endDate: Date().addingTimeInterval(3600),
            pausedRemainingSeconds: 1800,
            isPaused: true,
            isCompleted: false,
            statusText: "Paused"
        )
    }
    
    static var completedPreview: FocusActivityAttributes.ContentState {
        .init(
            endDate: Date(),
            pausedRemainingSeconds: 0,
            isPaused: false,
            isCompleted: true,
            statusText: "Done!"
        )
    }
}


#Preview("Live Activity", as: .content, using: FocusActivityAttributes.preview) {
    fischwidgetLiveActivity()
} contentStates: {
    FocusActivityAttributes.ContentState.runningPreview
    FocusActivityAttributes.ContentState.pausedPreview
    FocusActivityAttributes.ContentState.completedPreview
}

#Preview("Dynamic Island Expanded", as: .dynamicIsland(.expanded), using: FocusActivityAttributes.preview) {
    fischwidgetLiveActivity()
} contentStates: {
    FocusActivityAttributes.ContentState.runningPreview
    FocusActivityAttributes.ContentState.pausedPreview
    FocusActivityAttributes.ContentState.completedPreview
}

#Preview("Dynamic Island Compact", as: .dynamicIsland(.compact), using: FocusActivityAttributes.preview) {
    fischwidgetLiveActivity()
} contentStates: {
    FocusActivityAttributes.ContentState.runningPreview
    FocusActivityAttributes.ContentState.pausedPreview
    FocusActivityAttributes.ContentState.completedPreview
}

#Preview("Dynamic Island Minimal", as: .dynamicIsland(.minimal), using: FocusActivityAttributes.preview) {
    fischwidgetLiveActivity()
} contentStates: {
    FocusActivityAttributes.ContentState.runningPreview
    FocusActivityAttributes.ContentState.pausedPreview
    FocusActivityAttributes.ContentState.completedPreview
}

