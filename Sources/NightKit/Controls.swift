// SPDX-License-Identifier: MIT
import AppKit
import SwiftUI

/// A glyph button: 13 pt symbol, secondary, a 6% fill on hover and 0.97 pressed. `filled` gives it a quiet circle at
/// rest (a back button). 24 pt (`small`) or 28 pt.
public struct IconButton: View {
    let symbol: String
    let help: String
    let small: Bool
    let filled: Bool
    let action: () -> Void

    public init(_ symbol: String, help: String, small: Bool = false, filled: Bool = false, action: @escaping () -> Void) {
        (self.symbol, self.help, self.small, self.filled, self.action) = (symbol, help, small, filled, action)
    }

    public var body: some View {
        let side = small ? Height.h24 : Height.h28
        Button(action: action) {
            Image(systemName: symbol).font(.system(size: small ? 12 : 13, weight: .medium))
                .foregroundStyle(filled ? AnyShapeStyle(Color.primary.opacity(0.7)) : AnyShapeStyle(.secondary))  // on its circle, a touch brighter
                .frame(width: side, height: side)
                .background(Color.primary.opacity(filled ? 0.08 : 0), in: Circle())
                .contentShape(Circle())
        }
        .buttonStyle(Press())
        .help(help)
        .accessibilityLabel(help)
    }

    private struct Press: ButtonStyle {
        @Environment(\.isEnabled) private var enabled
        func makeBody(configuration: Configuration) -> some View {
            configuration.label.hoverFill(in: Circle(), pressed: configuration.isPressed).opacity(enabled ? 1 : 0.4)
        }
    }
}

/// The one primary action as a circle of ink with a white glyph (send, new): 28 pt, or `size`. 40% when disabled.
public struct CircleButtonStyle: ButtonStyle {
    let size: CGFloat
    public init(size: CGFloat = Height.h28) { self.size = size }
    @Environment(\.isEnabled) private var enabled

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(Ink.ink.color.opacity(enabled ? 1 : 0.4), in: Circle())
            .contentShape(Circle())
            .scaleEffect(configuration.isPressed ? Scale.press : 1)
            .animation(Motion.snap.animation, value: configuration.isPressed)
    }
}

/// A quiet field (§7): a 10% fill, no bezel, no focus ring; a capsule for one line, radius 12 for more.
public struct QuietField: ViewModifier {
    let multiline: Bool
    public func body(content: Content) -> some View {
        content
            .textFieldStyle(.plain)
            .padding(.horizontal, multiline ? Space.s12 : Space.s12)
            .padding(.vertical, multiline ? Space.s8 : 0)
            .frame(minHeight: multiline ? nil : Height.h28)
            .background(Color.primary.opacity(0.1), in: RoundedRectangle(cornerRadius: multiline ? Radius.md : Height.h28 / 2, style: .continuous))
            .focusEffectDisabled()
            .tint(Ink.ink.color)  // the caret and selection in the accent
    }
}

public extension View {
    /// See `QuietField`.
    func quietField(multiline: Bool = false) -> some View { modifier(QuietField(multiline: multiline)) }
}

/// Copy, with an answer: the glyph turns into a check in ink, `copied` holds for 1.5 s (so a label can say
/// "Copied"), and the glint sweeps once — copying commits, the design system's own example.
public struct CopyButton: View {
    let text: () -> String
    @Binding var copied: Bool
    let help: String
    @State private var glints = 0

    public init(text: @escaping () -> String, copied: Binding<Bool>, help: String = "Copy") {
        (self.text, self._copied, self.help) = (text, copied, help)
    }

    public var body: some View {
        Button(action: copy) {
            Image(systemName: copied ? "checkmark" : "doc.on.doc")
                .font(.system(size: 13))
                .contentTransition(.symbolEffect(.replace))
                .foregroundStyle(copied ? AnyShapeStyle(Ink.ink.color) : AnyShapeStyle(.secondary))
                .frame(width: Height.h24, height: Height.h24)
        }
        .buttonStyle(HoverButtonStyle(radius: Radius.xs))
        .glint(trigger: glints, in: RoundedRectangle(cornerRadius: Radius.xs, style: .continuous))
        .help(copied ? "Copied" : help)
        .accessibilityLabel(copied ? "Copied" : help)
    }

    private func copy() {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text(), forType: .string)
        withAnimation(Motion.quick.animation) { copied = true }
        glints += 1
        let mine = glints
        Task {
            try? await Task.sleep(for: .seconds(1.5))
            if glints == mine { withAnimation(Motion.quick.animation) { copied = false } }
        }
    }
}

/// A row that opens a page: the whole row is the button, with a chevron, as in System Settings. 34 / 42 pt.
public struct NavRow: View {
    let label: String
    let detail: String
    let open: () -> Void

    public init(label: String, detail: String = "", open: @escaping () -> Void) { (self.label, self.detail, self.open) = (label, detail, open) }

    public var body: some View {
        Button(action: open) {
            HStack(spacing: Space.s12) {
                VStack(alignment: .leading, spacing: 1) {
                    Text(label)
                    if !detail.isEmpty { Text(detail).nightText(.footnote) }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "chevron.right").font(.system(size: 11, weight: .semibold)).foregroundStyle(.tertiary).accessibilityHidden(true)
            }
            .nightText(.body)
            .padding(.horizontal, Space.s12)
            .frame(minHeight: detail.isEmpty ? 34 : 42)
            .contentShape(Rectangle())
        }
        .buttonStyle(HoverButtonStyle(radius: Radius.sm))
        .accessibilityLabel(label)
        .accessibilityHint(detail)
    }
}

