//
//  ReminderView.swift
//  fisch
//
//  Created by Jana Broto on 08/07/26.
//

import SwiftUI

struct EncouragementView: View {
    @State private var fishVisible = false
    @State private var bubbleVisible = false
    @State private var showFirework = false
    @State private var fireworkID = UUID()
    
    var body: some View {
        ZStack (alignment: .bottom){
            
            Color.sky
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            
            Image("grass-and-flowers")
                .interpolation(.none)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: .infinity)
                .ignoresSafeArea(edges: .bottom)
            
            VStack(spacing: 0) {
                
                
                ZStack {
                    
                    Image ("text-bubble-rev")
                        .interpolation(.none)
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: 350)
                    
                    Text ("Hooray, you did it!! Keep being focused like this and I will evolve!")
                        .font(.custom("Pixelify Sans", size: 24))
                        .foregroundColor(.black)
                        .padding(.horizontal, 52)
                        .offset(x: 10, y: -28)
                    
                }
                .opacity(bubbleVisible ? 1 : 0)
                .scaleEffect(bubbleVisible ? 1 : 0.8)
                .offset(y: bubbleVisible ? 0 : 20)
                .animation(.spring(response: 0.45, dampingFraction: 0.65), value: bubbleVisible)
                
                Image ("fisch-right")
                    .interpolation(.none)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: 300)
                    .offset(x: fishVisible ? 60 : 400)
                    .animation(.easeOut(duration: 0.9), value: fishVisible)
                
                Spacer()
                
            }.padding(.top, 100)
            
            Image ("fireworks")
                .interpolation(.none)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: 120)
                .offset(x: -100, y: -500)
//                .scaleEffect(showFirework ? 1 : 0.85)
                .opacity(showFirework ? 1 : 0)
                .animation(.easeOut(duration: 0.35), value: showFirework)
            
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .ignoresSafeArea()
        .onAppear {
            fishVisible = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                bubbleVisible = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                startFireworks()
            }
            
        }
        
    }
    
    private func startFireworks() {
        Timer.scheduledTimer(withTimeInterval: 0.8, repeats: true) { _ in
            withAnimation(.easeInOut(duration:0.35)) {
                showFirework.toggle()
            }
        }
    }
}
                
    
#Preview {
    EncouragementView()
}
