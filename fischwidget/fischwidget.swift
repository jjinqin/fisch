//
//  fischwidget.swift
//  fischwidget
//
//  Created by jody on 25/06/26.
//

import WidgetKit
import SwiftUI
import UIKit

private extension Color {
    static let fischCream = Color(red: 0.988, green: 0.937, blue: 0.816) // FCEFD0
    static let fischSage = Color(red: 0.435, green: 0.686, blue: 0.561) // 6FAF8F
    static let fischSky = Color(red: 0.471, green: 0.784, blue: 0.992) // 78C8FD
    static let fischHoney = Color(red: 0.949, green: 0.875, blue: 0.702) // F2DFB3
    static let fischLeaf = Color(red: 0.373, green: 0.686, blue: 0.420) // 5FAF6B
    static let fischInk = Color(red: 0.180, green: 0.180, blue: 0.180) // 2E2E2E
}

// MARK: - text that keeps its own color in Clear/Tinted mode

private struct InkText: View {
    let text: String
    let size: CGFloat
    var color: Color = .fischInk

    @Environment(\.widgetRenderingMode) private var renderingMode
    @Environment(\.displayScale) private var displayScale

    var body: some View {
        if renderingMode == .accented, let image = renderedImage {
            Image(uiImage: image)
                .resizable()
                .widgetAccentedRenderingMode(.fullColor)
                .scaledToFit()
                .frame(maxWidth: image.size.width, maxHeight: image.size.height)
        } else {
            Text(text)
                .font(.custom("Pixelify Sans", size: size))
                .foregroundStyle(color)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .shadow(color: .fischHoney, radius: 0.5, x: 0, y: 0.2)
        }
    }

    @MainActor
    private var renderedImage: UIImage? {
        let renderer = ImageRenderer(
            content: Text(text)
                .font(.custom("Pixelify Sans", size: size))
                .foregroundStyle(color)
                .fixedSize()
        )
        renderer.scale = displayScale
        return renderer.uiImage
    }
}

// MARK: - reading the pet data saved by the app

private enum PetWidgetData {
    static let appGroupID = "group.jana.fisch"

    static func loadSelectedPet() -> PetProgress {
        guard
            let defaults = UserDefaults(suiteName: appGroupID),
            let data = defaults.data(forKey: "petModels.pets"),
            let pets = try? JSONDecoder().decode([PetProgress].self, from: data),
            let selected = pets.first(where: { $0.isSelected })
        else {
            return PetProgress(species: .bird, stage: .stage1, xp: 0, isSelected: true, isRevealed: true)
        }

        return selected
    }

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
        let timeline = Timeline(entries: [entry], policy: .never)
        completion(timeline)
    }
}

// MARK: - small widget

private struct PetProgressSmallView: View {
    let entry: PetProgressEntry
    private var pet: PetProgress { entry.pet }

    @Environment(\.widgetRenderingMode) private var renderingMode

    var body: some View {
        GeometryReader { geo in
            let side = geo.size.width

            ZStack {
                Image("small widget bg")
                    .resizable()
                    .widgetAccentedRenderingMode(.desaturated)
                    .scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height, alignment: .bottom)
                    .clipped()

                VStack(spacing: side * 0.025) {
                    InkText(text: pet.displayName, size: side * 0.095)

                    Image(pet.assetName)
                        .interpolation(.none)
                        .resizable()
                        // fullColor is the one mode that never goes blank. Rather than use the system's
                        // .desaturated (which maps luminance to alpha and erases this sprite's black
                        // outlines, plus has a known rendering bug), we do our own desaturation with a
                        // plain .saturation() -- that only touches color, never alpha, so the outlines
                        // stay crisp and it reliably matches the background's grayscale look under tint.
                        .widgetAccentedRenderingMode(.fullColor)
                        .saturation(renderingMode == .fullColor ? 1 : 0)
                        .scaledToFit()
                        .frame(width: side * 0.32, height: side * 0.32)

                    VStack(spacing: side * 0.015) {
                        HStack {
                            InkText(text: pet.stage.label, size: side * 0.05)
                            Spacer()
                            InkText(text: pet.stage.nextStage?.label ?? "max", size: side * 0.05)
                        }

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

private struct PetProgressMediumView: View {
    let entry: PetProgressEntry
    private var pet: PetProgress { entry.pet }

    @Environment(\.widgetRenderingMode) private var renderingMode

    var body: some View {
        GeometryReader { geo in
            let h = geo.size.height

            ZStack {
                Image("medium widget bg")
                    .resizable()
                    .widgetAccentedRenderingMode(.desaturated)
                    .scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height, alignment: .bottom)
                    .clipped()

                VStack(spacing: h * 0.02) {
                    InkText(text: pet.displayName, size: h * 0.11)

                    Image(pet.assetName)
                        .interpolation(.none)
                        .resizable()
                        .widgetAccentedRenderingMode(.fullColor)
                        .saturation(renderingMode == .fullColor ? 1 : 0)
                        .scaledToFit()
                        .frame(height: h * 0.36)

                    VStack(spacing: h * 0.015) {
                        HStack {
                            InkText(text: pet.stage.label, size: h * 0.065)
                            Spacer()
                            InkText(text: pet.stage.nextStage?.label ?? "max", size: h * 0.065)
                        }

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

private struct PetXPBar: View {
    let pet: PetProgress
    var height: CGFloat
    var fontSize: CGFloat
    var label: String

    @Environment(\.widgetRenderingMode) private var renderingMode
    @Environment(\.displayScale) private var displayScale

    private var fillColor: Color {
        pet.hasReachedFinalStage ? Color.fischSage : Color.fischSky
    }

    /// Same trick as InkText: in Clear/Tinted, normal shapes all flatten to the same white, so the fill and
    /// track can't be told apart. Rendering them into images marked .fullColor keeps their real colors.
    @MainActor
    private func fullColorShape<Content: View>(_ content: Content, width: CGFloat) -> some View {
        let renderer = ImageRenderer(content: content.frame(width: width, height: height))
        renderer.scale = displayScale
        return Group {
            if let image = renderer.uiImage {
                Image(uiImage: image)
                    .resizable()
                    .widgetAccentedRenderingMode(.fullColor)
                    .frame(width: width, height: height)
            }
        }
    }

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                if renderingMode == .accented {
                    ZStack(alignment: .leading) {
                        // lighter, outlined track so the filled part clearly stands out against it
                        fullColorShape(
                            Capsule()
                                .fill(Color.fischCream.opacity(0.55))
                                .overlay(Capsule().strokeBorder(Color.fischInk.opacity(0.45), lineWidth: 1)),
                            width: proxy.size.width
                        )

                        fullColorShape(
                            Capsule().fill(fillColor),
                            width: max(height, proxy.size.width * pet.progressToNextStage)
                        )
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                } else {
                    Capsule()
                        .fill(Color.fischCream.opacity(0.9))

                    Capsule()
                        .fill(fillColor)
                        .frame(width: max(height, proxy.size.width * pet.progressToNextStage))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .widgetAccentable() /// this is a shape so it doesn't need widgetAccentedRenderingMode
                }

                InkText(text: label, size: fontSize)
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
                    Color.clear
                }
        }
        .configurationDisplayName("Pet Progress")
        .description("See your pet and how close it is to its next stage.")
        .contentMarginsDisabled()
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
