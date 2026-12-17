import SwiftUI

/// A quiet chip that opens a popover of choices: the value and a chevron in an 8% capsule (28 pt, or 24 with
/// `small`), a 6% fill added on hover, darker while its popover is open, 0.97 when pressed; the chevron turns.
public struct MenuChip<Label: View>: View {
    let help: String
    let accessibility: String
    let open: Bool
    let filled: Bool
    let height: CGFloat
    let action: () -> Void
    let label: () -> Label

    /// `filled`: the quiet capsule shows at rest (a control in a settings row); false: only on hover (a bar).
    public init(help: String, accessibility: String = "", open: Bool, filled: Bool = false, small: Bool = false,
                action: @escaping () -> Void, @ViewBuilder label: @escaping () -> Label) {
        (self.help, self.accessibility, self.open, self.filled, self.height, self.action, self.label) =
            (help, accessibility, open, filled, small ? Height.h24 : Height.h28, action, label)
    }

    public var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                label()
                Image(systemName: "chevron.down").font(.system(size: 9, weight: .semibold)).foregroundStyle(.tertiary)
                    .rotationEffect(.degrees(open ? 180 : 0))
                    .accessibilityHidden(true)
            }
            .loomText(.body)
            .padding(.leading, filled ? Space.s12 : Space.s8)
            .padding(.trailing, Space.s8)
            .frame(height: height)
            .background(Color.primary.opacity(open ? 0.12 : filled ? 0.08 : 0), in: Capsule())
            .contentShape(Capsule())
        }
        .buttonStyle(Press())
        .animation(Motion.snap.animation, value: open)
        .help(help)
        .accessibilityLabel(accessibility.isEmpty ? help : accessibility)
        .accessibilityValue(open ? "expanded" : "collapsed")
    }

    private struct Press: ButtonStyle {
        func makeBody(configuration: Configuration) -> some View {
            configuration.label.hoverFill(in: Capsule(), pressed: configuration.isPressed)
        }
    }
}

/// A choice in a card: a name and what it means, a check in ink on the chosen one. 42 pt (more when the detail
/// wraps), 8 pt sides inside the card's 4, a 6% fill on hover.
public struct ChoiceRow: View {
    let symbol: String?
    let title: String
    let detail: String
    let chosen: Bool
    let pick: () -> Void

    public init(symbol: String? = nil, title: String, detail: String = "", chosen: Bool, pick: @escaping () -> Void) {
        (self.symbol, self.title, self.detail, self.chosen, self.pick) = (symbol, title, detail, chosen, pick)
    }

    public var body: some View {
        Button(action: pick) {
            HStack(spacing: 10) {
                if let symbol {
                    Image(systemName: symbol).font(.system(size: 13))
                        .foregroundStyle(chosen ? AnyShapeStyle(Ink.ink.color) : AnyShapeStyle(.secondary)).frame(width: 16)
                        .accessibilityHidden(true)
                }
                VStack(alignment: .leading, spacing: 1) {
                    Text(title).loomText(.body)
                    if !detail.isEmpty { Text(detail).loomText(.footnote).lineLimit(2).fixedSize(horizontal: false, vertical: true) }
                }
                .padding(.vertical, 6)
                Spacer(minLength: Space.s8)
                Image(systemName: "checkmark").font(.system(size: 12, weight: .semibold)).foregroundStyle(Ink.ink.color)
                    .opacity(chosen ? 1 : 0).accessibilityHidden(true)
            }
            .padding(.horizontal, Space.s8)
            .frame(minHeight: detail.isEmpty ? 34 : 42)
            .contentShape(Rectangle())
        }
        .buttonStyle(Press())
        .accessibilityAddTraits(chosen ? [.isButton, .isSelected] : .isButton)
    }

    private struct Press: ButtonStyle {
        func makeBody(configuration: Configuration) -> some View {
            configuration.label.hoverFill(radius: Radius.sm, pressed: configuration.isPressed)
        }
    }
}

/// A card of rows (`surface.card`: 5%, radius 12), 4 pt in so the rows' hover fills sit inside it.
public struct ChoiceCard<Content: View>: View {
    let content: Content
    public init(@ViewBuilder content: () -> Content) { self.content = content() }
    public var body: some View {
        VStack(spacing: 0) { content }
            .padding(Space.s4)
            .cardSurface()
    }
}

