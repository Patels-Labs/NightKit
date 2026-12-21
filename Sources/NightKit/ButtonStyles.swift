// SPDX-License-Identifier: MIT
import AppKit
import SwiftUI

public extension View {
    /// A button for a row or a bar: the native Liquid Glass button as a capsule (§5), 28 pt or 24 pt (`small`).
    /// Every non-primary button in Nightkite. Hover and press come from the system's interactive glass.
    func quietButton(small: Bool = false) -> some View {
        buttonStyle(.glass).glassCapsule(small: small)
    }

    /// The one primary action in a group (`glass.prominent`): the native prominent glass capsule in ink.
    func prominentButton(small: Bool = false) -> some View {
        buttonStyle(.glassProminent).tint(Ink.ink.color).glassCapsule(small: small)
    }

    /// An action that deletes or removes something: the quiet glass capsule with a `systemRed` label. Never the
    /// primary action and never filled red; when it can't be undone, confirm it first.
    func destructiveButton(small: Bool = false) -> some View {
        quietButton(small: small).foregroundStyle(Color(nsColor: .systemRed))
    }
}

private extension View {
    // On macOS 27 the system glass button at its default size is a 6 pt rounded rectangle; a size up, in a capsule, is §5's.
    func glassCapsule(small: Bool) -> some View {
        buttonBorderShape(.capsule).controlSize(small ? .regular : .large)
    }
}
