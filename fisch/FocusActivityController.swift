
import ActivityKit
import Foundation

@MainActor
final class FocusLiveActivityController {
    private var activity: Activity<FocusActivityAttributes>?
    private var latestState: FocusActivityAttributes.ContentState?

    /// exposed so FocusBlockManager can listen to activity.contentUpdates and react when Pause/Resume/Stop
    /// gets tapped inside the Live Activity or Dynamic Island -- that happens in a separate process (the widget
    /// extension), so this is the only way the app finds out about it
    var currentActivity: Activity<FocusActivityAttributes>? { activity }

    func start(
        durationSeconds: TimeInterval,
        petName: String,
        petImageName: String
    ) async {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else {
            print("Live Activities are not enabled.")
            return
        }

        // clears out anything left over from a previous session that never got a chance to end properly --
        // e.g. the app was force-quit mid-session, or the timer finished while we weren't observing it yet.
        // starting a fresh session on top of a stale, still-running activity is exactly what caused the
        // Live Activity to "bug out" when restarting after a finished timer
        await endAllExistingActivities()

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
            isCompleted: false,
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

    /// picks up an already-running activity, e.g. right after the app relaunches while a session was still active.
    /// without this, a relaunch would leave the Live Activity's own Pause/Stop buttons permanently disconnected
    /// from the freshly-created FocusBlockManager until the next time a session is started
    func adopt(_ activity: Activity<FocusActivityAttributes>) {
        self.activity = activity
        self.latestState = activity.content.state
    }

    func updateLatestState(_ state: FocusActivityAttributes.ContentState) {
        latestState = state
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
            isCompleted: false,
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
            isCompleted: false,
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
    
    func complete() async {
        guard let activity else {
            return
        }

        let completedState = FocusActivityAttributes.ContentState(
            endDate: Date(),
            pausedRemainingSeconds: 0,
            isPaused: false,
            isCompleted: true,
            statusText: "Done!"
        )

        await activity.update(
            ActivityContent(
                state: completedState,
                staleDate: nil
            )
        )

        self.latestState = completedState
    }

    func stop(activityID: String? = nil) async {
        guard let activityToEnd = activity, activityID == nil || activityToEnd.id == activityID else {
            // still worth a defensive sweep in case our own reference fell out of sync with reality
            if let activityID {
                await endExistingActivity(withID: activityID)
            } else {
                await endAllExistingActivities()
            }
            return
        }

        let finalState = latestState ?? FocusActivityAttributes.ContentState(
            endDate: Date(),
            pausedRemainingSeconds: 0,
            isPaused: true,
            isCompleted: false,
            statusText: "Stopped"
        )

        activity = nil
        latestState = nil

        await activityToEnd.end(
            ActivityContent(
                state: finalState,
                staleDate: nil
            ),
            dismissalPolicy: .immediate
        )
    }

    /// used when the Live Activity already ended itself (e.g. the Stop button was tapped inside the widget) --
    /// we just need to forget our own reference, not end it a second time
    func discardWithoutEnding() {
        self.activity = nil
        self.latestState = nil
    }

    private func endAllExistingActivities() async {
        for activity in Activity<FocusActivityAttributes>.activities {
            await activity.end(nil, dismissalPolicy: .immediate)
        }
    }

    private func endExistingActivity(withID activityID: String) async {
        for activity in Activity<FocusActivityAttributes>.activities where activity.id == activityID {
            await activity.end(nil, dismissalPolicy: .immediate)
        }
    }
}
