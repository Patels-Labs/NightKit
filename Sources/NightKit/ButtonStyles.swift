// SPDX-License-Identifier: MIT
import AppKit
import SwiftUI

/// How `quietButton`, `prominentButton` and `destructiveButton` are drawn. All three are the same capsules at the same
/// heights, so an app can switch between them without its layout moving.
///
/// Set `ButtonDesign.standard` once for the whole app; use `.buttonDesign(_:)` for a button or a section that differs.
public enum ButtonDesign: String, CaseIterable, Sendable {
    /// Flat capsules: an 8% fill, the primary in solid ink, a delete on a faint red.
    case quiet
    /// The system's Liquid Glass capsules. On macOS 27 their hover and press are the system's own.
    case glass
    /// No fill until hover, but for the primary in solid ink.
    case bare

    /// The app's design, wherever `.buttonDesign(_:)` doesn't say otherwise. Every window follows it, and redraws when
    /// it changes.
    @MainActor public static var standard: ButtonDesign {
        get { Standard.shared.design }
        set { Standard.shared.design = newValue }
    }

    @MainActor @Observable fileprivate final class Standard {
        static let shared = Standard()
        var design = ButtonDesign.glass
    }
}

extension EnvironmentValues {
    /// nil: `ButtonDesign.standard`.
    @Entry var buttonDesign: ButtonDesign?
}

public extension View {
    /// Draws the buttons in this view in `design`, whatever the app's standard is. On a single button it goes after its
    /// style: `Button("Skip") { }.quietButton().buttonDesign(.bare)`.
    func buttonDesign(_ design: ButtonDesign) -> some View { environment(\.buttonDesign, design) }

    /// A button for a row or a bar: a capsule (§5), 28 pt or 24 pt (`small`). Every button that isn't the primary one.
    /// Drawn in the app's `ButtonDesign`.
    func quietButton(small: Bool = false) -> some View { modifier(DesignedButton(role: .quiet, small: small)) }

    /// The one primary action in a group (`glass.prominent`): a capsule in ink with a white label, in every design.
    func prominentButton(small: Bool = false) -> some View { modifier(DesignedButton(role: .prominent, small: small)) }

    /// An action that deletes or removes something: the quiet button with a `systemRed` label. Never the primary action
    /// and never solid red; when it can't be undone, confirm it first.
    func destructiveButton(small: Bool = false) -> some View { modifier(DesignedButton(role: .destructive, small: small)) }
}

private enum ButtonRole { case quiet, prominent, destructive }

private struct DesignedButton: ViewModifier {
    let role: ButtonRole
    let small: Bool
    @Environment(\.buttonDesign) private var chosen

    func body(content: Content) -> some View {
        let design = chosen ?? .standard
        switch (design, role) {
        case (.glass, .quiet): glass(content.buttonStyle(.glass))
        case (.glass, .prominent): glass(content.buttonStyle(.glassProminent).tint(Ink.ink.color))
        case (.glass, .destructive): glass(content.buttonStyle(.glass)).foregroundStyle(Color(nsColor: .systemRed))
        default: content.buttonStyle(FlatButtonStyle(role: role, small: small, bare: design == .bare))
        }
    }

    // On macOS 27 the system glass button at its default size is a 6 pt rounded rectangle; a size up, in a capsule, is §5's.
    private func glass(_ button: some View) -> some View {
        button.buttonBorderShape(.capsule).controlSize(small ? .regular : .large)
    }
}

/// The quiet and bare designs: §7's hover (6%) and press (0.97) over a flat fill, 40% when disabled.
private struct FlatButtonStyle: ButtonStyle {
    let role: ButtonRole
    let small: Bool
    let bare: Bool
    @Environment(\.isEnabled) private var enabled
    @Environment(\.colorSchemeContrast) private var contrast

    private var fill: Color {
        switch role {
        case .prominent: Ink.ink.color
        case .destructive: Color(nsColor: .systemRed).opacity(bare ? 0 : 0.1)
        case .quiet: Color.primary.opacity(bare ? 0 : 0.08)
        }
    }

    private var label: Color {
        switch role {
        case .prominent: .white
        case .destructive: Color(nsColor: .systemRed)
        case .quiet: .primary
        }
    }

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(NightFont.body.font)
            .lineLimit(1)
            .foregroundStyle(label)
            .padding(.horizontal, small ? Space.s12 : 14)
            .frame(height: small ? Height.h24 : Height.h28)
            .hoverFill(in: Capsule())  // between the label and the fill, so it shows on ink too
            .background(fill, in: Capsule())
            .overlay {  // §9: an edge, as these fills are faint
                if contrast == .increased, role != .prominent { Capsule().strokeBorder(Color(nsColor: .separatorColor), lineWidth: 1) }
            }
            .contentShape(Capsule())
            .contentShape(.focusEffect, Capsule())
            .opacity(enabled ? 1 : 0.4)
            .scaleEffect(configuration.isPressed ? Scale.press : 1)
            .animation(Motion.snap.animation, value: configuration.isPressed)
    }
}
