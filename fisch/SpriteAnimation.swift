//
//  SpriteAnimation.swift
//  fisch
//
//  Created by Jana Broto on 09/07/26.
//

import SwiftUI
import Combine

struct SpriteAnimation: View {
    let frames: [String]
    
    @State private var currentFrame = 0
    
    let timer = Timer.publish(every: 0.9, on: .main, in: .common).autoconnect()
    
    var body: some View {
        Image(frames[currentFrame])
            .interpolation(.none)
            .resizable()
            .scaledToFit()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .onReceive(timer) { _ in
                guard !frames.isEmpty else { return }
                currentFrame = (currentFrame + 1) % frames.count
            }
    }
}


