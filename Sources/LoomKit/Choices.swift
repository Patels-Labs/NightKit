import SwiftUI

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

/// A few choices side by side: the native segmented control.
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

    public init(_ label: String, options: [Option], chosen: String, pick: @escaping (String) -> Void) {
        (self.label, self.options, self.chosen, self.pick) = (label, options, chosen, pick)
    }

    public var body: some View {
        Picker(label, selection: Binding(get: { chosen }, set: pick)) {
            ForEach(options) { Text($0.name).tag($0.id) }
        }
        .pickerStyle(.segmented)
        .labelsHidden()
        .fixedSize()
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
