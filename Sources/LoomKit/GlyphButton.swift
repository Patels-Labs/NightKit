// SPDX-License-Identifier: MIT
import SwiftUI

/// A bare glyph in a quiet capsule: no fill until hover (6%), scales on press. For toolbar and row actions.
public struct GlyphButtonStyle: ButtonStyle {
    let width: CGFloat
    let height: CGFloat
    public init(width: CGFloat = Height.h28, height: CGFloat = Height.h28) {
        self.width = width
        self.height = height
    }

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 13, weight: .medium))
            .frame(width: width, height: height)
            .contentShape(Capsule())
            .hoverFill(in: Capsule(), pressed: configuration.isPressed)
    }
}
