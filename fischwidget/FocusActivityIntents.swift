//
//  FocusActivityIntents.swift
//  fisch
//
//  Created by Su-Yeon Lee on 7/8/26.
//

import ActivityKit
import AppIntents
import Foundation

struct PauseFocusIntent: AppIntent {
    static var title: LocalizedStringResource = "Pause Focus"

    func perform() async throws -> some IntentResult {
        for activity in Activity<FocusActivityAttributes>.activities {
            let currentState = activity.content.state

            if currentState.isPaused {
                continue
            }

            let remainingSeconds = max(0, currentState.endDate.timeIntervalSinceNow)

            let pausedState = FocusActivityAttributes.ContentState(
                endDate: currentState.endDate,
                pausedRemainingSeconds: remainingSeconds,
                isPaused: true,
                statusText: "Paused"
            )

            await activity.update(
                ActivityContent(
                    state: pausedState,
                    staleDate: nil
                )
            )
        }

        return .result()
    }
}

struct StopFocusIntent: AppIntent {
    static var title: LocalizedStringResource = "Stop Focus"

    func perform() async throws -> some IntentResult {
        for activity in Activity<FocusActivityAttributes>.activities {
            let currentState = activity.content.state

            let stoppedState = FocusActivityAttributes.ContentState(
                endDate: Date(),
                pausedRemainingSeconds: currentState.pausedRemainingSeconds ?? 0,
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
