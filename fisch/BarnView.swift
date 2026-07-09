//
//  BarnView.swift
//  fisch
//
//  Created by William Silvano Angga on 08/07/26.
//

import SwiftUI

struct BarnView: View {
    @Binding var appState: AppState /// same like in homeview we get this from rootview
    @Binding var selectedPet: String? /// same pattern as HomeView -- reads the pet chosen during onboarding so the barn shows the same pet instead of a hardcoded one
    
    var body: some View {
        ZStack {
            Image("petdex bg")
                .resizable()
                .scaledToFill()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .ignoresSafeArea()

            VStack (spacing: 35) {
                Text("Pet Collection")
                    .foregroundStyle(Color.ink)
                    .font(.custom("Pixelify Sans", size: 45))
                    .bold()

                HStack {
                    Text("<")
                        .foregroundStyle(Color.ink)
                        .font(.custom("Pixelify Sans", size: 40))
                        .bold()
                    
                    Spacer()

                    Image(selectedPet ?? "bird1")
                        .interpolation(.none)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 220, height: 220)
                    
                    Spacer()

                    Text(">")
                        .foregroundStyle(Color.ink)
                        .font(.custom("Pixelify Sans", size: 40))
                        .bold()
                }
                .padding()

                HStack (spacing:0) {
                    Image(selectedPet ?? "bird1")
                        .interpolation(.none)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 80, height: 80)
                        .frame(maxWidth: .infinity)
                    
                    Text("?")
                        .frame(maxWidth: .infinity)
                    
                    Text("?")
                        .frame(maxWidth: .infinity)
                    
                    Text("?")
                        .frame(maxWidth: .infinity)
                }
                .padding(.top,50)
                .padding(.horizontal, 45)
                .foregroundStyle(.white)
                .font(.custom("Pixelify Sans", size: 50))
            }

            VStack {
                Spacer()
                tabBarButtons
                    .padding(.bottom, 40)
            }
        }
    }
    
    private var tabBarButtons: some View {
        HStack(spacing: 10) {
            
            Button {
                withAnimation(.easeInOut(duration: 0.35)) {
                    appState = .home
                }
            } label: {
                Image("home-inactive")
                    .padding(5)
            }
            .buttonStyle(.borderedProminent)
            .clipShape(.circle)
            .tint(.white)
            
            Button {
                withAnimation(.easeInOut(duration: 0.35)) {
                    appState = .petCollection
                }
            } label: {
                Image("paw-active")
                    .padding(10)
            }
            .buttonStyle(.borderedProminent)
            .clipShape(.circle)
            .tint(.sky)
            
        }
    }
    /// i think u understand everything here right ? :D
}

#Preview {
    BarnView(appState: .constant(.petCollection), selectedPet: .constant("bird1"))
}
