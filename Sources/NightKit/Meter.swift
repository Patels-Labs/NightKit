// SPDX-License-Identifier: MIT
import SwiftUI

/// How much of something is used, as a thin bar (4 pt, capsule ends): a quiet track with the used part in the
/// secondary label colour. A change of value slides the bar (`motion.smooth`); Reduce Motion fades it.
public struct Meter: View {
    let fraction: Double

    /// `fraction`: 0 to 1; anything outside is clamped.
    public init(_ fraction: Double) {
        self.fraction = min(max(fraction, 0), 1)
    }

    public var body: some View {
        Capsule()
            .fill(Color.primary.opacity(0.1))
            .overlay(alignment: .leading) {
                GeometryReader { g in
                    Capsule()
                        .fill(.secondary)
                        // A sliver stays visible above 0 so "a little" never reads as "none".
                        .frame(width: fraction > 0 ? max(g.size.height, g.size.width * fraction) : 0)
                }
            }
            .clipShape(Capsule())
            .frame(height: 4)
            .animation(Motion.smooth.animation, value: fraction)
            .accessibilityElement()
            .accessibilityValue("\(Int((fraction * 100).rounded())) percent")
    }
}
