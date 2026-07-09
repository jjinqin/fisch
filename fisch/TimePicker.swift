//
//  TimePicker.swift
//  fisch
//
//  Created by jody on 09/07/26.
//

import SwiftUI

struct TimePicker: View {
    @Binding var selectedMinutes: Int
    
    var presets: [Int] = [15, 30, 45, 60]
    
    var body: some View {
        HStack(spacing: 10) {
            ForEach(presets, id: \.self) { p in
                Button(action: {
                    selectedMinutes = p
                }) {
                    Text("\(p) min")
                        .font(.custom("Pixelify Sans", size: 16))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(
                            PixelShape().fill(p == selectedMinutes ? Color.sage : Color.honey.opacity(0.9))
                        )
                        .foregroundStyle(p == selectedMinutes ? Color.white : Color.primary)
                }

            }
        }
    }
}

#Preview {
    @Previewable @State var selectedMinutes = 15
    TimePicker(selectedMinutes: $selectedMinutes, presets: [15, 20, 45, 60])
}
