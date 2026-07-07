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
    case content
}

struct RootView: View {
    
    @State private var appState: AppState = .splash
    @State private var selectedPet: String? = nil
    
    @AppStorage("onboardingCompleted") private var isOnboardingCompleted: Bool = false
    
    var body: some View {
        Group {
            switch appState {
            case .splash:
                SplashScreenView()
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                            appState = isOnboardingCompleted ? .content : .onboarding
                        }
                    }

            case .onboarding:
                OnboardingView(onCompleted: {
                    isOnboardingCompleted = true
                    withAnimation(.easeOut) {
                        appState = .content
                    }
                })

            case .content:
                HomeView()
            }
        }
    }
}

#Preview {
    RootView()
}
