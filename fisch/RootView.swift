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
    @AppStorage("selectedPet") private var selectedPet: String? ///we use appstorage on this one instead of binding cuz it keeps the data under the hood -> it stays after app relaunch -> written to disk + behaves like state
    
    @AppStorage("onboardingCompleted") private var isOnboardingCompleted: Bool = false
    
    @StateObject private var focusBlockManager = FocusBlockManager() /// owned here now instead of inside HomeView, so it's ONE instance that survives tab switches -- this is also what lets the fisch:// deep links below reach the actual running session instead of a fresh, unrelated instance
    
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
                PetSelectionView(selectedPet: $selectedPet) {
                    isOnboardingCompleted = true
                    withAnimation(.easeInOut(duration: 0.4)) {
                        appState = .home
                    }
                }
                .transition(.opacity)

            case .home:
                HomeView(focusBlockManager: focusBlockManager, selectedPet: $selectedPet, appState: $appState) ///sends appstate so the you can change it from the button later
                    .transition(.opacity)
            
            case .petCollection:
                BarnView(appState: $appState, selectedPet: $selectedPet)
                    .transition(.opacity)
            }
        }
        .onOpenURL { url in
            // the Live Activity's Pause/Stop buttons are plain Links now (fisch://pause, fisch://stop) --
            // they just open the app, and this is where that lands: pause/resume or stop the actual running
            // session, then make sure we're looking at Home so the person can see what happened
            switch url.host {
            case "pause":
                withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                    focusBlockManager.togglePauseFocusSession()
                }
            case "stop":
                withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                    focusBlockManager.endFocusSession()
                }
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
