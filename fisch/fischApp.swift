//
//  fischApp.swift
//  fisch
//
//  Created by jody on 25/06/26.
//

import SwiftUI

@main
struct fischApp: App {
    ///init = initialize
    /// (previously registered a default of "bird1" for the "selectedPet" key here -- that made PetStore's
    /// legacy-migration check in its own init think every fresh install had already had a bird selected,
    /// so it force-selected + revealed bird before onboarding ever ran. PetStore already has its own real
    /// default of .bird when nothing is saved, so this registration wasn't needed and was actively causing
    /// the "bird always starts unlocked" bug.

    
    var body: some Scene {
        
        ///use windowgroup at app level to declare & manage windows/scenes for the app
        WindowGroup {
            RootView()
            }
        }
    }
