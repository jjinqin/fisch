//
//  PetModels.swift
//  fisch
//
//  Created by William Silvano Angga on 09/07/26.
//

import Foundation
import Combine
import WidgetKit // needed for WidgetCenter.reloadAllTimelines(), called whenever pet data changes so the home screen widget stays current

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
        case .cat: return "Cinnamon"
        case .dog: return "Nugget"
        case .bird: return "Marshmallow"
        case .fish: return "Noodles"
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

    static func progressionOrder(startingWith starter: PetSpecies) -> [PetSpecies] {
        if starter == .fish {
            return [.fish, .cat, .dog, .bird]
        }

        let middleLine: [PetSpecies] = [.cat, .dog, .bird].filter { $0 != starter }
        return [starter] + middleLine + [.fish]
    }

    static func fromAssetName(_ assetName: String?) -> PetSpecies? {
        guard let assetName else { return nil }
        return allCases.first { species in
            species.stages.contains(assetName)
        }
    }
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

    var xpProgressText: String {
        guard let neededXP = xpNeededForCurrentUpgrade else {
            return "max"
        }

        return "\(formatHours(xp)) / \(formatHours(neededXP))"
    }

    var progressToNextStage: Double {
        guard let neededXP = xpNeededForCurrentUpgrade, neededXP > 0 else {
            return 1
        }

        return min(1, xp / neededXP)
    }

    var hasReachedFinalStage: Bool {
        stage == .stage3
    }

    var canUnlockNextSpecies: Bool {
        hasReachedFinalStage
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

    private func formatHours(_ seconds: TimeInterval) -> String {
        let hours = seconds / 3600

        if hours.rounded(.down) == hours {
            return "\(Int(hours))h"
        }

        return String(format: "%.1fh", hours)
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

@MainActor
final class PetStore: ObservableObject {
    @Published private(set) var pets: [PetProgress] {
        didSet {
            savePets()
            WidgetCenter.shared.reloadAllTimelines() // XP/stage only change through here, so this is the one place that needs to tell the widget to refresh
        }
    }

    static let appGroupID = "group.jana.fisch" // shared with the fischwidget extension so the home screen widget can read the same pet data directly
    private let petsKey = "petModels.pets"
    private let starterSpeciesKey = "petModels.starterSpecies"
    private var starterSpecies: PetSpecies = .bird

    /// falls back to .standard only if the App Group container is ever unavailable (e.g. entitlement not yet provisioned) --
    /// this keeps the app itself working even if that setup is momentarily broken, though the widget wouldn't see the data
    private let defaults: UserDefaults = UserDefaults(suiteName: PetStore.appGroupID) ?? .standard

    init() {
        PetStore.migrateFromStandardDefaultsIfNeeded()

        let defaults = self.defaults
        starterSpecies = defaults.string(forKey: starterSpeciesKey)
            .flatMap(PetSpecies.init(rawValue:))
            ?? PetSpecies.fromAssetName(defaults.string(forKey: "selectedPet"))
            ?? .bird

        if let data = defaults.data(forKey: petsKey),
           let savedPets = try? JSONDecoder().decode([PetProgress].self, from: data) {
            pets = PetStore.normalizedPets(savedPets)
        } else {
            pets = PetCatalog.allPets

            if let oldSelectedSpecies = PetSpecies.fromAssetName(defaults.string(forKey: "selectedPet")) {
                selectStarter(oldSelectedSpecies)
            }
        }
    }

    /// one-time copy of whatever was already saved under UserDefaults.standard (from before the App Group existed)
    /// into the shared App Group suite, so switching storage doesn't silently wipe out someone's existing pet progress
    private static func migrateFromStandardDefaultsIfNeeded() {
        guard let shared = UserDefaults(suiteName: appGroupID) else { return }
        guard shared.data(forKey: "petModels.pets") == nil else { return } // already migrated (or already has its own data)

        let standard = UserDefaults.standard
        if let petsData = standard.data(forKey: "petModels.pets") {
            shared.set(petsData, forKey: "petModels.pets")
        }
        if let starter = standard.string(forKey: "petModels.starterSpecies") {
            shared.set(starter, forKey: "petModels.starterSpecies")
        }
        if let selected = standard.string(forKey: "selectedPet") {
            shared.set(selected, forKey: "selectedPet")
        }
    }

    var selectedPet: PetProgress {
        pets.first(where: \.isSelected) ?? pet(for: .bird)
    }

    var selectedSpecies: PetSpecies {
        selectedPet.species
    }

    var collectionOrder: [PetSpecies] {
        PetSpecies.progressionOrder(startingWith: starterSpecies)
    }

    func pet(for species: PetSpecies) -> PetProgress {
        pets.first { $0.species == species } ?? PetProgress(species: species)
    }

    func selectStarter(_ species: PetSpecies) {
        starterSpecies = species
        defaults.set(species.rawValue, forKey: starterSpeciesKey)

        updatePet(species) { pet in
            pet.isSelected = true
            pet.isRevealed = true
        }

        setSelectedSpecies(species)
    }

    func selectPet(_ species: PetSpecies) {
        guard pet(for: species).isRevealed else { return }
        setSelectedSpecies(species)
    }

    func unlockNextSpeciesIfNeeded(from species: PetSpecies) {
        guard let nextSpecies = nextSpecies(after: species) else { return }
        updatePet(nextSpecies) { pet in
            pet.isRevealed = true
        }
    }

    func awardFocusXPToSelectedPet(_ xp: TimeInterval) {
        awardFocusXP(xp, to: selectedSpecies)
    }

    func awardFocusXP(_ xp: TimeInterval, to species: PetSpecies) {
        guard xp > 0 else { return }

        var didReachFinalStage = false

        updatePet(species) { pet in
            pet.isRevealed = true
            pet.addXP(xp)
            didReachFinalStage = pet.hasReachedFinalStage
        }

        if didReachFinalStage {
            unlockNextSpeciesIfNeeded(from: species)
        }
    }

    private func setSelectedSpecies(_ species: PetSpecies) {
        for index in pets.indices {
            pets[index].isSelected = pets[index].species == species
        }

        defaults.set(pet(for: species).assetName, forKey: "selectedPet")
    }

    private func updatePet(_ species: PetSpecies, _ update: (inout PetProgress) -> Void) {
        guard let index = pets.firstIndex(where: { $0.species == species }) else { return }
        update(&pets[index])
    }

    private func nextSpecies(after species: PetSpecies) -> PetSpecies? {
        let order = collectionOrder
        guard let index = order.firstIndex(of: species), index < order.count - 1 else { return nil }
        return order[index + 1]
    }

    private func savePets() {
        guard let data = try? JSONEncoder().encode(pets) else { return }
        defaults.set(data, forKey: petsKey)
    }

    private static func normalizedPets(_ savedPets: [PetProgress]) -> [PetProgress] {
        var normalized = PetCatalog.allPets

        for savedPet in savedPets {
            guard let index = normalized.firstIndex(where: { $0.species == savedPet.species }) else { continue }
            normalized[index] = savedPet
        }

        if !normalized.contains(where: \.isSelected) {
            if let birdIndex = normalized.firstIndex(where: { $0.species == .bird }) {
                normalized[birdIndex].isSelected = true
                normalized[birdIndex].isRevealed = true
            }
        }

        return normalized
    }
}
