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
    let tile: Color?
    let title: String
    let detail: String
    let chosen: Bool
    let pick: () -> Void

    /// `tile`: the symbol in white on a rounded tile of that colour (as Settings' sidebar draws its pages), rather than
    /// a bare glyph.
    public init(symbol: String? = nil, tile: Color? = nil, title: String, detail: String = "", chosen: Bool, pick: @escaping () -> Void) {
        (self.symbol, self.tile, self.title, self.detail, self.chosen, self.pick) = (symbol, tile, title, detail, chosen, pick)
    }

    public var body: some View {
        Button(action: pick) {
            HStack(spacing: 10) {
                if let symbol, let tile {
                    Image(systemName: symbol)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 24, height: 24)
                        .background(RoundedRectangle(cornerRadius: 6, style: .continuous).fill(tile.gradient))
                        .accessibilityHidden(true)
                } else if let symbol {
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

/// A few choices side by side, as iOS 26's segmented control: a capsule track, the chosen one on a grey capsule thumb
/// (no accent, no separators). Press the thumb and it swells into a clear Liquid Glass lens that follows the pointer
/// as you drag; let go and it snaps to the nearest segment and settles back to grey. A tap on another segment sends
/// the lens gliding there. `fill` shares the width it's given (a popover); otherwise each segment is its words plus
/// 12 pt a side.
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
    /// The lens's centre while it's being dragged; nil otherwise.
    @State private var dragX: CGFloat?
    @State private var grab: CGFloat = 0
    @State private var pressing = false
    @State private var onThumb = false
    /// Where the thumb was sent, while its owner catches up (a saved setting, an agent's answer): it keeps going there
    /// rather than sliding back to the old choice for those frames.
    @State private var heading: String?
    @State private var expiring: Task<Void, Never>?
    @State private var settling: Task<Void, Never>?
    @GestureState private var held = false
    @Environment(\.isEnabled) private var enabled
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(_ label: String, options: [Option], chosen: String, fill: Bool = false, pick: @escaping (String) -> Void) {
        (self.label, self.options, self.chosen, self.fill, self.pick) = (label, options, chosen, fill, pick)
    }

    public var body: some View {
        segments
            .background(alignment: .topLeading) {
                if let f = frames[shown], options.contains(where: { $0.id == shown }) { thumb(f) }
            }
            .gesture(drag, including: enabled ? .all : .none)
            .padding(2)
            .background(Color.primary.opacity(scheme == .dark ? 0.1 : 0.06), in: Capsule())
            .opacity(enabled ? 1 : 0.4)
            .onChange(of: chosen) {
                if let h = heading {  // our own pick arriving (or another): it's already on its way
                    if chosen == h { heading = nil; expiring?.cancel() }
                    return
                }
                lift()
            }
            // A press that ends without a release (the view goes, the window loses the mouse): let it all go.
            .onChange(of: held) { if !held, pressing { pressing = false; onThumb = false; dragX = nil; settle() } }
            .onDisappear { settling?.cancel(); expiring?.cancel(); lifted = false; dragX = nil; pressing = false; onThumb = false; heading = nil }
            .focusable(enabled, interactions: .activate)  // keyboard focus only: a click goes to the drag
            .focusEffectDisabled()
            .onKeyPress(.leftArrow) { step(-1) }
            .onKeyPress(.rightArrow) { step(1) }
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
                let on = o.id == shown
                // Room for the semibold name always, so choosing never changes the width.
                Text(o.name).font(.system(size: 12, weight: .semibold)).lineLimit(1).fixedSize().hidden()
                    .overlay { Text(o.name).font(.system(size: 12, weight: on ? .semibold : .regular)).lineLimit(1).fixedSize() }
                    .padding(.horizontal, Space.s12)
                    .frame(maxWidth: fill ? .infinity : nil)
                    .frame(height: Height.h24)
                    .contentShape(Rectangle())
                    .onGeometryChange(for: CGRect.self, of: { $0.frame(in: .named(Self.space)) }) { frames[o.id] = $0 }
            }
        }
        .fixedSize(horizontal: !fill, vertical: true)
        .coordinateSpace(.named(Self.space))
    }

    /// The grey thumb at rest; while pressed or moving, the clear lens (always there, faded, so it rides the motion).
    private func thumb(_ f: CGRect) -> some View {
        let x = dragX.map { $0 - f.width / 2 } ?? f.minX
        return ZStack {
            Capsule()
                .fill(scheme == .dark ? Color.white.opacity(0.2) : Color.white)
                .shadow(color: .black.opacity(scheme == .dark ? 0 : 0.12), radius: 1.5, y: 0.5)
                .opacity(lifted ? 0 : 1)
            Color.clear
                .glassEffect(.clear, in: Capsule())
                .overlay { Capsule().strokeBorder(.white.opacity(scheme == .dark ? 0.28 : 0.7), lineWidth: 0.5) }
                .scaleEffect(x: lifted ? 1.1 : 1, y: lifted ? 1.38 : 1)
                .opacity(lifted ? 1 : 0)
        }
        .frame(width: f.width, height: f.height)
        .padding(.leading, x)  // layout, not .offset, so the glass follows
        .padding(.top, f.minY)
        .animation(reduceMotion ? nil : dragX == nil ? .spring(duration: 0.45, bounce: 0.18) : .interactiveSpring(response: 0.14, dampingFraction: 0.86), value: x)
        .animation(reduceMotion ? nil : .spring(duration: 0.22), value: lifted)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        .transition(.identity)
    }

    private var drag: some Gesture {
        DragGesture(minimumDistance: 0, coordinateSpace: .named(Self.space))
            .updating($held) { _, held, _ in held = true }
            .onChanged { v in
                guard let f = frames[shown] else { return }
                if !pressing {
                    pressing = true
                    onThumb = f.insetBy(dx: -4, dy: -4).contains(v.startLocation)
                    if onThumb {
                        grab = v.startLocation.x - f.midX
                        settling?.cancel()
                        if !reduceMotion { lifted = true }
                    }
                }
                if onThumb { dragX = rubberBand(v.location.x - grab) }
            }
            .onEnded { v in
                defer { pressing = false; onThumb = false }
                if onThumb, let x = dragX {
                    let target = nearest(to: x)
                    dragX = nil
                    if target != shown { send(target) }
                    settle(after: 90)  // let go: it deflates as it slides home, as iOS's does
                } else if let id = options.first(where: { frames[$0.id]?.contains(CGPoint(x: v.location.x, y: frames[$0.id]?.midY ?? 0)) == true })?.id, id != shown {
                    send(id)  // a tap, or a drag that began off the thumb: where it ends
                    if !reduceMotion { lifted = true; settle(after: 260) }  // lifts, travels, drops as it arrives
                }
            }
    }

    /// The lens's centre, held within the first and last segments' centres, stretching a little past them.
    private func rubberBand(_ x: CGFloat) -> CGFloat {
        let centres = options.compactMap { frames[$0.id]?.midX }
        guard let lo = centres.min(), let hi = centres.max() else { return x }
        if x < lo { return lo - (lo - x) * 0.25 }
        if x > hi { return hi + (x - hi) * 0.25 }
        return x
    }

    private func nearest(to x: CGFloat) -> String {
        options.min { abs((frames[$0.id]?.midX ?? .infinity) - x) < abs((frames[$1.id]?.midX ?? .infinity) - x) }?.id ?? shown
    }

    private static let space = "ChoiceTrack"

    private func step(_ by: Int) -> KeyPress.Result {
        guard let i = options.firstIndex(where: { $0.id == shown }), options.indices.contains(i + by) else { return .ignored }
        send(options[i + by].id)
        if !reduceMotion { lifted = true; settle(after: 260) }
        return .handled
    }

    /// The choice the thumb shows: where it was sent, until the owner's choice catches up.
    private var shown: String { heading ?? chosen }

    /// Sends the thumb to `id` and asks the owner for it. If the owner never takes it, the thumb goes back after a second.
    private func send(_ id: String) {
        heading = id
        pick(id)
        if chosen == id { heading = nil; return }
        expiring?.cancel()
        expiring = Task {
            try? await Task.sleep(for: .seconds(1))
            if !Task.isCancelled { heading = nil }
        }
    }

    /// A change of choice: the thumb lifts into the lens while it travels, then settles.
    private func lift() {
        guard !reduceMotion, dragX == nil, !pressing else { return }
        lifted = true
        settle(after: 260)  // a tap: lifts, travels, drops as it arrives
    }

    private func settle(after ms: Int = 90) {
        settling?.cancel()
        settling = Task {
            try? await Task.sleep(for: .milliseconds(ms))
            if !Task.isCancelled { lifted = false }
        }
    }
}

