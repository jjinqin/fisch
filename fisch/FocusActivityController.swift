
import ActivityKit
import Foundation

@MainActor
final class FocusLiveActivityController {
    private var activity: Activity<FocusActivityAttributes>?
    private var latestState: FocusActivityAttributes.ContentState?

    func start(
        durationSeconds: TimeInterval,
        petName: String,
        petImageName: String
    ) {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else {
            print("Live Activities are not enabled.")
            return
        }

        let endDate = Date().addingTimeInterval(durationSeconds)

        let attributes = FocusActivityAttributes(
            petName: petName,
            petImageName: petImageName,
            totalDurationSeconds: durationSeconds
        )

        let state = FocusActivityAttributes.ContentState(
            endDate: endDate,
            pausedRemainingSeconds: nil,
            isPaused: false,
            statusText: "Focusing"
        )

        do {
            let content = ActivityContent(
                state: state,
                staleDate: endDate
            )

            activity = try Activity.request(
                attributes: attributes,
                content: content,
                pushType: nil
            )

            latestState = state
        } catch {
            print("Failed to start Live Activity: \(error)")
        }
    }

    func pause() async {
        guard let activity, let latestState else {
            return
        }

        let remainingSeconds = max(0, latestState.endDate.timeIntervalSinceNow)

        let pausedState = FocusActivityAttributes.ContentState(
            endDate: latestState.endDate,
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

        self.latestState = pausedState
    }

    func resume() async {
        guard let activity, let latestState else {
            return
        }

        let remainingSeconds = latestState.pausedRemainingSeconds ?? 0
        let newEndDate = Date().addingTimeInterval(remainingSeconds)

        let resumedState = FocusActivityAttributes.ContentState(
            endDate: newEndDate,
            pausedRemainingSeconds: nil,
            isPaused: false,
            statusText: "Focusing"
        )

        await activity.update(
            ActivityContent(
                state: resumedState,
                staleDate: newEndDate
            )
        )

        self.latestState = resumedState
    }

    func stop() async {
        guard let activity else {
            return
        }

        let finalState = latestState ?? FocusActivityAttributes.ContentState(
            endDate: Date(),
            pausedRemainingSeconds: 0,
            isPaused: true,
            statusText: "Stopped"
        )

        await activity.end(
            ActivityContent(
                state: finalState,
                staleDate: nil
            ),
            dismissalPolicy: .immediate
        )

        self.activity = nil
        self.latestState = nil
    }
}
