//
//  ContentView.swift
//  Fisch Fokuh
//
//  Created by Jana Broto on 01/07/26.
//

import SwiftUI

struct ContentView: View {
    
    @State private var areAppsBlocked = false
    var body: some View {
        
        VStack {
            Image(systemName: "globe")
                .imageScale(.large)
                .foregroundStyle(.tint)
            Text("Hello, world!")
            Toggle("Block Apps", isOn: $areAppsBlocked)
                            .padding()
            Text(areAppsBlocked ? "Apps are blocked" : "Apps are not blocked")
        }
        .padding()
    }
}

#Preview {
    ContentView()
}
