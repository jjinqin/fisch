//
//  ToggleView.swift
//  Fisch Fokuh
//
//  Created by Jana Broto on 01/07/26.
//

import SwiftUI

struct ToggleView: View {
    @State private var appState: AppState = .petCollection
    
    var body: some View {
        Image("paw-inactive")
    }
}

#Preview {
    ToggleView()
}
