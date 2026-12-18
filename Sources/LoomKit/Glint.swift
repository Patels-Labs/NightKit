// SPDX-License-Identifier: MIT
import SwiftUI

/// `motion.glint` (§2): one 600 ms light sweep (105°, peak 55% white, ease-out) each time `trigger` changes.
/// For committed actions only: never hover or navigation, and skip it when the action closes the window.
/// Reduce Motion: a 200 ms brighten instead.
struct Glint<T: Equatable, S: Shape>: ViewModifier {
    let trigger: T
    let shape: S
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var phase: CGFloat = 0       // 0...1 sweep position
    @State private var brighten: CGFloat = 0    // reduced-motion fallback

    func body(content: Content) -> some View {
        content
            .overlay {
                GeometryReader { geo in
                    let w = geo.size.width, h = geo.size.height
                    let band = max(w, h) * 0.4
                    LinearGradient(colors: [.clear, .white.opacity(Motion.glintPeak), .clear], startPoint: .leading, endPoint: .trailing)
                        .frame(width: band, height: h * 3)
                        .rotationEffect(.degrees(Motion.glintAngle - 90))
                        .position(x: -band + (w + 2 * band) * phase, y: h / 2)
                        .opacity(phase > 0 && phase < 1 ? 1 : 0)
                }
                .clipShape(shape)
                .allowsHitTesting(false)
                .overlay { shape.fill(.white).opacity(0.35 * brighten).allowsHitTesting(false) }
            }
            .onChange(of: trigger) {
                if reduceMotion {
                    withAnimation(.easeOut(duration: Motion.glintReducedDuration / 2)) { brighten = 1 }
                    Task {
                        try? await Task.sleep(for: .seconds(Motion.glintReducedDuration / 2))
                        withAnimation(.easeIn(duration: Motion.glintReducedDuration / 2)) { brighten = 0 }
                    }
                } else {
                    phase = 0
                    withAnimation(.easeOut(duration: Motion.glintDuration)) { phase = 1 }
                }
            }
    }
}

public extension View {
    func glint<T: Equatable, S: Shape>(trigger: T, in shape: S) -> some View { modifier(Glint(trigger: trigger, shape: shape)) }
    func glint<T: Equatable>(trigger: T) -> some View { glint(trigger: trigger, in: Capsule()) }
}