/// A line that folds something open beneath it: its words, then a chevron that turns (`motion.smooth`).
public struct FoldHeader: View {
    let title: String
    let open: Bool
    let toggle: () -> Void

    public init(_ title: String, open: Bool, toggle: @escaping () -> Void) { (self.title, self.open, self.toggle) = (title, open, toggle) }

    public var body: some View {
        Button(action: toggle) {
            HStack(spacing: Space.s4) {
                Text(title).lineLimit(1).contentTransition(.opacity)
                Image(systemName: "chevron.right").font(.system(size: 11, weight: .semibold)).rotationEffect(.degrees(open ? 90 : 0))
            }
            .foregroundStyle(.secondary)
            .frame(height: Height.h24)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
        .accessibilityValue(open ? "expanded" : "collapsed")
    }
}

/// A setting or choice with a handful of options: a quiet chip with the value, opening a popover of choices in a
/// card (grouped by `group`, options that can't be picked dimmed), with an optional action under them.
public struct MenuPicker: View {
    public struct Option: Identifiable {
        public let id: String
        public let name: String
        public let detail: String
        public let group: Int
        public let enabled: Bool
        public init(id: String, name: String, detail: String = "", group: Int = 0, enabled: Bool = true) {
            (self.id, self.name, self.detail, self.group, self.enabled) = (id, name, detail, group, enabled)
        }
    }

    let title: String
    let options: [Option]
    let chosen: String
    let filled: Bool
    let action: (label: String, run: () -> Void)?
    let pick: (String) -> Void
    @State private var open = false
    @State private var closing: Task<Void, Never>?
    @State private var picked: String?

    public init(_ title: String, options: [Option], chosen: String, filled: Bool = true,
                action: (label: String, run: () -> Void)? = nil, pick: @escaping (String) -> Void) {
        (self.title, self.options, self.chosen, self.filled, self.action, self.pick) = (title, options, chosen, filled, action, pick)
    }

    public var body: some View {
        let current = picked ?? chosen
        MenuChip(help: title, accessibility: "\(title), \(name(current))", open: open, filled: filled, small: true,
                 action: { closing?.cancel(); open.toggle() }) {
            Text(name(current)).contentTransition(.opacity)
        }
        // Anchored at the chevron, which stays put: the chip ends its row and grows leftwards as its value changes, so
        // anchoring the whole chip would move the popover with every value's length.
        .overlay(alignment: .trailing) { Color.clear.frame(width: 26, height: Height.h24).allowsHitTesting(false)  // centred on the chevron
        .popover(isPresented: $open, arrowEdge: .bottom) {
            VStack(alignment: .leading, spacing: 6) {
                Text(title).nightText(.headline).padding(.horizontal, Space.s12).padding(.top, Space.s4)
                ForEach(Array(Set(options.map(\.group))).sorted(), id: \.self) { g in
                    ChoiceCard {
                        ForEach(options.filter { $0.group == g }) { o in
                            ChoiceRow(title: o.name, detail: o.detail, chosen: o.id == current) { choose(o.id) }
                                .disabled(!o.enabled)
                                .opacity(o.enabled ? 1 : 0.45)
                        }
                    }
                }
                if let action {
                    Button(action.label) { open = false; action.run() }
                        .buttonStyle(HoverButtonStyle(radius: Radius.sm))
                        .padding(.horizontal, Space.s12)
                        .frame(height: 30)
                }
            }
            .padding(Space.s8)  // concentric: the popover's corner, less 8, is the cards' 12
            .frame(width: 300)
        } }
        .animation(Motion.quick.animation, value: current)
        .onChange(of: chosen) { picked = nil }
        .onChange(of: open) { if !open { picked = nil } }  // a pick the owner refused doesn't stay shown
    }

    private func name(_ id: String) -> String { options.first { $0.id == id }?.name ?? "Choose…" }

    private func choose(_ id: String) {
        picked = id
        pick(id)
        closing?.cancel()
        closing = Task { try? await Task.sleep(for: .milliseconds(180)); if !Task.isCancelled { open = false } }
    }
}

/// A whole-row button that can be the one shown or chosen (a sidebar row with its popover open, a file in a
/// list): a 10% fill when `selected`, 6% on hover, 0.97 pressed.
public struct RowButtonStyle: ButtonStyle {
    let selected: Bool
    let radius: CGFloat
    public init(selected: Bool = false, radius: CGFloat = Radius.smMax) { (self.selected, self.radius) = (selected, radius) }
    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(Color.primary.opacity(selected ? 0.1 : 0), in: RoundedRectangle(cornerRadius: radius, style: .continuous))
            .contentShape(Rectangle())
            .hoverFill(radius: radius, pressed: configuration.isPressed)
            .animation(Motion.snap.animation, value: selected)
    }
}

/// A tag for something attached or picked: a glyph, its name and ×, in an 8% capsule, 28 pt.
public struct TagChip: View {
    let symbol: String
    let title: String
    let remove: () -> Void

    public init(_ title: String, symbol: String, remove: @escaping () -> Void) { (self.title, self.symbol, self.remove) = (title, symbol, remove) }

    public var body: some View {
        HStack(spacing: 6) {
            Image(systemName: symbol).font(.system(size: 12)).foregroundStyle(.secondary).accessibilityHidden(true)
            Text(title).font(.system(size: 12)).lineLimit(1).truncationMode(.middle)
            IconButton("xmark", help: "Remove \(title)", small: true, action: remove)
                .padding(.trailing, -2)
        }
        .padding(.leading, 10)
        .padding(.trailing, Space.s4)
        .frame(height: Height.h28)
        .background(Color.primary.opacity(0.08), in: Capsule())
    }
}
