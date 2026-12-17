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

/// A choice in a card: a name and what it means, the chosen one on the lens. 42 pt (more when the detail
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
                    Text(title).loomText(.body).fontWeight(chosen ? .semibold : .regular)
                    if !detail.isEmpty { Text(detail).loomText(.footnote).lineLimit(2).fixedSize(horizontal: false, vertical: true) }
                }
                .padding(.vertical, 6)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, Space.s8)
            .frame(minHeight: detail.isEmpty ? 34 : 42)
            .background { if chosen { TrackLens(radius: Radius.sm) } }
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

/// The lens a selection sits under in Loom's own controls (§2): no colour, a raised tile. Dark: 16% brighter with a
/// 0.5 pt highlight edge. Light: white with a hairline shadow, as a native segmented control's chosen segment is.
public struct TrackLens: View {
    let radius: CGFloat
    @Environment(\.colorScheme) private var scheme
    public init(radius: CGFloat) { self.radius = radius }
    public var body: some View {
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        if scheme == .dark {
            shape.fill(.white.opacity(0.16)).overlay { shape.strokeBorder(.white.opacity(0.22), lineWidth: 0.5) }
        } else {
            shape.fill(.white).shadow(color: .black.opacity(0.14), radius: 1, y: 0.5)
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
            Text(title).loomText(.headline).padding(.horizontal, Space.s12).padding(.top, Space.s4)
            ChoiceCard { content }
        }
        .padding(Space.s8)  // concentric: the popover's corner, less 8, is the card's 12
        .frame(width: width)
    }
}

/// A few choices side by side, as iOS 26's segmented control draws them: a capsule track, the chosen one on a grey
/// capsule thumb (no accent, no separators). When the choice changes the thumb lifts into a clear Liquid Glass lens under
/// the words, glides across and settles back to grey. `fill` shares the width it's given (a popover); otherwise each
/// segment is its words plus 12 pt a side.
public struct ChoiceTrack: View {
    public struct Option: Identifiable, Equatable {
        public let id: String
        public let name: String
        public init(id: String, name: String) { (self.id, self.name) = (id, name) }
    }

    let options: [Option]
    let chosen: String
    let label: String
    let fill: Bool
    let pick: (String) -> Void
    @State private var frames: [String: CGRect] = [:]
    @State private var lifted = false
    @State private var settling: Task<Void, Never>?
    @Environment(\.isEnabled) private var enabled
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(_ label: String, options: [Option], chosen: String, fill: Bool = false, pick: @escaping (String) -> Void) {
        (self.label, self.options, self.chosen, self.fill, self.pick) = (label, options, chosen, fill, pick)
    }

    public var body: some View {
        let has = options.contains { $0.id == chosen }
        segments
            .background(alignment: .topLeading) {
                if let f = frames[chosen], has {
                ZStack {
                    // At rest: the grey thumb, under the words.
                    Capsule()
                        .fill(scheme == .dark ? Color.white.opacity(0.2) : Color.white)
                        .shadow(color: .black.opacity(scheme == .dark ? 0 : 0.12), radius: 1.5, y: 0.5)
                        .opacity(lifted ? 0 : 1)
                    // Moving: a clear Liquid Glass lens, a little larger, as the iOS thumb lifts while it travels. Under
                    // the words, so they read through it.
                    Color.clear
                        .glassEffect(.clear, in: Capsule())
                        .overlay { Capsule().strokeBorder(.white.opacity(scheme == .dark ? 0.28 : 0.7), lineWidth: 0.5) }  // its rim catching the light
                        .scaleEffect(x: lifted ? 1.12 : 1, y: lifted ? 1.4 : 1)
                        .opacity(lifted ? 1 : 0)
                }
                // Placed on the chosen segment's measured frame, so the move is a plain offset and width change and glides.
                .frame(width: f.width, height: f.height)
                .padding(.leading, f.minX)  // layout, not .offset: the glass layer follows layout as it animates
                .padding(.top, f.minY)
                .animation(reduceMotion ? nil : .spring(duration: 0.45, bounce: 0.18), value: chosen)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
                .transition(.identity)  // first shown: there, not faded in
                }
            }
            .padding(2)
            .background(Color.primary.opacity(scheme == .dark ? 0.1 : 0.06), in: Capsule())
            .opacity(enabled ? 1 : 0.4)
            .onChange(of: chosen) { lift() }
            .onDisappear { settling?.cancel(); lifted = false }
            .accessibilityRepresentation {
                Picker(label, selection: Binding(get: { chosen }, set: pick)) {
                    ForEach(options) { Text($0.name).tag($0.id) }
                }
                .pickerStyle(.segmented)
            }
    }

    private var segments: some View {
        HStack(spacing: 0) {
            ForEach(options) { o in
                let on = o.id == chosen
                Button { if o.id != chosen { pick(o.id) } } label: {
                    // Room for the semibold name always, so choosing never changes the width.
                    Text(o.name).font(.system(size: 12, weight: .semibold)).lineLimit(1).fixedSize().hidden()
                        .overlay { Text(o.name).font(.system(size: 12, weight: on ? .semibold : .regular)).lineLimit(1).fixedSize() }
                        .padding(.horizontal, Space.s12)
                        .frame(maxWidth: fill ? .infinity : nil)
                        .frame(height: Height.h24)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .onGeometryChange(for: CGRect.self, of: { $0.frame(in: .named(Self.space)) }) { frames[o.id] = $0 }
            }
        }
        .fixedSize(horizontal: !fill, vertical: true)
        .coordinateSpace(.named(Self.space))
    }

    private static let space = "ChoiceTrack"

    /// The thumb lifts into the lens while it travels, then settles: whenever the choice changes, from here or elsewhere.
    private func lift() {
        guard !reduceMotion else { return }
        withAnimation(.spring(duration: 0.16)) { lifted = true }
        settling?.cancel()
        settling = Task {
            try? await Task.sleep(for: .milliseconds(500))
            if !Task.isCancelled { withAnimation(.spring(duration: 0.25)) { lifted = false } }
        }
    }
}

/// A switch: the native one (its Liquid Glass knob and motion are the system's), small as the design asks, in the
/// accent. Wrapped so every switch in Loom is the same.
public struct LoomSwitch: View {
    @Binding var isOn: Bool
    let label: String

    public init(_ label: String, isOn: Binding<Bool>) {
        self.label = label
        _isOn = isOn
    }

    public var body: some View {
        Toggle(label, isOn: $isOn)
            .toggleStyle(.switch)
            .controlSize(.small)
            .labelsHidden()
            .tint(Ink.ink.color)
    }
}
