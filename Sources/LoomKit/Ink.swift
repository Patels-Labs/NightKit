import AppKit
import SwiftUI

/// The accent family (§2). Always read when drawing; never stored in a constant.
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

    /// Resolved from `base` (default: the live accent) every call.
    public func nsColor(base: NSColor = .controlAccentColor) -> NSColor {
        switch self {
        case .ink: base
        case .light: Ink.mix(base, towardWhite: Ink.lightMix)
        case .paper: Ink.mix(base, towardWhite: Ink.paperMix)
        }
    }

    /// A fresh SwiftUI colour each call (SwiftUI caches dynamic NSColors, so call this inside `body`).
    public var color: Color { Color(nsColor: nsColor()) }
}
