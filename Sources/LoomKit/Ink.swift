// SPDX-License-Identifier: MIT
import AppKit
import SwiftUI

/// The accent family (§2). Always read when drawing; never stored in a constant. It follows the Mac's accent (as the
/// nearest choice) until one is picked (`AccentPicker`); reading `color` in a view's body redraws it when the pick changes.
public enum Ink: CaseIterable, Sendable {
    /// The macOS accent colour.
    case ink
    /// Ink mixed 30% toward white: glyphs on dark glass.
    case light
    /// Ink mixed 88% toward white: a faint tint for glass.
    case paper

    public static let lightMix = 0.30
    public static let paperMix = 0.88

    /// Mixes `base` toward white by `amount` (0...1) in sRGB.
    public static func mix(_ base: NSColor, towardWhite amount: Double) -> NSColor {
        let c = base.usingColorSpace(.sRGB) ?? base
        let t = CGFloat(amount)
        return NSColor(srgbRed: c.redComponent + (1 - c.redComponent) * t,
                       green: c.greenComponent + (1 - c.greenComponent) * t,
                       blue: c.blueComponent + (1 - c.blueComponent) * t,
                       alpha: c.alphaComponent)
    }

    /// The picked accent, saved under this key: one of `choices`' ids.
    public static let key = "accentColor"
    /// The Mac's own accent hues, minus pink (too close to red beside it). No "same as macOS": until one is
    /// picked, the one nearest the Mac's accent shows as current.
    public static let choices: [(id: String, name: String, color: NSColor)] = [
        ("blue", "Blue", .systemBlue), ("purple", "Purple", .systemPurple), ("red", "Red", .systemRed),
        ("orange", "Orange", .systemOrange), ("yellow", "Yellow", .systemYellow), ("green", "Green", .systemGreen),
        ("graphite", "Graphite", .systemGray),
    ]

    /// The picked choice, or the one nearest the Mac's own accent.
    public static var current: String {
        let d = UserDefaults.standard
        if let id = d.string(forKey: key), choices.contains(where: { $0.id == id }) { return id }
        switch d.object(forKey: "AppleAccentColor") as? Int {  // unset = blue (multicolour)
        case -1: return "graphite"
        case 0, 6: return "red"
        case 1: return "orange"
        case 2: return "yellow"
        case 3: return "green"
        case 5: return "purple"
        default: return "blue"
        }
    }

    /// The accent in use: the picked choice, or the one nearest the Mac's own (what the picker shows as current).
    public static var base: NSColor {
        let c = choices.first { $0.id == current }!.color
        return c.usingColorSpace(.sRGB) ?? c
    }

    /// Resolved from `base` (default: the accent in use) every call.
    public func nsColor(base: NSColor = Ink.base) -> NSColor {
        switch self {
        case .ink: base
        case .light: Ink.mix(base, towardWhite: Ink.lightMix)
        case .paper: Ink.mix(base, towardWhite: Ink.paperMix)
        }
    }

    /// A fresh SwiftUI colour each call (SwiftUI caches dynamic NSColors, so call this inside `body`).
    @MainActor public var color: Color {
        _ = Accent.shared.id  // a body that reads this redraws when the accent is picked
        return Color(nsColor: nsColor())
    }
}

/// The accent pick, observable, so whatever draws in ink redraws when it changes (`@AppStorage` stopped redrawing).
@MainActor @Observable
public final class Accent {
    public static let shared = Accent()
    public var id = Ink.current { didSet { UserDefaults.standard.set(id, forKey: Ink.key) } }
}

/// The accent swatches (§7): 18 pt, the current one with a white centre dot and a ring that hops (`motion.hop`).
public struct AccentPicker: View {
    @State private var accent = Accent.shared
    public init() {}

    public var body: some View {
        HStack(spacing: Space.s8) {
            ForEach(Ink.choices, id: \.id) { c in
                let on = accent.id == c.id
                Button { withAnimation(Motion.hop.animation) { accent.id = c.id } } label: {
                    Circle().fill(Color(nsColor: c.color))
                        .overlay { if on { Circle().fill(.white).frame(width: 6, height: 6) } }
                        .frame(width: 18, height: 18)
                        .overlay(Circle().strokeBorder(Color.primary.opacity(0.15), lineWidth: 0.5))
                        .padding(3)
                        .overlay { if on { Circle().strokeBorder(Color.primary.opacity(0.55), lineWidth: 1.5) } }
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .help(c.name)
                .accessibilityLabel("\(c.name) accent")
                .accessibilityAddTraits(on ? [.isSelected] : [])
            }
        }
    }
}
