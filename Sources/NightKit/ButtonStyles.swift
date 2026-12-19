// SPDX-License-Identifier: MIT
import SwiftUI

public extension View {
    /// A button for a row or a bar: the native Liquid Glass button, small or regular. Every non-primary button in Nightkite.
    func quietButton(small: Bool = false) -> some View {
        buttonStyle(.glass).controlSize(small ? .small : .regular)
    }

    /// The one primary action in a group (`glass.prominent`): the native prominent glass button in ink.
    func prominentButton(small: Bool = false) -> some View {
        buttonStyle(.glassProminent).tint(Ink.ink.color).controlSize(small ? .small : .regular)
    }
}
