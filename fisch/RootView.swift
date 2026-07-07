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
    //made another case for petselection since we want it to be a page instead of screencover
    case petSelection
    case content
}

struct RootView: View {
    
    @State private var appState: AppState = .splash
    @State private var selectedPet: String? = nil
    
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
                                appState = isOnboardingCompleted ? .content : .onboarding
                            }
                        }
                    }

            case .onboarding:
                OnboardingView(onGetStarted: {
                    withAnimation(.easeInOut(duration: 0.4)) {
                        appState = .petSelection
                    }
                    //this code here detects when onGetStarted is called in the onboarding view (via the button) -> once its called it changes the appstate aka page to petSelection
                })
                .transition(.opacity)

            case .petSelection:
                PetSelectionView(selectedPet: $selectedPet) {
                    isOnboardingCompleted = true
                    withAnimation(.easeInOut(duration: 0.4)) {
                        appState = .content
                    }
                }
                .transition(.opacity)

            case .content:
                HomeView()
                    .transition(.asymmetric(
                        insertion: .opacity.combined(with: .scale(scale: 0.98)),
                        removal: .opacity
                    ))
            }
        }
    }
}

#Preview {
    RootView()
}
