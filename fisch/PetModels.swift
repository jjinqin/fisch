//
//  PetModels.swift
//  fisch
//
//  Created by William Silvano Angga on 09/07/26.
//

/// I haven't implemented this anywhere yet

import Foundation

enum PetSpecies: String, CaseIterable, Codable, Identifiable { /// this defines what type of pets there are
    /// the breakdown :
    /// Since the enum is String if we do PetSpecies.cat.rawValue it will return the string "cat"
    /// CaseIterable means they make an array of PetSpecies for you for all the possible stuff automatically, in this case [.cat, .dog, .bird, .fish] -> later on if you want to call them you can just go PetSpecies.allCases
    /// Codable means it can be saved into JSON data type to make saving easier
    case cat
    case dog
    case bird
    case fish /// we use this so instead of typing let pet = "cat", we can just call let pet = PetSpecies.cat so it doesn't cause any error in the future cuz pet = "cat" is just a normal string

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .cat: return "meng"
        case .dog: return "doug"
        case .bird: return "chicky balls"
        case .fish: return "fih"
        }
    } /// this is just the displayname for each pet, so PetSpecies.cat.displayName = "meng" -> in the code if we have let pet = PetSpecies.cat, we can just go Text(pet.displayName) and it'll show meng

    var stages: [String] {
        switch self {
        case .cat: return ["cat1", "cat2", "cat3"]
        case .dog: return ["dog1", "dog2", "dog3"]
        case .bird: return ["bird1", "bird2", "bird3"]
        case .fish: return ["fish1", "fish2", "fish3"]
        }
    } /// this are the different stages of the evolution, we match these to the picture names

    func assetName(for stage: PetStage) -> String {
        stages[stage.rawValue - 1]
    } /// this is when we want to call the picture, for example if the stage right now is 1 then it calls the stages[1-1] -> stages[0] -> which would be cat1 --- in the code we'll just call pet.assetName
}

enum PetStage: Int, CaseIterable, Codable, Identifiable { /// defines the evolution of each pets
    /// the breakdown is basically the same as the top
    case stage1 = 1
    case stage2 = 2
    case stage3 = 3

    var id: Int { rawValue }

    var label: String {
        switch self {
        case .stage1: return "stage 1"
        case .stage2: return "stage 2"
        case .stage3: return "stage 3"
        }
    } /// this is just to show which stage the pet is at, so if you call Text(pet.stage.label) you'll get stage 1

    var nextStage: PetStage? {
        switch self {
        case .stage1: return .stage2
        case .stage2: return .stage3
        case .stage3: return nil
        }
    } /// this just tell what's the next stage is, so if pet is currently at stage1 and you call pet.stage.nextStage you'll get stage2, but if ur pet is stage2 and you call pet.stage.nextStage you'll get stage3

    var xpRequiredToAdvance: TimeInterval? {
        switch self {
        case .stage1: return 2 * 60 * 60
        case .stage2: return 4 * 60 * 60
        case .stage3: return nil
        }
    } /// this is to count how many xp is required to evolve the pet, we end up using seconds cuz TimeInterval is calculated in seconds, later on we can use it this way Text("\(pet.xp)/\(pet.xpNeededForCurrentUpgrade!)")
}

struct PetProgress: Identifiable, Codable, Equatable { /// this keeps the user's pet and handles XP/evolution by combining the enum before into one
    var species: PetSpecies /// for example .cat
    var stage: PetStage = .stage1
    var xp: TimeInterval = 0
    var isSelected: Bool = false
    var isRevealed: Bool = false

    var id: PetSpecies { species }

    var displayName: String {
        species.displayName
    }

    var assetName: String {
        species.assetName(for: stage)
    }

    var xpNeededForCurrentUpgrade: TimeInterval? {
        stage.xpRequiredToAdvance
    }

    var hasReachedFinalStage: Bool {
        stage == .stage3
    }
    
    /// these variables above -> displayname, assetname, and xpneededforcurrentupgrade all takes data from the enum above which already calculates everything to make it simpler

    mutating func addXP(_ amount: TimeInterval) { /// mutating func is a function that can modify it's own properties
        guard amount > 0 else { return }
        xp += amount /// in this case the xp property is the one being modified by this func cuz you add to it
        applyEvolutionIfNeeded()
    }

    mutating func applyEvolutionIfNeeded() { /// this function checks if the current xp a pet have is more than what it needs to evolve
        while let requiredXP = stage.xpRequiredToAdvance, xp >= requiredXP { /// if the condition of xp >= requiredXP is fulfilled we run the function -> we put this in a loop just in case the user earn A LOT of exp and it might need to evolve more than once
            xp -= requiredXP /// this substracts the total xp amount from required xp, say our xp is 9000 and required is 5000 so xp is now 4000 -> now 4000 flows over to the next stage
            guard let nextStage = stage.nextStage else { break } /// this checks if there's a next stage
            stage = nextStage /// if there is then we set the stage -> nextStage hence evolving it TADAA
        }
    }
}

struct PetCatalog { /// helper to create the pets easily
    static let allPets: [PetProgress] = PetSpecies.allCases.map { species in
        PetProgress(species: species)
    } /// PetCatalog.allPets creates [PetProgress(species: .cat), PetProgress(species: .dog), PetProgress(species: .bird), PetProgress(species: .fish)] -> hence making a petProgress for all the pet -> we can run this at the start of the app for example using @State private var pets = PetCatalog.allPets to have all the pets created

    static func starterPet(for species: PetSpecies) -> PetProgress {
        PetProgress(species: species, stage: .stage1, xp: 0, isSelected: true, isRevealed: true)
    } /// when the user chooses a pet we create the PetProgress for them using this function
}

