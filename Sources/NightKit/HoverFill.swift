// SPDX-License-Identifier: MIT
import SwiftUI

/// macOS 26 hover/press (§7): a 6% `labelColor` fill on hover (`motion.snap`), scaling to 0.97 while pressed.
/// On 27, interactive glass gives this response itself: don't stack both.
/// Hover only, no gesture of its own: a press-tracking gesture here swallowed the clicks of the buttons it wrapped.
/// Button styles pass `configuration.isPressed` for the press.
struct HoverFill<S: InsettableShape>: ViewModifier {
    let shape: S
    var pressed = false
    @State private var hovering = false
    @Environment(\.isEnabled) private var enabled

    func body(content: Content) -> some View {
        content
            .background(Color(nsColor: .labelColor).opacity(hovering && enabled ? 0.06 : 0), in: shape)
            .scaleEffect(pressed ? Scale.press : 1)
            .animation(Motion.snap.animation, value: hovering)
            .animation(Motion.snap.animation, value: pressed)
            .onHover { hovering = $0 }
    }
}

public extension View {
    func hoverFill<S: InsettableShape>(in shape: S, pressed: Bool = false) -> some View { modifier(HoverFill(shape: shape, pressed: pressed)) }
    func hoverFill(radius: CGFloat = Radius.sm, pressed: Bool = false) -> some View {
        hoverFill(in: RoundedRectangle(cornerRadius: radius, style: .continuous), pressed: pressed)
    }
}

/// A plain row or link that fills on hover and presses in: `hoverFill` for buttons.
public struct HoverButtonStyle: ButtonStyle {
    let radius: CGFloat
    public init(radius: CGFloat = Radius.sm) { self.radius = radius }
    public func makeBody(configuration: Configuration) -> some View {
        configuration.label.hoverFill(radius: radius, pressed: configuration.isPressed)
    }
}
