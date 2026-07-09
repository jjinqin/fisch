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

/// in short what this class does -> handle all the blocked apps and also the timer logic if the timer is running/finished/etc

@MainActor ///everything on this class runs on the main thread cuz it updates UI state
final class FocusBlockManager: ObservableObject { ///final means nothing can inherit from this class
    @Published var isBlockingAppsEnabled: Bool
    @Published var selection: FamilyActivitySelection ///this stores the app the user selected
    @Published var isFocusSessionActive: Bool = false
    @Published var remainingTime: TimeInterval = 0
    @Published var authorizationStatus: AuthorizationStatus = AuthorizationCenter.shared.authorizationStatus /// tracks whether the user has granted Screen Time access -- without this being .approved the picker shows categories with no apps inside

    private let store = ManagedSettingsStore() ///this is gonna be used later to block the apps using store.shield.applications = sumnsumnsumn
    private let selectionKey = "familyControls.blockedAppsSelection"
    private let toggleKey = "familyControls.blockAppsEnabled"
    private let sessionEndDateKey = "familyControls.focusSessionEndDate"
    private var sessionEndDate: Date? ///used for the timer so instead thinking ends in 2 hours, it thinks of it this way -> ends at 1:15 PM
    private var timerTask: Task<Void, Never>? ///this is the countdown timer

    init() { ///init runs when you create FocusBlockManager() -> hence the name init short for initialize
        let defaults = UserDefaults.standard ///just a shortcut --> also userDefaults is a permanent storage for small pieces of data
        isBlockingAppsEnabled = defaults.bool(forKey: toggleKey) ///keeps the data from previous session -> if before the toggle was on it stays on today when you open the app
        selection = FocusBlockManager.loadSelection(from: defaults, key: selectionKey) ///same like above but it keeps the selected apps
        let storedEndDate = defaults.object(forKey: sessionEndDateKey) as? Date /// keeps when the timer should end

        if let endDate = storedEndDate, endDate > Date() { ///this function checks if enddate is over the currentdate if its still active then we continue timer and block apps, otherwise remove the session
            sessionEndDate = endDate
            isFocusSessionActive = true
            remainingTime = max(0, endDate.timeIntervalSinceNow)
            
            /// the first part here is for if the timer is still running and hasn't finished
        } else {
            sessionEndDate = nil
            isFocusSessionActive = false
            remainingTime = 0
            if storedEndDate != nil {
                defaults.removeObject(forKey: sessionEndDateKey)
            }
            
            /// the second one here is if there is no timer or the timer has passed
        }

        Task { [weak self] in /// this goes after init
            guard let self else { return }
            if self.isFocusSessionActive {
                self.startTimerTask()
            }
            self.syncShieldState()
        } /// think of this as a final check, after initializing everything if it's needed we start the timer again and block apps
        
        /// all together this init makes it look like the user never closes the app when they reopen it
    }

    deinit {
        timerTask?.cancel()
    } /// if this disappear we stop timer otherwise keep it running

    func setBlockingAppsEnabled(_ enabled: Bool) {
        isBlockingAppsEnabled = enabled /// this is used for the UI to show the picker
        UserDefaults.standard.set(enabled, forKey: toggleKey) /// and this saves it -> the one before where we want to keep it over the session

        if isFocusSessionActive {
            syncShieldState()
        } else if !enabled {
            store.clearAllSettings()
        } /// only block apps if focussession is active else clear remove shield
    }

    func updateSelection(_ newSelection: FamilyActivitySelection) {
        selection = newSelection
        FocusBlockManager.saveSelection(newSelection, defaults: .standard, key: selectionKey)

        if isFocusSessionActive {
            syncShieldState() /// this is used when the user focus timer is on and user updates the selection it blocks the new apps immediately
        }
    } /// this function runs after the picker closes -> after the picker closes it keeps all the apps the user selected and put it into selections putting it into userdefaults

    func clearSelection() {
        updateSelection(FamilyActivitySelection())
    } ///update the selection to empty

    func requestAuthorization() async {
        do {
            try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
        } catch {
            print("Screen Time authorization failed: \(error)")
        }
        authorizationStatus = AuthorizationCenter.shared.authorizationStatus
    } /// asks the user for permission first

    func startFocusSession(duration: TimeInterval, petName: String, petImageName: String) {
        timerTask?.cancel()
        isFocusSessionActive = true
        remainingTime = duration
        sessionEndDate = Date().addingTimeInterval(duration)
        UserDefaults.standard.set(sessionEndDate, forKey: sessionEndDateKey)
        syncShieldState()
        startTimerTask()
        
        //deliver the timer, pet info to Live Activity
        FocusLiveActivityController().start(
            durationSeconds: duration,
            petName: petName,
            petImageName: petImageName
        )
        
    }

    func endFocusSession() {
        timerTask?.cancel()
        timerTask = nil
        clearSessionState(preserveToggle: true)
    }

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

    var formattedRemainingTime: String {
        let totalSeconds = max(0, Int(remainingTime.rounded(.down)))
        let hours = totalSeconds / 3600
        let minutes = (totalSeconds % 3600) / 60

        if hours > 0 {
            return "\(hours)h \(minutes)m"
        }

        if totalSeconds > 0, minutes == 0 {
            return "<1m"
        }

        return "\(minutes)m"
    }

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
                    endFocusSession()
                    return
                }
            }
        }
    }

    private func syncShieldState() {
        guard isFocusSessionActive, isBlockingAppsEnabled, hasSelection else { /// checks everything from is session active, is blocking apps enabled, and if there's nothing selected at all,  if one of this is false then we don't block apps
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
        remainingTime = 0
        sessionEndDate = nil
        UserDefaults.standard.removeObject(forKey: sessionEndDateKey)
        store.clearAllSettings()

        if !preserveToggle {
            isBlockingAppsEnabled = false
            UserDefaults.standard.set(false, forKey: toggleKey)
        }
    } /// resets everything in the focus session, stops timer, set session to inactive, clear blocked apps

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
