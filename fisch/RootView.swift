//
//  RootView.swift
//  fisch
//
//  Created by jody on 03/07/26.
//

import SwiftUI

enum AppState: Equatable {
    case splash
    case onboarding
    ///made another case for petselection since we want it to be a page instead of screencover
    case petSelection
    case petCollection
    case home
}

struct RootView: View {
    
    @State private var appState: AppState = .splash
    
    @State private var showEncouragement = false
    @State private var shouldPresentEncouragement = false

    @Environment(\.scenePhase) private var scenePhase
    
    @AppStorage("onboardingCompleted") private var isOnboardingCompleted: Bool = false
    
    @StateObject private var focusBlockManager = FocusBlockManager() /// owned here now instead of inside HomeView, so it's ONE instance that survives tab switches -- this is also what lets the fisch:// deep links below reach the actual running session instead of a fresh, unrelated instance
    @StateObject private var petStore = PetStore()
    
    @MainActor
    private func presentEncouragement() {
        Task {
            withAnimation {
                showEncouragement = true
            }

            try? await Task.sleep(for: .seconds(3))

            withAnimation {
                showEncouragement = false
            }
        }
    }
    
    var body: some View {
        ZStack {
            switch appState {
            case .splash:
                SplashScreenView()
                    .transition(.opacity)
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                            withAnimation(.easeInOut(duration: 0.35)) {
                                appState = isOnboardingCompleted ? .home : .onboarding
                            }
                        }
                    }

            case .onboarding:
                OnboardingView(onGetStarted: {
                    withAnimation(.easeInOut(duration: 0.4)) {
                        appState = .petSelection
                    }
                    ///this code here detects when onGetStarted is called in the onboarding view (via the button) -> once its called it changes the appstate aka page to petSelection
                })
                .transition(.opacity)

            case .petSelection:
                PetSelectionView(petStore: petStore) {
                    isOnboardingCompleted = true
                    withAnimation(.easeInOut(duration: 0.4)) {
                        appState = .home
                    }
                }
                .transition(.opacity)

            case .home:
                HomeView(focusBlockManager: focusBlockManager, petStore: petStore, appState: $appState) ///sends appstate so the you can change it from the button later
                    .transition(.opacity)
            
            case .petCollection:
                BarnView(petStore: petStore, appState: $appState)
                    .transition(.opacity)
            }
            
            if showEncouragement {
                EncouragementView()
                    .transition(.opacity)
                    .zIndex(100)
            }
        }
        .onAppear {
            focusBlockManager.onFocusCompleted = { [weak petStore] completedDuration, petImageName in

                guard let species = PetSpecies.fromAssetName(petImageName) else { return }

                petStore?.awardFocusXP(completedDuration, to: species)

                Task { @MainActor in
                    if UIApplication.shared.applicationState == .active {
                        presentEncouragement()
                    } else {
                        shouldPresentEncouragement = true
                    }
                }
            }
            focusBlockManager.deliverPendingCompletionIfNeeded()
        }
        .onChange(of: scenePhase) { _, newPhase in
            guard newPhase == .active else { return }

            if shouldPresentEncouragement {
                shouldPresentEncouragement = false
                presentEncouragement()
            }
        }
        .onOpenURL { url in
            /// the Live Activity's Pause/Stop buttons are plain Links now (fisch://pause, fisch://stop) -- they just open the app, and this is where that lands: pause/resume or stop the actual running session, then make sure we're looking at Home so the person can see what happened
            switch url.host {
            case "pause":
                withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                    focusBlockManager.togglePauseFocusSession()
                }
            case "stop":
                withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                    focusBlockManager.endFocusSession()
                }
            case "done":
                shouldPresentEncouragement = true
            default:
                break
            }

            if appState != .home {
                withAnimation(.easeInOut(duration: 0.35)) {
                    appState = .home
                }
            }
        }
    }
}

#Preview {
    RootView()
}
