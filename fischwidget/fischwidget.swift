//
//  fischwidget.swift
//  fischwidget
//
//  Created by jody on 25/06/26.
//
//  Home screen widget (small + medium) showing the currently selected pet and its XP progress
//  toward the next stage. Reads directly from the shared App Group container that PetStore writes
//  to -- this widget doesn't touch the app process at all, it just reads the same saved data.
//

import WidgetKit
import SwiftUI

// same palette as DesignColors.swift in the main app target -- duplicated here as plain RGB values,
// same approach already used in fischwidgetLiveActivity.swift, since this target can't see the main
// target's Color(hex:) extension
private extension Color {
    static let fischCream = Color(red: 0.988, green: 0.937, blue: 0.816) // FCEFD0
    static let fischSage = Color(red: 0.435, green: 0.686, blue: 0.561) // 6FAF8F
    static let fischSky = Color(red: 0.471, green: 0.784, blue: 0.992) // 78C8FD
    static let fischHoney = Color(red: 0.949, green: 0.875, blue: 0.702) // F2DFB3
    static let fischLeaf = Color(red: 0.373, green: 0.686, blue: 0.420) // 5FAF6B
    static let fischInk = Color(red: 0.180, green: 0.180, blue: 0.180) // 2E2E2E
}

// MARK: - reading the pet data saved by the app

private enum PetWidgetData {
    // same App Group ID as PetStore.appGroupID in PetModels.swift, duplicated as a literal here to avoid
    // referencing a @MainActor-isolated static property from this plain, non-isolated reader function
    static let appGroupID = "group.jana.fisch"

    static func loadSelectedPet() -> PetProgress {
        guard
            let defaults = UserDefaults(suiteName: appGroupID),
            let data = defaults.data(forKey: "petModels.pets"),
            let pets = try? JSONDecoder().decode([PetProgress].self, from: data),
            let selected = pets.first(where: { $0.isSelected })
        else {
            // sensible placeholder for a brand new install, before the app has ever saved anything
            return PetProgress(species: .bird, stage: .stage1, xp: 0, isSelected: true, isRevealed: true)
        }

        return selected
    }

    // FocusBlockManager writes these two flags into the same App Group suite whenever a focus session
    // starts/pauses/resumes/ends, specifically so the widget can tell it's running without needing any
    // clock-based refresh schedule of its own
    static func loadFocusStatus() -> (isActive: Bool, isPaused: Bool) {
        guard let defaults = UserDefaults(suiteName: appGroupID) else { return (false, false) }
        return (
            defaults.bool(forKey: "focusSession.isActive"),
            defaults.bool(forKey: "focusSession.isPaused")
        )
    }
}

// MARK: - timeline

struct PetProgressEntry: TimelineEntry {
    let date: Date
    let pet: PetProgress
    var isFocusActive: Bool = false
    var isFocusPaused: Bool = false

    /// what the XP bar's label should say -- "gaining EXP" while focusing (mirroring the in-app Home
    /// screen's progress text), "on a break" while paused, otherwise the normal Xh / Yh XP readout
    var xpBarLabel: String {
        if pet.hasReachedFinalStage { return "max stage" }
        if isFocusActive { return isFocusPaused ? "on a break" : "𖡼.𖤣𖥧𖡼.𖤣𖥧 gaining EXP 𖡼.𖤣𖥧𖡼.𖤣𖥧" }
        return pet.xpProgressText
    }
}

struct PetProgressProvider: TimelineProvider {
    func placeholder(in context: Context) -> PetProgressEntry {
        PetProgressEntry(
            date: Date(),
            pet: PetProgress(species: .bird, stage: .stage1, xp: 3600, isSelected: true, isRevealed: true)
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (PetProgressEntry) -> Void) {
        let status = PetWidgetData.loadFocusStatus()
        completion(PetProgressEntry(
            date: Date(),
            pet: PetWidgetData.loadSelectedPet(),
            isFocusActive: status.isActive,
            isFocusPaused: status.isPaused
        ))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<PetProgressEntry>) -> Void) {
        let status = PetWidgetData.loadFocusStatus()
        let entry = PetProgressEntry(
            date: Date(),
            pet: PetWidgetData.loadSelectedPet(),
            isFocusActive: status.isActive,
            isFocusPaused: status.isPaused
        )
        // XP only changes when a focus session completes, and focus start/pause/resume/end are each their
        // own event too -- none of this is a clock tick, so this widget doesn't need a time-based refresh
        // schedule. FocusBlockManager/PetStore call WidgetCenter.reloadAllTimelines() themselves whenever
        // either of these change, which is what triggers a new timeline being requested.
        let timeline = Timeline(entries: [entry], policy: .never)
        completion(timeline)
    }
}

// MARK: - small widget

private struct PetProgressSmallView: View {
    let entry: PetProgressEntry
    private var pet: PetProgress { entry.pet }

