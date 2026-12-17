import AppKit
import SwiftUI

/// A glyph button: the native borderless one; `filled` is the native glass circle (a back button).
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
        let button = Button(action: action) { Image(systemName: symbol) }
            .controlSize(small ? .small : .regular)
            .help(help)
            .accessibilityLabel(help)
        if filled { button.buttonStyle(.glass).buttonBorderShape(.circle) } else { button.buttonStyle(.borderless) }
    }
}

public extension View {
    /// The one primary action as a circle (send, new): the native prominent glass button in the accent.
    func circleButton(large: Bool = false) -> some View {
        buttonStyle(.glassProminent).buttonBorderShape(.circle).tint(Ink.ink.color).controlSize(large ? .large : .regular)
    }

    /// A text field: the native rounded one.
    func quietField(multiline: Bool = false) -> some View { textFieldStyle(.roundedBorder) }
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
                    if !detail.isEmpty { Text(detail).loomText(.footnote) }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "chevron.right").font(.system(size: 11, weight: .semibold)).foregroundStyle(.tertiary).accessibilityHidden(true)
            }
            .loomText(.body)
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

/// A setting or choice with a handful of options: the native pop-up menu, grouped by `group` (options that can't be
/// picked disabled, a detail as the item's subtitle), with an optional action under them.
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
    let action: (label: String, run: () -> Void)?
    let pick: (String) -> Void

    public init(_ title: String, options: [Option], chosen: String, filled: Bool = true,
                action: (label: String, run: () -> Void)? = nil, pick: @escaping (String) -> Void) {
        (self.title, self.options, self.chosen, self.action, self.pick) = (title, options, chosen, action, pick)
    }

    public var body: some View {
        Menu {
            Picker(title, selection: Binding(get: { chosen }, set: { id in if options.first(where: { $0.id == id })?.enabled == true { pick(id) } })) {
                ForEach(Array(Set(options.map(\.group))).sorted(), id: \.self) { g in
                    Section {
                        ForEach(options.filter { $0.group == g }) { o in
                            Text(o.name).tag(o.id).disabled(!o.enabled)
                        }
                    }
                }
            }
            .pickerStyle(.inline)
            .labelsHidden()
            if let action {
                Divider()
                Button(action.label, action: action.run)
            }
        } label: {
            Text(options.first { $0.id == chosen }?.name ?? "Choose…")
        }
        .fixedSize()
        .accessibilityLabel(title)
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
