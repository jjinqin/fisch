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
        colorScheme == .dark ? Color.ink : Color.white
    }

    private var pawTabTint: Color {
        colorScheme == .dark ? Color.ink.opacity(0.85) : Color.sky
    }
    
    
    @ObservedObject var petStore: PetStore
    @Binding var appState: AppState /// same like in homeview we get this from rootview

    private var selectedPet: PetProgress {
        petStore.selectedPet
    }

    /// Fixed slot order for the barn row -- always the starter's progression chain (e.g. cat starter ->
    /// cat, dog, bird, fish), regardless of which pet is currently selected. This is intentionally NOT
    /// recomputed from the selected pet anymore: tapping a slot changes *which pet is selected*, not
    /// *where the slots sit*, so the row stays visually stable instead of reshuffling on every tap.
    private var barnSpeciesOrder: [PetSpecies] {
        petStore.collectionOrder
    }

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

                    Image(selectedPet.assetName)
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

                HStack(spacing: 12) {
                    /// species (not offsets) drive identity here on purpose -- since the order is now
                    /// fixed, id: \.self on the species is stable across re-renders, whereas the old
                    /// id: \.offset combined with a reshuffling array is what made slots appear to swap.
                    ForEach(barnSpeciesOrder, id: \.self) { species in
                        barnSlot(for: petStore.pet(for: species))
                            .frame(maxWidth: .infinity, minHeight: 118)
                    }
                }
                .padding(.top, 34)
                .padding(.horizontal, 20)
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
                Image(colorScheme == .dark ? "home-active" : "home-inactive")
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
                Image(colorScheme == .dark ? "paw-inactive" : "paw-active")
                    .padding(10)
            }
            .buttonStyle(.borderedProminent)
            .clipShape(.circle)
            .tint(pawTabTint)
            
        }
    }

    /// fish is never a choosable starter and is always the last species unlocked in every progression
    /// chain, so it stays a mystery "?" box (no art, no species hint) until it's actually unlocked --
    /// unlike cat/dog/bird, which always show their own (dimmed) art plus a lock overlay while locked.
    ///
    /// No more white card behind the pet -- the slot is just the pet art (or the mystery "?") sitting
    /// straight on the barn background. Selection is shown with a soft glow behind the sprite instead
    /// of a solid card, and locked pets get a bigger, fully opaque lock badge dead-center so the lock
    /// visually "blocks" the pet rather than just badging a corner of it.
    @ViewBuilder
    private func barnSlot(for pet: PetProgress) -> some View {
        let showsMysteryPlaceholder = !pet.isRevealed && pet.species == .fish

        Button {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                petStore.selectPet(pet.species)
            }
        } label: {
            ZStack {
                if pet.isSelected {
                    Circle()
                        .fill(Color.sky.opacity(0.25))
                        .frame(width: 94, height: 94)
                        .blur(radius: 10)
                }

                if showsMysteryPlaceholder {
                    Text("?")
                        .font(.custom("Pixelify Sans", size: 80))
                        .foregroundStyle(Color.ink.opacity(0.65))
                } else {
                    Image(pet.assetName)
                        .interpolation(.none)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 78, height: 78)
                        .saturation(pet.isRevealed ? 1 : 0.5)
                        .opacity(pet.isRevealed ? 1 : 0.5)
                        .blur(radius: pet.isRevealed ? 0 : 0.5)
                        .scaleEffect(pet.isSelected ? 1.12 : 1)
                        .shadow(color: Color.black.opacity(pet.isRevealed ? 0.18 : 0), radius: 6, x: 0, y: 4)
                }

                if !pet.isRevealed {
                    Image("lock")
                        .opacity(showsMysteryPlaceholder ? 0 : 1)
                        .padding(12)
                        .shadow(color: Color.black.opacity(0.25), radius: 5, x: 0, y: 3)
                }
            }
            .frame(height: 118)
        }
        .buttonStyle(.plain)
        .disabled(!pet.isRevealed)
    }
    /// i think u understand everything here right ? :D
}

#Preview {
    BarnView(petStore: PetStore(), appState: .constant(.petCollection))
}
