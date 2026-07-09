//
//  OnboardingView.swift
//  fisch
//
//  Created by jody on 01/07/26.
//

import SwiftUI

struct OnboardingPage: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let image: String
}

struct OnboardingView: View {
    
    //MARK: - onboarding pages -> renamed from onCompleted to make it easier cuz the button says "Get Started"
    let onGetStarted: () -> Void
        
    /// hold current page index
    @State private var index = 0
    
    /// content within the pages
    let pages: [OnboardingPage] = [
        .init(title: "Complete focus sessions with a timer...", subtitle: "... and optionally block distracting apps", image: "timer"),
        .init(title: "Every completed session helps your companion...", subtitle: "... evolve into new forms", image: "evolution"),
        .init(title: "Collect pets in all forms...", subtitle: "... and see your collection grow!", image: "collection")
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
                    Image("back button")
                        .resizable()
                        .frame(width: 20, height: 20)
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
                .foregroundStyle(.black)
                .font(.custom("Pixelify Sans", size: 36))
                .multilineTextAlignment(.center)
                .padding()
           
            onboardingImage(for: page)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            
            Text(page.subtitle)
                .font(.custom("Pixelify Sans", size: 28))
                .foregroundStyle(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 12)
            
            Spacer()
        }
    }
    
    @ViewBuilder
    private func onboardingImage(for page: OnboardingPage) -> some View {
        switch page.image {
        case "timer":
            SpriteAnimation(frames: ["timer1", "timer2"])

        case "evolution":
            SpriteAnimation(frames: ["bird1", "bird2", "bird3"])

        case "collection":
            SpriteAnimation(frames: ["collection1", "collection2", "collection3", "collection4", "collection5", "collection6", "collection7", "collection8", "collection9"])

        default:
            Image(page.image)
                .interpolation(.none)
                .resizable()
                .scaledToFit()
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
                        .foregroundStyle(.white)
                        .fontWeight(.bold)
                        .frame(width: 220)
                        .padding(.vertical, 14)
                }
                .buttonStyle(PixelButtonStyle())
                .buttonBorderShape(.automatic)
            } else {
                Button {
                    onGetStarted() //this getstarted button marks the finish of the onboardingview, this just closes the onboardingview after its down
                } label: {
                    Text("get started")
                        .font(.custom("Pixelify Sans", size: 25))
                        .foregroundStyle(.white)
                        .fontWeight(.bold)
                        .frame(width: 220)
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
        .background(
            Image("onboarding bg")
                .resizable()
                .frame(maxWidth: 400, maxHeight: 620)
//                .ignoresSafeArea(edges: .bottom)
                .padding(.bottom, 80)
            
        )
        .background(Color.honey)
        //there used to be fullscreencover here, we removed it cuz we're using a page now for petselection
    }
}

#Preview {
    OnboardingView(onGetStarted: {})
}