/// A switch, as iOS 26's: a capsule track in the accent when on, a white pill knob. Press and the knob swells into a
/// clear Liquid Glass lens you can drag, the track's colour following how far across it is; let go (or tap) and it
/// snaps to a side and settles back into the knob.
public struct LoomSwitch: View {
    @Binding var isOn: Bool
    let label: String
    @State private var lifted = false
    @State private var dragX: CGFloat?
    @State private var grab: CGFloat = 0
    @State private var pressing = false
    @State private var moved = false
    @State private var settling: Task<Void, Never>?
    /// Where the knob was sent, while the owner catches up (a request to the daemon): it stays there meanwhile.
    @State private var heading: Bool?
    @State private var expiring: Task<Void, Never>?
    /// A press lifts the lens only once it's held past a click (or drags); a click is one motion on release.
    @State private var holding: Task<Void, Never>?
    @GestureState private var held = false
    @Environment(\.isEnabled) private var enabled
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static let width: CGFloat = 48, height: CGFloat = 22, knob: CGFloat = 30, inset: CGFloat = 2
    private var offX: CGFloat { Self.inset + Self.knob / 2 }
    private var onX: CGFloat { Self.width - Self.inset - Self.knob / 2 }

    public init(_ label: String, isOn: Binding<Bool>) {
        self.label = label
        _isOn = isOn
    }

