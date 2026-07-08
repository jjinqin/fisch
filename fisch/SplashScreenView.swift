//
//  SplashScreenView.swift
//  fisch
//
//  Created by jody on 02/07/26.
//

import SwiftUI

struct SplashScreenView: View {
    
    ///has the onboarding completed
    @AppStorage("onboardingCompleted") private var isOnboardingCompleted: Bool = false
    
    //MARK: - logo
    private var logoView: some View {
        VStack {
            Text("Fisch")
                .font(.custom("Pixelify Sans", size: 55))
                .foregroundStyle(Color.black)
            
            Image("fisch")
                .interpolation(.none)
                .resizable()
                .scaledToFit()
                .frame(width: 100)
                .padding(-20)
                .padding(.top, -20)
            
            Text("Fokuh")
                .font(.custom("Pixelify Sans", size: 55))
                .foregroundStyle(Color.teal)
                .fontWeight(.bold)
            
            Text("by flailures")
                .font(.custom("Pixelify Sans", size: 16))
                .foregroundStyle(Color.black)
        }
    }
    
    var body: some View {
        ZStack {
            Color.cream
                .ignoresSafeArea()
            
            logoView
        }
    }
}

#Preview {
    SplashScreenView()
}
