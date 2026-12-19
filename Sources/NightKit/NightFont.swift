// SPDX-License-Identifier: MIT
import AppKit
import SwiftUI

/// Type styles (§5). SF Pro only; `mono` is SF Mono.
public enum NightFont: CaseIterable, Sendable {
    case title, headline, body, footnote, mono

    public var size: CGFloat {
        switch self {
        case .title: 20
        case .headline: 12
        case .body, .mono: 13
        case .footnote: 11
        }
    }

    public var weight: Font.Weight {
        switch self {
        case .title, .headline: .semibold
        default: .regular
        }
    }

    /// headline and footnote are drawn in the secondary label colour.
    public var isSecondary: Bool { self == .headline || self == .footnote }

    public var font: Font {
        self == .mono
            ? .system(size: size, weight: weight, design: .monospaced).monospacedDigit()
            : .system(size: size, weight: weight)
    }

    public var nsFont: NSFont {
        let w: NSFont.Weight = weight == .semibold ? .semibold : .regular
        return self == .mono
            ? .monospacedSystemFont(ofSize: size, weight: w)
            : .systemFont(ofSize: size, weight: w)
    }
}

public extension View {
    /// Applies a type style, including its secondary colour where the spec calls for one.
    func nightText(_ style: NightFont) -> some View {
        font(style.font).foregroundStyle(style.isSecondary ? AnyShapeStyle(.secondary) : AnyShapeStyle(.primary))
    }
}
