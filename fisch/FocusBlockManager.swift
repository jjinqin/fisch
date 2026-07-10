//
//  FocusBlockManager.swift
//  fisch
//
//  Created by William Silvano Angga on 08/07/26.
//

import Foundation
import SwiftUI
import Combine
import FamilyControls
import ManagedSettings
import ActivityKit // needed to reach Activity<FocusActivityAttributes>.activities directly (for adopting a still-running Live Activity after a relaunch)
import WidgetKit // needed so the home screen widget can be told "a focus session is active/paused" and refreshed to show it

/// in short what this class does -> handle all the blocked apps and also the timer logic if the timer is running/finished/etc

@MainActor ///everything on this class runs on the main thread cuz it updates UI state
final class FocusBlockManager: ObservableObject { ///final means nothing can inherit from this class
    @Published var isBlockingAppsEnabled: Bool
    @Published var selection: FamilyActivitySelection ///this stores the app the user selected
    @Published var isFocusSessionActive: Bool = false
    @Published var isSessionPaused: Bool = false /// tracks whether the session is currently paused -- can be set either from an in-app pause or from the Pause button on the Live Activity/Dynamic Island
    @Published var remainingTime: TimeInterval = 0
    @Published var authorizationStatus: AuthorizationStatus = AuthorizationCenter.shared.authorizationStatus /// tracks whether the user has granted Screen Time access -- without this being .approved the picker shows categories with no apps inside
    var onFocusCompleted: ((TimeInterval, String) -> Void)?

    private let store = ManagedSettingsStore() ///this is gonna be used later to block the apps using store.shield.applications = sumnsumnsumn
    private let selectionKey = "familyControls.blockedAppsSelection"
    private let toggleKey = "familyControls.blockAppsEnabled"
    private let sessionEndDateKey = "familyControls.focusSessionEndDate"
    private let sessionDurationKey = "familyControls.focusSessionDuration"
    private let sessionPetImageNameKey = "familyControls.focusSessionPetImageName"
    private var sessionEndDate: Date? ///used for the timer so instead thinking ends in 2 hours, it thinks of it this way -> ends at 1:15 PM
    private var currentSessionDuration: TimeInterval = 0
    private var currentSessionPetImageName: String = "bird1"
    private var pendingCompletedFocus: (duration: TimeInterval, petImageName: String)?
    private var pausedRemainingSeconds: TimeInterval? /// how much time was left the moment the session got paused
    private var timerTask: Task<Void, Never>? ///this is the countdown timer

    private let liveActivityController = FocusLiveActivityController() /// kept as a stored property now instead of a throwaway local -- this is what lets the app actually stop/update the Live Activity later, instead of losing the reference the moment startFocusSession() returns
    private var liveActivityObservationTask: Task<Void, Never>? /// listens for Pause/Resume/Stop taps that happen inside the Live Activity itself (a separate process) and mirrors them back into the app's own session state

