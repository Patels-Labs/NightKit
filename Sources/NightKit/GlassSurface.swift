// SPDX-License-Identifier: MIT
import SwiftUI

/// `glass.regular` chrome (§4). Glass is for chrome, never content. Leave shadows to the system.
/// Increase Contrast adds a 1 px separator border (§9).
public struct GlassSurface<Content: View>: View {
    let radius: CGFloat
    let content: Content
    @Environment(\.colorSchemeContrast) private var contrast

    public init(radius: CGFloat = Radius.lg, @ViewBuilder content: () -> Content) {
        self.radius = radius
        self.content = content()
    }

    public var body: some View {
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        content
            .glassEffect(.regular, in: shape)
            .overlay { if contrast == .increased { shape.strokeBorder(Color(nsColor: .separatorColor), lineWidth: 1) } }
    }
}

public extension View {
    func glassSurface(radius: CGFloat = Radius.lg) -> some View { GlassSurface(radius: radius) { self } }

    /// `surface.card` (§4): `primary` at 5%, radius 12. Rows inside share it: no per-row fill, gaps or lines.
    func cardSurface() -> some View {
        background(Color.primary.opacity(0.05), in: RoundedRectangle(cornerRadius: Radius.md, style: .continuous))
    }
}
