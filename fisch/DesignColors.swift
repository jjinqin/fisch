//
//  DesignColors.swift
//  fisch
//
//  Created by Su-Yeon Lee on 7/3/26.
//

import SwiftUI

extension Color {
    static let cream = Color(hex: "FCEFD0")
    static let sage = Color(hex: "6FAF8F")
    static let sky = Color(hex: "A9D7F5")
    static let honey = Color(hex: "F3B562")
    static let coral = Color(hex: "E86B6B")
    static let leaf = Color(hex: "5FAF6B")
    static let ink = Color(hex: "2E2E2E")
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)

        let red: UInt64
        let green: UInt64
        let blue: UInt64
        let alpha: UInt64

        switch hex.count {
        case 3:
            red = (int >> 8) * 17
            green = (int >> 4 & 0xF) * 17
            blue = (int & 0xF) * 17
            alpha = 255
        case 6:
            red = int >> 16
            green = int >> 8 & 0xFF
            blue = int & 0xFF
            alpha = 255
        case 8:
            red = int >> 24
            green = int >> 16 & 0xFF
            blue = int >> 8 & 0xFF
            alpha = int & 0xFF
        default:
            red = 0
            green = 0
            blue = 0
            alpha = 255
        }

        self.init(
            .sRGB,
            red: Double(red) / 255,
            green: Double(green) / 255,
            blue: Double(blue) / 255,
            opacity: Double(alpha) / 255
        )
    }
}
