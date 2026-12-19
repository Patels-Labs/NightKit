// SPDX-License-Identifier: MIT
import AppKit
import QuartzCore
import SwiftUI

/// Motion tokens (§6): one (duration, bounce) spring each, for SwiftUI and Core Animation alike.
public enum Motion: CaseIterable, Sendable {
    case snap, follow, quick, hop, glide, smooth, bouncy, push

    public var spec: (duration: Double, bounce: Double) {
        switch self {
        case .snap:   (0.12, 0)
        case .follow: (0.22, 0)
        case .quick:  (0.25, 0)
        case .hop:    (0.26, 0.18)
        case .glide:  (0.35, 0.1)
        case .smooth: (0.35, 0.05)
        case .bouncy: (0.40, 0.2)
        case .push:   (0.45, 0.1)
        }
    }

    /// `motion.glint` duration (seconds) and angle (degrees), peak white opacity; Reduce Motion brightens for 0.2 s.
    public static let glintDuration = 0.6
    public static let glintAngle = 105.0
    public static let glintPeak = 0.55
    public static let glintReducedDuration = 0.2

    @MainActor public static var reduced: Bool { NSWorkspace.shared.accessibilityDisplayShouldReduceMotion }

    /// The spring; under Reduce Motion a `motion.quick`-length ease-out (a cross-fade in place, §9).
    @MainActor public var animation: Animation {
        Motion.reduced ? .easeOut(duration: Motion.quick.spec.duration) : .spring(duration: spec.duration, bounce: spec.bounce)
    }

    /// Core Animation spring for this token. Callers set `keyPath`, `fromValue`, `toValue`.
    public func caSpring(keyPath: String? = nil) -> CASpringAnimation {
        let a = CASpringAnimation(perceptualDuration: spec.duration, bounce: spec.bounce)
        a.keyPath = keyPath
        return a
    }
}