/// A popover's contents: a headline over a card of choices, 16 pt in. Choosing closes nothing by itself.
public struct ChoicePopover<Content: View>: View {
    let title: String
    let width: CGFloat
    let content: Content
    public init(_ title: String, width: CGFloat = 280, @ViewBuilder content: () -> Content) {
        (self.title, self.width, self.content) = (title, width, content())
    }
    public var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).loomText(.headline).padding(.horizontal, Space.s12)
            ChoiceCard { content }
        }
        .padding(Space.s16)
        .frame(width: width)
    }
}

/// A few choices side by side, the chosen one in an ink capsule that glides to it (`motion.glide`), as the tabs'
/// selection does. Each segment keeps 12 pt either side of its words and shares what's left. Native segmented
/// controls keep their own look; this is for Loom's own surfaces.
public struct ChoiceTrack: View {
    public struct Option: Identifiable, Equatable {
        public let id: String
        public let name: String
        public init(id: String, name: String) { (self.id, self.name) = (id, name) }
    }

    let options: [Option]
    let chosen: String
    let label: String
    let pick: (String) -> Void
    @Namespace private var ns

    public init(_ label: String, options: [Option], chosen: String, pick: @escaping (String) -> Void) {
        (self.label, self.options, self.chosen, self.pick) = (label, options, chosen, pick)
    }

    public var body: some View {
        HStack(spacing: 0) {
            ForEach(options) { o in
                let on = o.id == chosen
                Button { withAnimation(Motion.glide.animation) { pick(o.id) } } label: {
                    // Room for the semibold name always, so choosing never changes the track's width.
                    Text(o.name).font(.system(size: 12, weight: .semibold)).lineLimit(1).fixedSize().hidden()
                        .overlay {
                            Text(o.name)
                                .font(.system(size: 12, weight: on ? .semibold : .regular))
                                .foregroundStyle(on ? AnyShapeStyle(.white) : AnyShapeStyle(.primary))
                                .lineLimit(1)
                                .fixedSize()
                        }
                        .padding(.horizontal, Space.s12)
                        .frame(maxWidth: .infinity)
                        .frame(height: Height.h24)
                        .background { if on { Capsule().fill(Ink.ink.color).matchedGeometryEffect(id: "chosen", in: ns) } }
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
        .padding(2)
        .background(Color.primary.opacity(0.08), in: Capsule())
        .animation(Motion.glide.animation, value: chosen)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(label)
    }
}

/// Loom's switch: 32 × 18, the track fills with ink, the knob glides (`motion.glide`) and stretches while held,
/// as a native switch does. Reduce Motion: it moves, without the stretch.
public struct LoomSwitch: View {
    @Binding var isOn: Bool
    let label: String
    @State private var held = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.isEnabled) private var enabled

    public init(_ label: String, isOn: Binding<Bool>) {
        self.label = label
        _isOn = isOn
    }

    public var body: some View {
        let knob: CGFloat = held && !reduceMotion ? 18 : 14
        Capsule()
            .fill(isOn ? AnyShapeStyle(Ink.ink.color) : AnyShapeStyle(Color.primary.opacity(0.12)))
            .frame(width: 32, height: 18)
            .overlay(alignment: isOn ? .trailing : .leading) {
                Capsule().fill(.white)
                    .frame(width: knob, height: 14)
                    .shadow(color: .black.opacity(0.25), radius: 1, y: 0.5)
                    .padding(2)
            }
            .opacity(enabled ? 1 : 0.4)
            .contentShape(Capsule())
            .gesture(DragGesture(minimumDistance: 0)
                .onChanged { v in
                    guard enabled else { return }
                    let inside = CGRect(x: -4, y: -4, width: 40, height: 26).contains(v.location)
                    if held != inside { withAnimation(Motion.snap.animation) { held = inside } }
                }
                .onEnded { v in
                    // Released off the switch (or disabled): no change, as with a native one.
                    let toggles = enabled && CGRect(x: -4, y: -4, width: 40, height: 26).contains(v.location)
                    withAnimation(Motion.glide.animation) {
                        held = false
                        if toggles { isOn.toggle() }
                    }
                })
            .focusable(enabled)
            .onKeyPress(.space) { guard enabled else { return .ignored }; isOn.toggle(); return .handled }
            .animation(Motion.glide.animation, value: isOn)
            .accessibilityElement()
            .accessibilityLabel(label)
            .accessibilityValue(isOn ? "on" : "off")
            .accessibilityAddTraits(.isToggle)
            .accessibilityAction { if enabled { isOn.toggle() } }
    }
}