    public var body: some View {
        let cx = dragX ?? (shown ? onX : offX)
        let t = min(1, max(0, (cx - offX) / (onX - offX)))
        ZStack(alignment: .topLeading) {
            Capsule().fill(scheme == .dark ? Color.white.opacity(0.2) : Color.black.opacity(0.1))
            Capsule().fill(Ink.ink.color).opacity(t)
            ZStack {
                Capsule().fill(.white).shadow(color: .black.opacity(0.2), radius: 1.5, y: 1).opacity(lifted ? 0 : 1)
                Color.clear
                    .glassEffect(.clear, in: Capsule())
                    .overlay { Capsule().strokeBorder(.white.opacity(scheme == .dark ? 0.3 : 0.75), lineWidth: 0.5) }
                    .opacity(lifted ? 1 : 0)
            }
            .frame(width: Self.knob, height: Self.height - 2 * Self.inset)
            .scaleEffect(x: lifted ? 1.4 : 1, y: lifted ? 1.6 : 1)
            .padding(.leading, cx - Self.knob / 2)  // layout, not .offset, so the glass follows
            .padding(.top, Self.inset)
        }
        .frame(width: Self.width, height: Self.height)
        .animation(reduceMotion ? nil : dragX == nil ? .spring(duration: 0.4, bounce: 0.2) : .interactiveSpring(response: 0.14, dampingFraction: 0.86), value: cx)
        .animation(reduceMotion ? nil : .spring(duration: lifted ? 0.18 : 0.3), value: lifted)  // rises quick, lands soft
        .contentShape(Capsule())
        .gesture(drag, including: enabled ? .all : .none)
        .opacity(enabled ? 1 : 0.5)
        .onChange(of: held) { if !held, pressing { pressing = false; moved = false; dragX = nil; holding?.cancel(); settle(after: 90) } }
        .onChange(of: isOn) { if isOn == heading { heading = nil; expiring?.cancel() } }
        .onDisappear { settling?.cancel(); expiring?.cancel(); holding?.cancel(); lifted = false; dragX = nil; pressing = false; moved = false; heading = nil }
        .focusable(enabled, interactions: .activate)  // keyboard focus only: a click goes to the drag
        .focusEffectDisabled()
        .onKeyPress(.space) { send(!shown); return .handled }
        .accessibilityRepresentation { Toggle(label, isOn: $isOn) }
    }

    private var drag: some Gesture {
        DragGesture(minimumDistance: 0)
            .updating($held) { _, held, _ in held = true }
            .onChanged { v in
                if !pressing {
                    pressing = true
                    moved = false
                    grab = v.startLocation.x - (shown ? onX : offX)
                    settling?.cancel()
                    holding?.cancel()
                    holding = Task {
                        try? await Task.sleep(for: .milliseconds(180))  // longer than a slow click
                        if !Task.isCancelled, pressing, !reduceMotion { lifted = true }
                    }
                }
                if abs(v.translation.width) > 3, !moved { moved = true; if !reduceMotion { lifted = true } }
                if moved { dragX = min(onX + 3, max(offX - 3, v.location.x - grab)) }
            }
            .onEnded { _ in
                defer { pressing = false }
                holding?.cancel()
                if moved, let x = dragX {
                    let on = x > (offX + onX) / 2
                    dragX = nil
                    if on != shown { send(on) }
                    settle(after: 90)  // let go: deflates as it lands
                } else {
                    // A click: rise, slide and land as one motion — the lens swells as the knob sets off and starts
                    // shrinking halfway across, so it's the knob again as it arrives.
                    send(!shown)
                    if !reduceMotion { lifted = true }
                    settle(after: 150)
                }
            }
    }

    private var shown: Bool { heading ?? isOn }

    private func send(_ on: Bool) {
        heading = on
        isOn = on
        if isOn == on { heading = nil; return }
        expiring?.cancel()
        expiring = Task {
            try? await Task.sleep(for: .seconds(1))
            if !Task.isCancelled { heading = nil }
        }
    }

    private func settle(after ms: Int) {
        settling?.cancel()
        settling = Task {
            try? await Task.sleep(for: .milliseconds(ms))  // a drag deflates as it lands; a tap shows its slide first
            if !Task.isCancelled { lifted = false }
        }
    }
}
