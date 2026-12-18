// SPDX-License-Identifier: MIT
import SwiftUI

/// One ink ring that moves between the items of a choice (icon tiles, editor tiles) instead of each item drawing
/// its own (§2: the selection slides to the new item). It glides (`motion.glide`) with its leading edge ahead of
/// its trailing one, so it stretches up to 8% along its travel (`Scale.lensStretch`), narrows a little across it,
/// and settles back round. The first selection appears in place (`scale.appear`). Reduce Motion: a cross-fade in place.
///
/// Mark each item with `selectionRingItem(id)`, then put `selectionRing(selected, cornerRadius:)` on their container.
public extension View {
    func selectionRingItem<ID: Hashable & Sendable>(_ id: ID) -> some View {
        anchorPreference(key: RingAnchors.self, value: .bounds) { [AnyHashable(id): $0] }
    }

    func selectionRing<ID: Hashable & Sendable>(_ selected: ID?, cornerRadius: CGFloat, lineWidth: CGFloat = 1.5) -> some View {
        overlayPreferenceValue(RingAnchors.self) { anchors in
            GeometryReader { geo in
                let id = selected.map(AnyHashable.init)
                Ring(id: id, target: id.flatMap { anchors[$0] }.map { geo[$0] }, radius: cornerRadius, lineWidth: lineWidth)
            }
            .allowsHitTesting(false)
        }
    }
}

struct RingAnchors: PreferenceKey {
    nonisolated(unsafe) static let defaultValue: [AnyHashable: Anchor<CGRect>] = [:]  // empty, never mutated
    static func reduce(value: inout [AnyHashable: Anchor<CGRect>], nextValue: () -> [AnyHashable: Anchor<CGRect>]) {
        value.merge(nextValue()) { $1 }
    }
}

private struct Ring: View {
    let id: AnyHashable?
    let target: CGRect?
    let radius: CGFloat
    let lineWidth: CGFloat
    @State private var motion = RingMotion()
    @State private var shownID: AnyHashable?
    /// Frames are drawn only while the ring moves.
    @State private var moving = 0

    var body: some View {
        Group {
            if Motion.reduced {
                ZStack {
                    if let target {
                        shape(target).id(id).transition(.opacity)
                    }
                }
                .animation(Motion.quick.animation, value: id)
            } else if let target {
                TimelineView(.animation(paused: moving == 0)) { t in
                    shape(motion.rect(at: t.date) ?? target)
                }
                .transition(.scale(scale: Scale.appear).combined(with: .opacity))
            }
        }
        .animation(Motion.quick.animation, value: id == nil)
        .onChange(of: target, initial: true) { _, rect in
            guard let rect else { shownID = nil; return }
            // A new choice glides there; the same one moved by layout (a resize) follows at once.
            let glide = shownID != nil && shownID != id
            motion.move(to: rect, glide: glide, at: .now)
            shownID = id
            guard glide else { return }
            moving += 1
            Task {
                try? await Task.sleep(for: .seconds(RingMotion.trail.settlingDuration))
                moving -= 1
            }
        }
    }

    private func shape(_ r: CGRect) -> some View {
        RoundedRectangle(cornerRadius: radius, style: .continuous)
            .strokeBorder(Ink.ink.color, lineWidth: lineWidth)
            .frame(width: r.width, height: r.height)
            .position(x: r.midX, y: r.midY)
    }
}

/// Four edges on springs. The edge leading the travel moves on `motion.glide`; the trailing one a touch slower,
/// so the ring stretches while moving (capped at `Scale.lensStretch`) and squashes as the lead overshoots.
struct RingMotion {
    struct Edge {
        var from = 0.0, to = 0.0, velocity = 0.0
        var start = Date.distantPast
        var spring = Spring(duration: Motion.glide.spec.duration, bounce: Motion.glide.spec.bounce)

        func value(_ t: Date) -> Double { spring.value(fromValue: from, toValue: to, initialVelocity: velocity, time: t.timeIntervalSince(start)) }
        func speed(_ t: Date) -> Double { spring.velocity(fromValue: from, toValue: to, initialVelocity: velocity, time: t.timeIntervalSince(start)) }

        /// Retargets from where it is now, keeping its speed (§6: start from the presentation value).
        mutating func go(_ target: Double, _ s: Spring, _ t: Date) {
            (from, velocity) = (value(t), speed(t))
            (to, start, spring) = (target, t, s)
        }

        mutating func jump(_ target: Double) { (from, to, velocity, start) = (target, target, 0, .distantPast) }
    }

    static let lead = Spring(duration: Motion.glide.spec.duration, bounce: Motion.glide.spec.bounce)
    static let trail = Spring(duration: Motion.glide.spec.duration * 1.3, bounce: Motion.glide.spec.bounce)

    var minX = Edge(), maxX = Edge(), minY = Edge(), maxY = Edge()
    var size = CGSize.zero
    var started = false

    mutating func move(to r: CGRect, glide: Bool, at t: Date) {
        defer { started = true; size = r.size }
        guard glide, started else {
            minX.jump(r.minX); maxX.jump(r.maxX); minY.jump(r.minY); maxY.jump(r.maxY)
            return
        }
        let right = r.midX >= (minX.to + maxX.to) / 2, down = r.midY >= (minY.to + maxY.to) / 2
        maxX.go(r.maxX, right ? Self.lead : Self.trail, t); minX.go(r.minX, right ? Self.trail : Self.lead, t)
        maxY.go(r.maxY, down ? Self.lead : Self.trail, t); minY.go(r.minY, down ? Self.trail : Self.lead, t)
    }

    /// The ring's frame at `t`: stretched along its travel no more than 8%, narrowed across it by half as much.
    func rect(at t: Date) -> CGRect? {
        guard started else { return nil }
        let x0 = minX.value(t), x1 = maxX.value(t), y0 = minY.value(t), y1 = maxY.value(t)
        let cap = 1 + Scale.lensStretch
        let w = min(max(x1 - x0, size.width / cap), size.width * cap), h = min(max(y1 - y0, size.height / cap), size.height * cap)
        let sx = w / max(size.width, 1) - 1, sy = h / max(size.height, 1) - 1
        let width = w * (1 - max(sy, 0) / 2), height = h * (1 - max(sx, 0) / 2)
        return CGRect(x: (x0 + x1) / 2 - width / 2, y: (y0 + y1) / 2 - height / 2, width: width, height: height)
    }
}
