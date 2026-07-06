//
//  PixelButton.swift
//  fisch
//
//  Created by jody on 03/07/26.
//

import SwiftUI

//MARK: - overall pixel shape
struct PixelShape: Shape {
    let pixel: CGFloat = 5

    func path(in rect: CGRect) -> Path {
        var path = Path()

        path.addRect(
            CGRect(
                x: pixel,
                y: 0,
                width: rect.width - pixel * 2,
                height: rect.height
            )
        )

        path.addRect(
            CGRect(
                x: 0,
                y: pixel,
                width: rect.width,
                height: rect.height - pixel * 2
                
            )
        )
        
//        path.addRect(
//            CGRect(
//                x: -pixel,
//                y: pixel * 2,
//                width: rect.width + pixel * 2,
//                height: rect.height - pixel * 4
//            )
//        )
        
        return path
    }
}

//MARK: - inner rectangle
struct PixelShadow: Shape {
    let pixel: CGFloat = 5
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        
        path.addRect(
            CGRect(
                x: 27,
                y: pixel * 3,
                width: rect.width - pixel * 11,
                height: rect.height - pixel * 6
            )
        )
       
        return path
    }
}

//MARK: - pixel button
struct PixelButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.custom("Pixelify Sans", size: 20))
            .padding(12)
            .background(
                PixelShadow()
                    .fill(.white)
                    .stroke(Color.green.opacity(0.7), lineWidth: 9)
            )
            .overlay(
                PixelShadow()
                    .fill(.green.opacity(0.4))
            )
            .overlay(
                PixelShape()
                    .stroke(Color.black, lineWidth: 5)
                    .scaleEffect(0.9)
            )
            .scaleEffect(configuration.isPressed ? 0.95 : 1)
    }
}

#Preview {
    OnboardingView(onCompleted: {})
}
