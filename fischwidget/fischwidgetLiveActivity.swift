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
import AppIntents

struct fischwidgetLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: FocusActivityAttributes.self) { context in
            FocusLockScreenView(context: context)
                .activityBackgroundTint(Color(red: 0.99, green: 0.94, blue: 0.82))
                .activitySystemActionForegroundColor(.black)

        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Image(context.attributes.petImageName)
                        .resizable()
                        .interpolation(.none)
                        .scaledToFit()
                        .frame(width: 48, height: 48)
                }

                DynamicIslandExpandedRegion(.center) {
                    VStack(spacing: 4) {
                        Text(context.attributes.petName)
                            .font(.headline)

                        remainingTimeText(context)
                            .font(.title3.monospacedDigit())
                            .fontWeight(.semibold)
                    }
                }

                DynamicIslandExpandedRegion(.trailing) {
                    Text(context.state.isPaused ? "Paused" : "Focus")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                DynamicIslandExpandedRegion(.bottom) {
                    HStack(spacing: 20) {
                        Button(intent: PauseFocusIntent()) {
                            Label("Pause", systemImage: "pause.fill")
                        }

                        Button(intent: StopFocusIntent()) {
                            Label("Stop", systemImage: "xmark")
                        }
                    }
                    .font(.caption)
                }

            } compactLeading: {
                Image(context.attributes.petImageName)
                    .resizable()
                    .interpolation(.none)
                    .scaledToFit()
                    .frame(width: 22, height: 22)

            } compactTrailing: {
                remainingTimeText(context)
                    .font(.caption2.monospacedDigit())

            } minimal: {
                Image(context.attributes.petImageName)
                    .resizable()
                    .interpolation(.none)
                    .scaledToFit()
            }
        }
    }

    @ViewBuilder
    private func remainingTimeText(
        _ context: ActivityViewContext<FocusActivityAttributes>
    ) -> some View {
        if context.state.isPaused {
            Text(formatSeconds(context.state.pausedRemainingSeconds ?? 0))
        } else {
            Text(timerInterval: Date.now...context.state.endDate, countsDown: true)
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
        VStack(spacing: 12) {
            HStack(spacing: 16) {
                Image(context.attributes.petImageName)
                    .resizable()
                    .interpolation(.none)
                    .scaledToFit()
                    .frame(width: 72, height: 72)

                VStack(alignment: .leading, spacing: 6) {
                    Text(context.attributes.petName)
                        .font(.headline)

                    Text(context.state.statusText)
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    remainingTimeText
                        .font(.title2.monospacedDigit())
                        .fontWeight(.semibold)
                }

                Spacer()
            }

            HStack(spacing: 12) {
                Button(intent: PauseFocusIntent()) {
                    Label(
                        context.state.isPaused ? "Resume" : "Pause",
                        systemImage: context.state.isPaused ? "play.fill" : "pause.fill"
                    )
                }

                Button(intent: StopFocusIntent()) {
                    Label("Stop", systemImage: "xmark")
                }
            }
            .font(.caption)
        }
        .padding()
    }

    @ViewBuilder
    private var remainingTimeText: some View {
        if context.state.isPaused {
            Text(formatSeconds(context.state.pausedRemainingSeconds ?? 0))
        } else {
            Text(timerInterval: Date.now...context.state.endDate, countsDown: true)
        }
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
            petImageName: "Egg",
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
            statusText: "Focusing"
        )
    }

    static var pausedPreview: FocusActivityAttributes.ContentState {
        FocusActivityAttributes.ContentState(
            endDate: Date().addingTimeInterval(3600),
            pausedRemainingSeconds: 1800,
            isPaused: true,
            statusText: "Paused"
        )
    }
}

#Preview("Live Activity", as: .content, using: FocusActivityAttributes.preview) {
    fischwidgetLiveActivity()
} contentStates: {
    FocusActivityAttributes.ContentState.runningPreview
    FocusActivityAttributes.ContentState.pausedPreview
}

#Preview("Dynamic Island Expanded", as: .dynamicIsland(.expanded), using: FocusActivityAttributes.preview) {
    fischwidgetLiveActivity()
} contentStates: {
    FocusActivityAttributes.ContentState.runningPreview
    FocusActivityAttributes.ContentState.pausedPreview
}

#Preview("Dynamic Island Compact", as: .dynamicIsland(.compact), using: FocusActivityAttributes.preview) {
    fischwidgetLiveActivity()
} contentStates: {
    FocusActivityAttributes.ContentState.runningPreview
    FocusActivityAttributes.ContentState.pausedPreview
}

#Preview("Dynamic Island Minimal", as: .dynamicIsland(.minimal), using: FocusActivityAttributes.preview) {
    fischwidgetLiveActivity()
} contentStates: {
    FocusActivityAttributes.ContentState.runningPreview
    FocusActivityAttributes.ContentState.pausedPreview
}
