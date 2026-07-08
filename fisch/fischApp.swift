//
//  fischApp.swift
//  fisch
//
//  Created by jody on 25/06/26.
//

import SwiftUI

@main
struct fischApp: App {
    @State private var selectedPet: String?
    
    ///init = initialize
    init() {
        /// Register a default for first launch
        UserDefaults.standard.register(defaults: ["selectedPet": "bird1"])
        /// Initialize the state from persisted value (or default)
        if let stored = UserDefaults.standard.string(forKey: "selectedPet") {
            _selectedPet = State(initialValue: stored)
        } else {
            _selectedPet = State(initialValue: "bird1")
        }
    }
    
    
    var body: some Scene {
        
        ///use windowgroup at app level to declare & manage windows/scenes for the app
        ///it should be selectedPet: $selectedPet -- passing the data?
        WindowGroup {
            RootView()
            }
        }
    }