    init() { ///init runs when you create FocusBlockManager() -> hence the name init short for initialize
        let defaults = UserDefaults.standard ///just a shortcut --> also userDefaults is a permanent storage for small pieces of data
        isBlockingAppsEnabled = defaults.bool(forKey: toggleKey) ///keeps the data from previous session -> if before the toggle was on it stays on today when you open the app
        selection = FocusBlockManager.loadSelection(from: defaults, key: selectionKey) ///same like above but it keeps the selected apps
        let storedEndDate = defaults.object(forKey: sessionEndDateKey) as? Date /// keeps when the timer should end
        currentSessionDuration = defaults.double(forKey: sessionDurationKey)
        currentSessionPetImageName = defaults.string(forKey: sessionPetImageNameKey) ?? "bird1"

        if let endDate = storedEndDate, endDate > Date() { ///this function checks if enddate is over the currentdate if its still active then we continue timer and block apps, otherwise remove the session
            sessionEndDate = endDate
            isFocusSessionActive = true
            remainingTime = max(0, endDate.timeIntervalSinceNow)
            
            /// the first part here is for if the timer is still running and hasn't finished
        } else {
            if storedEndDate != nil, currentSessionDuration > 0 {
                pendingCompletedFocus = (currentSessionDuration, currentSessionPetImageName)
            }

            sessionEndDate = nil
            isFocusSessionActive = false
            remainingTime = 0
            if storedEndDate != nil {
                defaults.removeObject(forKey: sessionEndDateKey)
                defaults.removeObject(forKey: sessionDurationKey)
                defaults.removeObject(forKey: sessionPetImageNameKey)
            }
            
            /// the second one here is if there is no timer or the timer has passed
        }

        Task { [weak self] in /// this goes after init
            guard let self else { return }
            if self.isFocusSessionActive {
                // if a Live Activity from this same session is still running (e.g. the app was force-quit
                // and relaunched), adopt it so its Pause/Stop buttons stay connected to this fresh instance
                if let existingActivity = Activity<FocusActivityAttributes>.activities.first {
                    self.liveActivityController.adopt(existingActivity)
                    await self.reconcile(with: existingActivity.content.state)
                    if self.isFocusSessionActive, !self.isSessionPaused {
                        self.startTimerTask()
                    }
                    self.observeLiveActivityUpdates()
                } else {
                    self.clearSessionState(preserveToggle: true)
                }
            }
            self.syncShieldState()
        } /// think of this as a final check, after initializing everything if it's needed we start the timer again and block apps
        
        /// all together this init makes it look like the user never closes the app when they reopen it
    }

    deinit {
        timerTask?.cancel()
        liveActivityObservationTask?.cancel()
    } /// if this disappear we stop timer otherwise keep it running

    //MARK: - function for blocking apps
    func setBlockingAppsEnabled(_ enabled: Bool) {
        isBlockingAppsEnabled = enabled /// this is used for the UI to show the picker
        UserDefaults.standard.set(enabled, forKey: toggleKey) /// and this saves it -> the one before where we want to keep it over the session

        if isFocusSessionActive {
            syncShieldState()
        } else if !enabled {
            store.clearAllSettings()
        } /// only block apps if focussession is active else clear remove shield
    }

    //MARK: - function for updating pet selection
    func updateSelection(_ newSelection: FamilyActivitySelection) {
        selection = newSelection
        FocusBlockManager.saveSelection(newSelection, defaults: .standard, key: selectionKey)

        if isFocusSessionActive {
            syncShieldState() /// this is used when the user focus timer is on and user updates the selection it blocks the new apps immediately
        }
    } /// this function runs after the picker closes -> after the picker closes it keeps all the apps the user selected and put it into selections putting it into userdefaults

    //MARK: - clearing app selection
    func clearSelection() {
        updateSelection(FamilyActivitySelection())
    } ///update the selection to empty

    //MARK: - to request permission on blocking apps
    func requestAuthorization() async {
        do {
            try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
        } catch {
            print("Screen Time authorization failed: \(error)")
        }
        authorizationStatus = AuthorizationCenter.shared.authorizationStatus
    }
    /// asks the user for permission first
    ///without this, the app picker will show but it will be empty / if the user doesn't permit

    //MARK: - function to start focus timer
    func startFocusSession(duration: TimeInterval, petName: String, petImageName: String) {
        pendingCompletedFocus = nil
        timerTask?.cancel()
        liveActivityObservationTask?.cancel()
        liveActivityObservationTask = nil
        isFocusSessionActive = true
        isSessionPaused = false
        pausedRemainingSeconds = nil
        currentSessionDuration = duration
        currentSessionPetImageName = petImageName
        remainingTime = duration
        sessionEndDate = Date().addingTimeInterval(duration)
        UserDefaults.standard.set(sessionEndDate, forKey: sessionEndDateKey)
        UserDefaults.standard.set(duration, forKey: sessionDurationKey)
        UserDefaults.standard.set(petImageName, forKey: sessionPetImageNameKey)
        syncShieldState()
        startTimerTask()
        syncWidgetFocusStatus() // lets the home screen widget switch to "gaining EXP" the moment focus starts
        
        //deliver the timer, pet info to Live Activity, then start listening for Pause/Resume/Stop taps on it
        Task { [weak self] in
            guard let self else { return }
            await self.liveActivityController.start(
                durationSeconds: duration,
                petName: petName,
                petImageName: petImageName
            )
            self.observeLiveActivityUpdates()
        }
    }

