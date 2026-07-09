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
            Text("FISCH")
                .font(.custom("Pixelify Sans", size: 55))
                .foregroundStyle(Color.white)
                .padding(.bottom, -40)
                .padding(.top, 85)
            
            Text("FOKUH")
                .font(.custom("Pixelify Sans", size: 55))
                .foregroundStyle(Color.white)
//                .fontWeight(.bold)
            
            Text("by MFs")
                .font(.custom("Pixelify Sans", size: 16))
                .foregroundStyle(Color.white)
            
            
            Image("fisch")
                .interpolation(.none)
                .resizable()
                .scaledToFit()
                .frame(width: 400)
                .padding()
                .offset(y: 110)
        }
    }
    
    var body: some View {
        ZStack {
            Color.sky
                .ignoresSafeArea()
            
            logoView
        }
    }
}

#Preview {
    SplashScreenView()
}
