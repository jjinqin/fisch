//
//  OnboardingView.swift
//  fisch
//
//  Created by jody on 01/07/26.
//

import SwiftUI
import CoreImage
import CoreImage.CIFilterBuiltins

struct OnboardingPage: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let image: String
}

struct OnboardingView: View {
    
    @State private var appState: AppState = .onboarding
    
    //MARK: - onboarding pages
    /// has the onboarding finished & refreshes the UI accordingly
    @AppStorage("onboardingCompleted") private var isOnboardingCompleted: Bool = false
    let onCompleted: () -> Void
        
    /// hold current page index
    @State private var index = 0
    
    /// state properties for pet selection flow
    @State private var showPetSelection = false
    @State private var selectedPet: String? = nil
    
    /// content within the pages
    let pages: [OnboardingPage] = [
        .init(title: "focus more ...", subtitle: "with a timer or block your apps", image: "timer"),
        .init(title: "your pet evolves", subtitle: "but some take longer than others!", image: "evolution"),
        .init(title: "collect them now!", subtitle: "", image: "petdex")
        ]
    
    //MARK: - how the topbar will look like
    private var topBar: some View {
        HStack {
            /// after the first page then the back button will appear
            if index > 0 {
                Button {
                    withAnimation(.spring()) {
                        index -= 1
                    }
                }
                label: {
                    Image(systemName: "chevron.backward")
                }
                .tint(Color.black)
            }
            Spacer()
            /// includes the skip button on the first page - decided to remove
            
            if index < pages.count - 1 {
                Button("Skip") {
//                    withAnimation(.spring()) {
//                        index = pages.count - 1
//                    }
                }
                .disabled(index == 0)
                .opacity(0)
            }
        }
        .font(.headline)
        .padding()
    }
    
    //MARK: - view of the page
    /// need a view builder bc there are different views inside the view
    /// for pages 1-3
    @ViewBuilder
    private func pageView(_ page: OnboardingPage) -> some View {
        VStack(spacing: 18) {
            Spacer()
            
            Text(page.title)
                .font(.custom("Pixelify Sans", size: 40))
            
            Image(page.image)
            ///keeps pixel art perfectly sharp at any size
                .interpolation(.none)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            
            Text(page.subtitle)
                .font(.custom("Pixelify Sans", size: 20))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 12)
            
            Spacer()
        }
    }
    
    //MARK: - progress pill with animation
    private var progressPills: some View {
        HStack(spacing: 8) {
            /// go through all of the page indices
            ForEach(pages.indices, id: \.self) { i in
                Capsule()
                /// if index (i) is the same as the current page then width of pill will be 22 if not 8
                    .frame(width: i == index ? 22 : 8, height: 8)
                    .animation(.spring(), value: index)
                    .foregroundStyle(Color.sage.opacity(i == index ? 1 : 0.35))
            }
        }
        .padding(.top, 4)
    }
    
    //MARK: - bottom bar
    /// progress pill and continue button -> change to get started on last page
    private var bottomBar: some View {
        VStack(spacing: 14) {
            progressPills
            
            if index < pages.count - 1 {
                Button {
                    withAnimation(.spring()) {
                        index += 1
                    }
                } label: {
                    Text("continue")
                        .font(.custom("Pixelify Sans", size: 25))
                        .fontWeight(.bold)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                }
                .buttonStyle(PixelButtonStyle())
                .buttonBorderShape(.automatic)
            } else {
                Button {
                    /// open the separate pet selection flow (Option 3)
                    showPetSelection = true
                } label: {
                    Text("get started")
                        .font(.custom("Pixelify Sans", size: 25))
                        .fontWeight(.bold)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                }
                .buttonStyle(PixelButtonStyle())
                .buttonBorderShape(.automatic)
            }
            
        }
        .padding()
    }
    
    //MARK: - all the views together as one
    var body: some View {
        VStack() {
            topBar
            
            TabView(selection: $index) {
                /// have the indices to tag page views
                ForEach(pages.indices, id: \.self) { i in
                    pageView(pages[i])
                        .tag(i)
                }
            }
            /// because we created the index
            .tabViewStyle(.page(indexDisplayMode: .never))
            
            bottomBar
        }
        .background(Color.cream)
        .fullScreenCover(isPresented: $showPetSelection) {
            PetSelectionView(selectedPet: $selectedPet) {
                /// complete onboarding when the selection is confirmed
                isOnboardingCompleted = true
                onCompleted()
            }
//            onCancel: {
//                // Allow user to dismiss and return to the last onboarding page
//                showPetSelection = false
//            }
        }
    }
}

#Preview {
    OnboardingView(onCompleted: {})
}
