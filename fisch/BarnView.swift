//
//  BarnView.swift
//  fisch
//
//  Created by William Silvano Angga on 08/07/26.
//

import SwiftUI

struct BarnView: View {
    @Environment(\.colorScheme) private var colorScheme /// color scheme for dark mode
    private var backgroundImageName: String {
        colorScheme == .dark ? "petdex bg dark" : "petdex bg"
    } /// dark mode background
    
    private var foregroundTextColor: Color {
        colorScheme == .dark ? Color.white.opacity(0.86) : Color.ink
    }
    
    private var homeTabTint: Color {
        colorScheme == .dark ? Color.ink : Color.sky
    }

    private var pawTabTint: Color {
        colorScheme == .dark ? Color.ink.opacity(0.85) : Color.white
    }
    
    
    @Binding var appState: AppState /// same like in homeview we get this from rootview
    @Binding var selectedPet: String? /// same pattern as HomeView -- reads the pet chosen during onboarding so the barn shows the same pet instead of a hardcoded one
    
    var body: some View {
        ZStack {
            Image(backgroundImageName)
                .resizable()
                .scaledToFill()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .ignoresSafeArea()

            VStack (spacing: 35) {
                Text("Pet Collection")
                    .foregroundStyle(foregroundTextColor)
                    .font(.custom("Pixelify Sans", size: 45))
                    .bold()

                HStack {
                    Text("<")
                        .foregroundStyle(foregroundTextColor)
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
                        .foregroundStyle(foregroundTextColor)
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
            .tint(homeTabTint)
            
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
            .tint(pawTabTint)
            
        }
    }
    /// i think u understand everything here right ? :D
}

#Preview {
    BarnView(appState: .constant(.petCollection), selectedPet: .constant("bird1"))
}
