import SwiftUI

/// macOS 26 hover/press (§7): a 6% `labelColor` fill on hover (`motion.snap`), scaling to 0.97 while pressed.
/// On 27, interactive glass gives this response itself: don't stack both.
struct HoverFill<S: InsettableShape>: ViewModifier {
    let shape: S
    @State private var hovering = false
    @GestureState private var pressed = false

    func body(content: Content) -> some View {
        content
            .background(Color(nsColor: .labelColor).opacity(hovering ? 0.06 : 0), in: shape)
            .scaleEffect(pressed ? Scale.press : 1)
            .animation(Motion.snap.animation, value: hovering)
            .animation(Motion.snap.animation, value: pressed)
            .onHover { hovering = $0 }
            .simultaneousGesture(DragGesture(minimumDistance: 0).updating($pressed) { _, s, _ in s = true })
    }
}

public extension View {
    func hoverFill<S: InsettableShape>(in shape: S) -> some View { modifier(HoverFill(shape: shape)) }
    func hoverFill(radius: CGFloat = Radius.sm) -> some View {
        hoverFill(in: RoundedRectangle(cornerRadius: radius, style: .continuous))
    }
}
