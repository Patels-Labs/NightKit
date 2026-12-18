// SPDX-License-Identifier: MIT
import AppKit
import SwiftUI

/// Close, minimise and zoom, set in from the window's corner as macOS 26/27 sidebar windows place them,
/// rather than hugging the edge where a hidden title bar leaves them.
@MainActor
public enum TrafficLights {
    /// The first button's left edge, and the buttons' centre line, from the window's top-left.
    public static let inset = CGPoint(x: 18, y: 22)

    public static func place(_ window: NSWindow, inset: CGPoint = inset) {
        guard let close = window.standardWindowButton(.closeButton), let bar = close.superview else { return }
        let spacing = (window.standardWindowButton(.miniaturizeButton)?.frame.minX ?? close.frame.maxX + 6) - close.frame.minX
        for (i, kind) in [NSWindow.ButtonType.closeButton, .miniaturizeButton, .zoomButton].enumerated() {
            guard let b = window.standardWindowButton(kind) else { continue }
            // The bar is flipped or not depending on the window's style; measure from its top either way.
            let fromTop = inset.y - b.frame.height / 2
            let y = bar.isFlipped ? fromTop : bar.bounds.height - fromTop - b.frame.height
            b.setFrameOrigin(CGPoint(x: inset.x + CGFloat(i) * max(spacing, 20), y: y))
        }
    }

    /// Keeps them placed: AppKit puts them back on every key change, resize and full-screen exit.
    @MainActor public static func follow(_ window: NSWindow, inset: CGPoint = inset) {
        let names: [Notification.Name] = [NSWindow.didBecomeKeyNotification, NSWindow.didResignKeyNotification,
                                          NSWindow.didResizeNotification, NSWindow.didExitFullScreenNotification,
                                          NSWindow.didEndLiveResizeNotification]
        for name in names {
            NotificationCenter.default.addObserver(forName: name, object: window, queue: .main) { [weak window] _ in
                MainActor.assumeIsolated { if let window { place(window, inset: inset) } }
            }
        }
        place(window, inset: inset)
    }
}

/// Put behind a SwiftUI window's content to set its traffic lights in (`TrafficLights`).
public struct TrafficLightInset: NSViewRepresentable {
    public init() {}
    public func makeNSView(context: Context) -> NSView { Watcher() }
    public func updateNSView(_ view: NSView, context: Context) {}

    private final class Watcher: NSView {
        private weak var followed: NSWindow?
        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            guard let window, window !== followed else { return }
            followed = window
            TrafficLights.follow(window)
            // SwiftUI lays the title bar out after this; place them again once it has.
            DispatchQueue.main.async { TrafficLights.place(window) }
        }
    }
}
