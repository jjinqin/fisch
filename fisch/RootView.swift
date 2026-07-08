//
//  RootView.swift
//  fisch
//
//  Created by jody on 03/07/26.
//

import SwiftUI

enum AppState {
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
    
    var body: some View {
        ZStack {
            switch appState {
            case .splash:
                SplashScreenView()
                    .transition(.opacity)
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                            withAnimation(.easeInOut(duration: 0.4)) {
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
                HomeView(selectedPet: $selectedPet) /// this sends the selectedpet to homeview
                    .transition(.asymmetric(
                        insertion: .opacity.combined(with: .scale(scale: 0.98)),
                        removal: .opacity
                    ))
            
            case .petCollection:
                ToggleView()
            }
        }
    }
}

#Preview {
    RootView()
}