    //MARK: - to pause focus section
    /// lets the app itself pause the session (freezes the countdown and unblocks apps for the break) and mirrors that to the Live Activity
    func pauseFocusSession() {
        
        guard isFocusSessionActive, !isSessionPaused else { return }
        timerTask?.cancel()
        timerTask = nil

        let remaining = max(0, sessionEndDate?.timeIntervalSinceNow ?? 0)
        pausedRemainingSeconds = remaining
        remainingTime = remaining
        isSessionPaused = true
        store.clearAllSettings() /// apps get unblocked for the duration of the break
        syncWidgetFocusStatus()

        Task { [weak self] in
            await self?.liveActivityController.pause()
        }
    }

    func togglePauseFocusSession() {
        if isSessionPaused {
            resumeFocusSession()
        } else {
            pauseFocusSession()
        }
    }

    /// resumes a paused session, restarting the countdown from where it left off
    func resumeFocusSession() {
        guard isFocusSessionActive, isSessionPaused else { return }
        let remaining = pausedRemainingSeconds ?? 0
        guard remaining > 0 else {
            endFocusSession()
            return
        }

        let newEndDate = Date().addingTimeInterval(remaining)
        sessionEndDate = newEndDate
        UserDefaults.standard.set(newEndDate, forKey: sessionEndDateKey)
        pausedRemainingSeconds = nil
        isSessionPaused = false
        syncShieldState()
        startTimerTask()
        syncWidgetFocusStatus()

        Task { [weak self] in
            await self?.liveActivityController.resume()
        }
    }

    //MARK: - to end focus section
    func endFocusSession() {
        let activityID = liveActivityController.currentActivity?.id
        timerTask?.cancel()
        timerTask = nil
        liveActivityObservationTask?.cancel()
        liveActivityObservationTask = nil
        clearSessionState(preserveToggle: true)

        // properly end + dismiss the Live Activity whenever a session ends from the app's side --
        // this covers both the in-app Stop button and the timer finishing naturally, and is exactly
        // what was missing before, which is why a finished Live Activity was just left sitting there
        Task { [weak self] in
            await self?.liveActivityController.stop(activityID: activityID)
        }
    }

    private func completeFocusSession() {
        let completedDuration = currentSessionDuration
        let completedPetImageName = currentSessionPetImageName
        let activityID = liveActivityController.currentActivity?.id

        timerTask?.cancel()
        timerTask = nil

        liveActivityObservationTask?.cancel()
        liveActivityObservationTask = nil

        if completedDuration > 0 {
            onFocusCompleted?(completedDuration, completedPetImageName)
        }

        Task { [weak self] in
            guard let self else { return }

            await self.liveActivityController.complete()
            
            self.clearSessionState(preserveToggle: true)

            try? await Task.sleep(for: .seconds(5))

            await self.liveActivityController.stop(activityID: activityID)

        }
    }

    func deliverPendingCompletionIfNeeded() {
        guard let pendingCompletedFocus else { return }
        self.pendingCompletedFocus = nil
        onFocusCompleted?(pendingCompletedFocus.duration, pendingCompletedFocus.petImageName)
    }

