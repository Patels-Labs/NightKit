// SPDX-License-Identifier: MIT
import AppKit

/// Code colours, as the design's editor draws them (`kw`, `ty`, `fn`, `st`, `cm`); plain text stays `labelColor`.
/// Dynamic: each resolves against the drawing appearance.
public enum Syntax: UInt8, CaseIterable, Sendable {
    case keyword, type, function, string, comment

    public var color: NSColor { Self.colors[Int(rawValue)] }

    private static let colors: [NSColor] = [
        pair("keyword", light: 0xAD3DA4, dark: 0xFF7AB2),
        pair("type", light: 0x0B6E8A, dark: 0x6BDFFF),
        pair("function", light: 0x3E6BD8, dark: 0x67B7A4),
        pair("string", light: 0xC41A16, dark: 0xFC6A5D),
        pair("comment", light: 0x707F8C, dark: 0x7F8C98),
    ]

    private static func pair(_ name: String, light: Int, dark: Int) -> NSColor {
        func rgb(_ v: Int) -> NSColor {
            NSColor(srgbRed: CGFloat(v >> 16 & 0xFF) / 255, green: CGFloat(v >> 8 & 0xFF) / 255, blue: CGFloat(v & 0xFF) / 255, alpha: 1)
        }
        return NSColor(name: "syntax.\(name)") { a in
            a.bestMatch(from: [.darkAqua, .vibrantDark, .accessibilityHighContrastDarkAqua]) != nil ? rgb(dark) : rgb(light)
        }
    }
}
