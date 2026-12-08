import AppKit
import SwiftUI

/// `surface.content`: the solid surface work sits on (a document, a terminal, a canvas). Never glass.
public enum Surface {
    /// Light #EDEDF1, dark #161619. Dynamic: resolves against the drawing appearance.
    public static let contentNS = NSColor(name: "surface.content") { appearance in
        appearance.bestMatch(from: [.darkAqua, .vibrantDark, .accessibilityHighContrastDarkAqua]) != nil
            ? NSColor(srgbRed: 0x16 / 255, green: 0x16 / 255, blue: 0x19 / 255, alpha: 1)
            : NSColor(srgbRed: 0xED / 255, green: 0xED / 255, blue: 0xF1 / 255, alpha: 1)
    }
    public static var content: Color { Color(nsColor: contentNS) }
}
