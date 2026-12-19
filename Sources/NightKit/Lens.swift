// SPDX-License-Identifier: MIT
import SwiftUI

/// The lens (§2): a raised tile 16% brighter than the glass, with a 0.5 pt highlight edge. No colour, no marker:
/// the selected glyph takes ink. Place it behind the selected item and move it with
/// `matchedGeometryEffect` inside `withAnimation(Motion.glide.animation)`.
/// Not here: the up-to-8% stretch while travelling (`Scale.lensStretch`); apply it in the host if wanted.
public struct Lens: View {
    let radius: CGFloat
    public init(radius: CGFloat = Radius.sm) { self.radius = radius }

    public var body: some View {
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        shape.fill(.white.opacity(0.16))
            .overlay { shape.strokeBorder(.white.opacity(0.5), lineWidth: 0.5) }
    }
}
