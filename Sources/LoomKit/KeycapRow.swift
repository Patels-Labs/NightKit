// SPDX-License-Identifier: MIT
import SwiftUI

/// A shortcut as bare keycaps (§7). When the keys change, the old ones fade out and the new ones drop in one by
/// one (`motion.bouncy`, 60 ms apart, from 10 pt above at 80%), as Glint's recorder does. The first keys shown
/// sit still, unless `dropsIn` (a recorder putting its keys back). Reduce Motion: a `motion.quick` cross-fade in place.
public struct KeycapRow: View {
    let caps: [String]
    @State private var shown: Shown
    @State private var first: Int

    struct Shown: Equatable { var caps: [String]; var generation: Int }

    public init(_ caps: [String], dropsIn: Bool = false) {
        self.caps = caps
        _shown = State(initialValue: Shown(caps: caps, generation: 0))
        _first = State(initialValue: dropsIn ? -1 : 0)
    }

    public var body: some View {
        ZStack(alignment: .trailing) {
            // One generation at a time, layered so the leaving keys don't push the arriving ones aside.
            ForEach([shown], id: \.generation) { s in
                HStack(spacing: Space.s4) {
                    ForEach(Array(s.caps.enumerated()), id: \.offset) { i, cap in
                        DropIn(index: i, still: s.generation == first) { Keycap(cap) }
                    }
                }
                .transition(.opacity.animation(Motion.quick.animation))
            }
        }
        .onChange(of: caps) { shown = Shown(caps: caps, generation: shown.generation + 1) }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(caps.joined(separator: " "))
    }
}

/// One keycap's arrival: dropping in after `index` × 60 ms, or already there when `still`.
private struct DropIn<Content: View>: View {
    let index: Int
    let still: Bool
    @ViewBuilder let content: Content
    @State private var landed = false

    var body: some View {
        let up = !(still || landed)
        content
            .offset(y: up && !Motion.reduced ? -10 : 0)
            .scaleEffect(up && !Motion.reduced ? 0.8 : 1)
            .opacity(up ? 0 : 1)
            .onAppear {
                guard !still else { return }
                let a = Motion.reduced ? Motion.quick.animation : Motion.bouncy.animation.delay(Double(index) * KeycapRow.stagger)
                withAnimation(a) { landed = true }
            }
    }
}

extension KeycapRow {
    /// Between one keycap's drop and the next (Glint's recorder).
    public static let stagger = 0.06
}