    var body: some View {
        GeometryReader { geo in
            let side = geo.size.width

            ZStack {
                // bottom-aligned (rather than centered) crop: the source art is ~73% sky / 27% grass,
                // so centering the fill left far too much sky visible and cropped the grass down to a
                // sliver at the very edge. Anchoring the fill to the bottom instead keeps the image's
                // bottom edge flush with the widget's bottom edge, which pulls the grass/horizon line
                // up into frame right under where the pet stands below.
                Image("small widget bg")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height + 0, alignment: .bottom)
                    .clipped()

                VStack(spacing: side * 0.025) {
                    Text(pet.displayName)
                        .font(.custom("Pixelify Sans", size: side * 0.095))
                        .foregroundStyle(Color.fischInk)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .shadow(color: .fischHoney, radius: 0.5, x: 0, y: 0.2)
                    
                    Image(pet.assetName)
                        .interpolation(.none)
                        .resizable()
                        .scaledToFit()
                        .frame(width: side * 0.32, height: side * 0.32)

                    VStack(spacing: side * 0.015) {
                        HStack {
                            Text(pet.stage.label)
                            Spacer()
                            Text(pet.stage.nextStage?.label ?? "max")
                        }
                        .font(.custom("Pixelify Sans", size: side * 0.05))
                        .foregroundStyle(Color.fischInk)
                        .shadow(color: .fischHoney, radius: 0.5, x: 0, y: 0.2)

                        // shrunk from 0.145/0.072 -> this is the bar that was getting clipped out of
                        // frame entirely; it now comfortably fits with room below it
                        PetXPBar(pet: pet, height: side * 0.095, fontSize: side * 0.05, label: entry.xpBarLabel)
                    }
                }
                .padding(.horizontal, side * 0.12)
                .padding(.vertical, side * 0.05)
            }
        }
    }
}

// MARK: - medium widget

/// same composition as the small widget -- name, pet, stage labels, XP bar -- but every size below
/// is a fraction of the widget's own measured height (medium widgets are short and wide, not tall,
/// so sizing off height rather than width is what keeps the pet and bar from feeling squeezed or
/// clipped, which is what made the previous fixed-pixel version misaligned)
private struct PetProgressMediumView: View {
    let entry: PetProgressEntry
    private var pet: PetProgress { entry.pet }

    var body: some View {
        GeometryReader { geo in
            let h = geo.size.height

            ZStack {
                // same bottom-alignment fix as the small widget -- keeps the image's bottom edge (grass)
                // flush with the widget's bottom edge instead of centering, which raises the horizon up
                // into frame under the pet rather than cropping it down to almost nothing
                Image("medium widget bg")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height, alignment: .bottom)
                    .clipped()

                // previous fractions summed to ~139% of the widget's own height, which is why the stage
                // row was getting shoved down into the rounded-corner zone and clipped on both sides even
                // though the bar itself still (barely) fit. These total ~92%, leaving real room for the
                // two Spacers so nothing sits jammed against an edge or corner.
                VStack(spacing: h * 0.02) {
                    Text(pet.displayName)
                        .font(.custom("Pixelify Sans", size: h * 0.11))
                        .foregroundStyle(Color.fischInk)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .shadow(color: .fischHoney, radius: 0.5, x: 0, y: 0.2)

                    Image(pet.assetName)
                        .interpolation(.none)
                        .resizable()
                        .scaledToFit()
                        .frame(height: h * 0.36)

                    VStack(spacing: h * 0.015) {
                        HStack {
                            Text(pet.stage.label)
                            Spacer()
                            Text(pet.stage.nextStage?.label ?? "max")
                        }
                        .font(.custom("Pixelify Sans", size: h * 0.065))
                        .foregroundStyle(Color.fischInk)
                        .shadow(color: .fischHoney, radius: 0.5, x: 0, y: 0.2)

                        PetXPBar(pet: pet, height: h * 0.13, fontSize: h * 0.07, label: entry.xpBarLabel)
                    }
                }
                .padding(.horizontal, geo.size.width * 0.09)
                .padding(.vertical, h * 0.06)
            }
        }
    }
}

// MARK: - shared XP bar

/// one reusable bar for both sizes: a cream track, a colored fill proportional to progressToNextStage,
/// and the "Xh / Yh" (or "max") label centered on top of the whole bar -- filled portion and all --
/// instead of as a separate line underneath, matching the reference mockup
private struct PetXPBar: View {
    let pet: PetProgress
    var height: CGFloat
    var fontSize: CGFloat
    var label: String

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                Capsule()
                    .fill(Color.fischCream.opacity(0.9))

                Capsule()
                    .fill(pet.hasReachedFinalStage ? Color.fischSage : Color.fischSky)
                    .frame(width: max(height, proxy.size.width * pet.progressToNextStage))
                    .frame(maxWidth: .infinity, alignment: .leading)

                Text(label)
                    .font(.custom("Pixelify Sans", size: fontSize))
                    .foregroundStyle(Color.fischInk)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .padding(.horizontal, 6)
            }
        }
        .frame(height: height)
    }
}

// MARK: - widget entry view (picks layout by family)

struct fischwidgetEntryView: View {
    @Environment(\.widgetFamily) private var family
    var entry: PetProgressProvider.Entry

    var body: some View {
        switch family {
        case .systemMedium:
            PetProgressMediumView(entry: entry)
        default:
            PetProgressSmallView(entry: entry)
        }
    }
}

// MARK: - widget declaration

struct fischwidget: Widget {
    let kind: String = "fischwidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: PetProgressProvider()) { entry in
            fischwidgetEntryView(entry: entry)
                .containerBackground(for: .widget) {
                    Color.clear // the small/medium views paint their own full-bleed background image, so no extra card/tint sits behind them
                }
        }
        .configurationDisplayName("Pet Progress")
        .description("See your pet and how close it is to its next stage.")
        .contentMarginsDisabled() // removes iOS's default inset so "small widget bg"/"medium widget bg" reach every edge with no border
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

#Preview("Small", as: .systemSmall) {
    fischwidget()
} timeline: {
    PetProgressEntry(date: .now, pet: PetProgress(species: .bird, stage: .stage1, xp: 3600, isSelected: true, isRevealed: true))
}

#Preview("Medium", as: .systemMedium) {
    fischwidget()
} timeline: {
    PetProgressEntry(date: .now, pet: PetProgress(species: .cat, stage: .stage2, xp: 5400, isSelected: true, isRevealed: true))
}