    /// starts listening for changes made directly inside the Live Activity / Dynamic Island (Pause, Resume, Stop) --
    /// those run in the widget extension process, so this is the only channel that lets the app find out about them
    private func observeLiveActivityUpdates() {
        liveActivityObservationTask?.cancel()
        guard let activity = liveActivityController.currentActivity else { return }

        liveActivityObservationTask = Task { [weak self] in
            await withTaskGroup(of: Void.self) { group in
                group.addTask {@MainActor [weak self] in
                    for await content in activity.contentUpdates {
                        guard let self, !Task.isCancelled else { return }
                        await self.reconcile(with: content.state)
                    }
                }

                group.addTask {@MainActor [weak self] in
                    for await activityState in activity.activityStateUpdates {
                        guard let self, !Task.isCancelled else { return }

                        switch activityState {
                        case .ended, .dismissed:
                            self.reconcileActivityEnded()
                            return
                        default:
                            break
                        }
                    }
                }

                await group.waitForAll()
            }
        }
    }

    /// mirrors a state change that originated in the Live Activity back into the app's own session
    private func reconcile(with state: FocusActivityAttributes.ContentState) async {
        guard isFocusSessionActive else { return }
        liveActivityController.updateLatestState(state)

        if state.statusText == "Stopped" {
            // Stop was tapped on the Live Activity -- it already ended itself, so just fold that into
            // the app's own state (stopping the timer, unblocking apps) without ending it a second time
            reconcileActivityEnded()
            return
        }

        if state.isPaused, !isSessionPaused {
            // Pause was tapped on the Live Activity
            timerTask?.cancel()
            timerTask = nil
            pausedRemainingSeconds = state.pausedRemainingSeconds
            remainingTime = state.pausedRemainingSeconds ?? remainingTime
            isSessionPaused = true
            store.clearAllSettings()
            syncWidgetFocusStatus()
        } else if !state.isPaused {
            // Resume was tapped on the Live Activity
            sessionEndDate = state.endDate
            UserDefaults.standard.set(state.endDate, forKey: sessionEndDateKey)
            pausedRemainingSeconds = nil
            let wasPaused = isSessionPaused
            isSessionPaused = false
            remainingTime = max(0, state.endDate.timeIntervalSinceNow)
            syncShieldState()
            if wasPaused {
                startTimerTask()
            }
            syncWidgetFocusStatus()
        }
    }

    private func reconcileActivityEnded() {
        timerTask?.cancel()
        timerTask = nil
        liveActivityObservationTask?.cancel()
        liveActivityObservationTask = nil
        liveActivityController.discardWithoutEnding()
        clearSessionState(preserveToggle: true)
    }

    //MARK: - for blocked apps
    func refreshShieldState() {
        syncShieldState()
    } /// just a helper to sync everything

    var selectedAppCount: Int {
        selection.applicationTokens.count
    } /// counts the number of individually-picked apps not including category

    var selectedCategoryCount: Int {
        selection.categoryTokens.count
    } /// counts whole categories how many categories is selected

    var hasSelection: Bool {
        selectedAppCount > 0 || selectedCategoryCount > 0
    } /// true if there's anything at all to show/block, whether picked as individual apps or whole categories

    var selectionSummaryText: String {
        let appCount = selectedAppCount
        let categoryCount = selectedCategoryCount

        guard appCount > 0 || categoryCount > 0 else {
            return "No apps selected"
        }

        var parts: [String] = []
        if appCount > 0 {
            parts.append(appCount == 1 ? "1 app" : "\(appCount) apps")
        }
        if categoryCount > 0 {
            parts.append(categoryCount == 1 ? "1 category" : "\(categoryCount) categories")
        }
        return parts.joined(separator: ", ") + " selected"
    } /// text summary of the blocked apps/categories

