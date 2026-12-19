// SPDX-License-Identifier: MIT
import SwiftUI

/// One tab in a `CapsuleTabs` strip.
public struct CapsuleTab<ID: Hashable>: Identifiable {
    public let id: ID
    public let symbol: String
    public let title: String
    public let note: String?
    /// False for a tab that's always there (an overview): it shows no close button.
    public let closable: Bool
    /// An empty `title` makes a glyph-only tab; `accessibilityLabel` then names it.
    public let accessibilityLabel: String?
    public init(id: ID, symbol: String, title: String, note: String? = nil, closable: Bool = true, accessibilityLabel: String? = nil) {
        self.id = id
        self.symbol = symbol
        self.title = title
        self.note = note
        self.closable = closable
        self.accessibilityLabel = accessibilityLabel
    }
}

/// A glass strip of tabs (36 pt). The selected tab sits in an ink capsule that glides between tabs
/// (`motion.glide`); its glyph and title turn white. Hovering a tab shows its close button.
public struct CapsuleTabs<ID: Hashable>: View {
    let tabs: [CapsuleTab<ID>]
    @Binding var selection: ID?
    let onClose: ((ID) -> Void)?
    @Namespace private var ns

    public init(_ tabs: [CapsuleTab<ID>], selection: Binding<ID?>, onClose: ((ID) -> Void)? = nil) {
        self.tabs = tabs
        _selection = selection
        self.onClose = onClose
    }

    public var body: some View {
        HStack(spacing: 0) {
            ForEach(tabs) { tab in
                TabItem(tab: tab, selected: tab.id == selection, ns: ns, onClose: tab.closable ? onClose.map { close in { close(tab.id) } } : nil) {
                    selection = tab.id
                }
            }
        }
        .padding(.horizontal, 3)
        .frame(height: Height.h36)
        .glassSurface(radius: Height.h36 / 2)
        .animation(Motion.glide.animation, value: selection)
        .animation(Motion.glide.animation, value: tabs.map(\.id))
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Open tabs")
    }
}

private struct TabItem<ID: Hashable>: View {
    let tab: CapsuleTab<ID>
    let selected: Bool
    let ns: Namespace.ID
    let onClose: (() -> Void)?
    let pick: () -> Void
    @State private var hovering = false

    var body: some View {
        let showClose = onClose != nil && (hovering || selected)
        HStack(spacing: 6) {
            Image(systemName: tab.symbol).font(.system(size: 13, weight: .medium)).frame(width: 16).accessibilityHidden(true)
            if !tab.title.isEmpty {
                Text(tab.title.count > 28 ? tab.title.prefix(27) + "…" : tab.title).lineLimit(1).truncationMode(.tail)
            }
            if let note = tab.note {
                Text(note).font(.system(size: 12)).foregroundStyle(selected ? AnyShapeStyle(.white.opacity(0.75)) : AnyShapeStyle(.secondary)).lineLimit(1)
            }
            if showClose, let onClose {
                // In the row, not an overlay: an overlay's button lost its clicks to the tab's tap.
                Button(action: onClose) {
                    Image(systemName: "xmark").font(.system(size: 9, weight: .bold))
                }
                .buttonStyle(GlyphButtonStyle(width: 16, height: 16))
                .foregroundStyle(selected ? AnyShapeStyle(.white) : AnyShapeStyle(.secondary))
                .padding(.trailing, -Space.s4)
                .accessibilityLabel("Close tab")
                .transition(.opacity)
            }
        }
        .nightText(.body)
        .foregroundStyle(selected ? AnyShapeStyle(.white) : AnyShapeStyle(.primary))
        .padding(.leading, Space.s8)
        .padding(.trailing, showClose ? Space.s8 : tab.title.isEmpty ? Space.s8 : Space.s12)
        .frame(height: Height.h28)
        .background {
            if selected { Capsule().fill(Ink.ink.color).matchedGeometryEffect(id: "selection", in: ns) }
        }
        .contentShape(Capsule())
        .onTapGesture(perform: pick)
        .onHover { hovering = $0 }
        .animation(Motion.snap.animation, value: showClose)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(tab.accessibilityLabel ?? [tab.title, tab.note].compactMap { $0 }.joined(separator: ", "))
        .accessibilityAddTraits(selected ? [.isButton, .isSelected] : .isButton)
        .accessibilityAction(.default, pick)
        .accessibilityActions { if let onClose { Button("Close Tab", action: onClose) } }  // its × only shows on hover
    }
}
