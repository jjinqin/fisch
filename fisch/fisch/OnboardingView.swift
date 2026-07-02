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
    
    //has the onboarding finished
    @AppStorage("onboardingCompleted") private var isOnboardingCompleted: Bool = false
    //hold current page index
    @State private var index = 0
    
    //content within the pages
    let pages: [OnboardingPage] = [
        .init(title: "focus more ...", subtitle: "with a timer or block your apps", image: "timer"),
        .init(title: "your pet evolves", subtitle: "but some take longer than others!", image: "evolution"),
        .init(title: "collect them now!", subtitle: "", image: "petdex")
        ]
    
    //MARK: - how the topbar will look like
    private var topBar: some View {
        HStack {
            // after the first page then the back button will appear
            if index > 0 {
                Button("Back") {
                    withAnimation(.spring()) {
                        index -= 1
                    }
                }
            }
            Spacer()
            // includes the skip button even on the first page
            
            if index < pages.count - 1 {
                Button("Skip") {
                    withAnimation(.spring()) {
                        index = pages.count - 1
                    }
                }
            }
        }
        .font(.headline)
        .padding()
    }
    
    //MARK: - view of the page
    // need a view builder bc there are different views inside the view
    @ViewBuilder
    private func pageView(_ page: OnboardingPage) -> some View {
        VStack(spacing: 18) {
            Spacer()
            
            Text(page.title)
                .font(.custom("Minecraft", size: 30))
            
            Image(page.image)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            
            Text(page.subtitle)
                .font(.custom("Minecraft", size: 17))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 12)
            
            Spacer()
        }
    }
    
    //MARK: - progress pill with animation
    private var progressPills: some View {
        HStack(spacing: 8) {
            // go through all of the page indices
            ForEach(pages.indices, id: \.self) { i in
                Capsule()
                // if index (i) is the same as the current page then width of pill will be 22 if not 8
                    .frame(width: i == index ? 22 : 8, height: 8)
                    .animation(.spring(), value: index)
                    .foregroundStyle(.secondary.opacity(i == index ? 1 : 0.35))
            }
        }
        .padding(.top, 4)
    }
    
    //MARK: - bottom bar
    // progress pill and continue button -> change to get started on last page
    private var bottomBar: some View {
        VStack(spacing: 14) {
            progressPills
            
            Button {
                withAnimation(.spring()) {
                    // if current page is less than 2 then the index will be counted up
                    if index < pages.count - 1 {
                        index += 1
                    } else {
                        isOnboardingCompleted = true
                    }
                }
            } label: {
                Text(index < pages.count - 1 ? "continue" : "get started")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
            }
            .buttonStyle(.borderedProminent)
            .buttonBorderShape(.automatic)
        }
        .padding()
    }
    
    //MARK: - all the views together as one
    var body: some View {
        VStack() {
            topBar
            
            TabView(selection: $index) {
                //have the indices to tag the page views
                ForEach(pages.indices, id: \.self) { i in
                    pageView(pages[i])
                        .tag(i)
                }
            }
            //because we created the index
            .tabViewStyle(.page(indexDisplayMode: .never))
            
            bottomBar
        }
    }
}

#Preview {
    OnboardingView()
}
