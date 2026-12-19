// SPDX-License-Identifier: MIT
import SwiftUI

/// A bare keycap (§7): radius 6, 9% fill, 0.5 pt edge. Sits directly in its row, never in a field.
public struct Keycap: View {
    let label: String
    public init(_ label: String) { self.label = label }

    public var body: some View {
        let shape = RoundedRectangle(cornerRadius: Radius.xs, style: .continuous)
        Text(label)
            .nightText(.body)
            .padding(.horizontal, Space.s8)
            .frame(minWidth: Height.h24, minHeight: Height.h24)
            .background(Color.primary.opacity(0.09), in: shape)
            .overlay { shape.strokeBorder(Color(nsColor: .separatorColor), lineWidth: 0.5) }
    }
}
