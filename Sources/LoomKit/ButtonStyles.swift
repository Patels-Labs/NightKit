import SwiftUI

/// A quiet capsule button: 8% fill, no bezel. 28 pt tall (radius 14) or 24 pt (`.small`, radius 12).
public struct QuietCapsuleButtonStyle: ButtonStyle {
    let height: CGFloat
    public init(height: CGFloat = Height.h28) { self.height = height }
    public static var small: QuietCapsuleButtonStyle { .init(height: Height.h24) }

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .loomText(.body)
            .padding(.horizontal, Space.s12)
            .frame(height: height)
            .background(Color.primary.opacity(0.08), in: Capsule())
            .scaleEffect(configuration.isPressed ? Scale.press : 1)
            .animation(Motion.snap.animation, value: configuration.isPressed)
    }
}

/// `glass.prominent`: an ink capsule with a white semibold label, a solid fill even under Increase Contrast.
/// Use at most ONE per group (Done, Check Now).
public struct ProminentButtonStyle: ButtonStyle {
    let height: CGFloat
    public init(height: CGFloat = Height.h28) { self.height = height }

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(LoomFont.body.font.weight(.semibold))
            .foregroundStyle(.white)
            .padding(.horizontal, Space.s16)
            .frame(height: height)
            .background(Ink.ink.color, in: Capsule())
            .scaleEffect(configuration.isPressed ? Scale.press : 1)
            .animation(Motion.snap.animation, value: configuration.isPressed)
    }
}
