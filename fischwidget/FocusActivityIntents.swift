//
//  FocusActivityIntents.swift
//  fisch
//
//  Created by Su-Yeon Lee on 7/8/26.
//

import ActivityKit
import AppIntents
import Foundation

struct PauseFocusIntent: LiveActivityIntent {
    static var title: LocalizedStringResource = "Pause or Resume Focus"
    static var openAppWhenRun: Bool = false

    func perform() async throws -> some IntentResult {
        for activity in Activity<FocusActivityAttributes>.activities {
            let currentState = activity.content.state

            let newState: FocusActivityAttributes.ContentState

            if currentState.isPaused {
                let remainingSeconds = currentState.pausedRemainingSeconds ?? 0
                let newEndDate = Date().addingTimeInterval(remainingSeconds)

                newState = FocusActivityAttributes.ContentState(
                    endDate: newEndDate,
                    pausedRemainingSeconds: nil,
                    isPaused: false,
                    statusText: "Focusing"
                )
            } else {
                let remainingSeconds = max(0, currentState.endDate.timeIntervalSinceNow)

                newState = FocusActivityAttributes.ContentState(
                    endDate: currentState.endDate,
                    pausedRemainingSeconds: remainingSeconds,
                    isPaused: true,
                    statusText: "Paused"
                )
            }

            await activity.update(
                ActivityContent(
                    state: newState,
                    staleDate: newState.isPaused ? nil : newState.endDate
                )
            )
        }

        return .result()
    }
}

struct StopFocusIntent: LiveActivityIntent {
    static var title: LocalizedStringResource = "Stop Focus"
    static var openAppWhenRun: Bool = false

    func perform() async throws -> some IntentResult {
        for activity in Activity<FocusActivityAttributes>.activities {
            let stoppedState = FocusActivityAttributes.ContentState(
                endDate: Date(),
                pausedRemainingSeconds: 0,
                isPaused: true,
                statusText: "Stopped"
            )

            await activity.end(
                ActivityContent(
                    state: stoppedState,
                    staleDate: nil
                ),
                dismissalPolicy: .immediate
            )
        }

        return .result()
    }
}