    //MARK: - to call the remaining time
    var formattedRemainingTime: String {
        let totalSeconds = max(0, Int(remainingTime.rounded(.down)))
        let hours = totalSeconds / 3600
        let minutes = (totalSeconds % 3600) / 60
        let minuteString = minutes < 10 ? "0\(minutes)" : "\(minutes)"
        let seconds = totalSeconds % 60
        let secondString = seconds < 10 ? "0\(seconds)" : "\(seconds)"
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        }

        if totalSeconds > 0, minutes == 0 {
            return "<1m"
        }

         return "\(minuteString):\(secondString)"
    }
    
    

    //MARK: - START TIMER
    private func startTimerTask() {
        timerTask?.cancel()
        timerTask = Task { @MainActor [weak self] in
            guard let self else { return }

            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                guard !Task.isCancelled else { return }

                let remaining = max(0, sessionEndDate?.timeIntervalSinceNow ?? 0)
                remainingTime = remaining

                if remaining <= 0 {
                    completeFocusSession()
                    return
                }
            }
        }
    }

    //MARK: - BLOCK APPS
    private func syncShieldState() {
        guard isFocusSessionActive, !isSessionPaused, isBlockingAppsEnabled, hasSelection else { /// checks everything from is session active, is not currently paused, is blocking apps enabled, and if there's nothing selected at all, if one of this is false then we don't block apps
            ///
            store.clearAllSettings()
            return
        }

        store.shield.applications = selection.applicationTokens.isEmpty ? nil : selection.applicationTokens /// blocks picked apps individually
        store.shield.applicationCategories = selection.categoryTokens.isEmpty ? nil : .specific(selection.categoryTokens) /// blocks whole categories
    }

    private func clearSessionState(preserveToggle: Bool) {
        timerTask?.cancel()
        timerTask = nil
        isFocusSessionActive = false
        isSessionPaused = false
        pausedRemainingSeconds = nil
        remainingTime = 0
        sessionEndDate = nil
        currentSessionDuration = 0
        currentSessionPetImageName = "bird1"
        UserDefaults.standard.removeObject(forKey: sessionEndDateKey)
        UserDefaults.standard.removeObject(forKey: sessionDurationKey)
        UserDefaults.standard.removeObject(forKey: sessionPetImageNameKey)
        store.clearAllSettings()
        syncWidgetFocusStatus() // tells the widget to drop back to the normal XP bar now that nothing is running

        if !preserveToggle {
            isBlockingAppsEnabled = false
            UserDefaults.standard.set(false, forKey: toggleKey)
        }
    } /// resets everything in the focus session, stops timer, set session to inactive, clear blocked apps

    /// mirrors isFocusSessionActive/isSessionPaused into the shared App Group defaults (the same suite
    /// PetStore/the widget already use) and nudges WidgetKit to redraw -- this is the one thing the widget
    /// needs to know to switch its XP bar's label to "gaining EXP" while a session is running, since these
    /// two @Published properties otherwise only ever lived in UserDefaults.standard, which the widget's
    /// separate process/sandbox can't read
    private func syncWidgetFocusStatus() {
        guard let defaults = UserDefaults(suiteName: PetStore.appGroupID) else { return }
        defaults.set(isFocusSessionActive, forKey: "focusSession.isActive")
        defaults.set(isSessionPaused, forKey: "focusSession.isPaused")
        WidgetCenter.shared.reloadAllTimelines()
    }

    private static func loadSelection(from defaults: UserDefaults, key: String) -> FamilyActivitySelection {
        guard let data = defaults.data(forKey: key) else {
            return FamilyActivitySelection()
        }

        return (try? JSONDecoder().decode(FamilyActivitySelection.self, from: data)) ?? FamilyActivitySelection()
    } /// reads the saved data from before such as toggle on, blocked apps ,etc

    private static func saveSelection(_ selection: FamilyActivitySelection, defaults: UserDefaults, key: String) {
        guard let data = try? JSONEncoder().encode(selection) else { return }
        defaults.set(data, forKey: key)
    } /// what is used to save the data to to turn selection into data using JSONEncoder
}
