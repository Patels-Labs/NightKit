// SPDX-License-Identifier: MIT
import AppKit
import SwiftUI

/// How much of the desktop shows through the app's windows: the user's choice, kept in `UserDefaults` under `key`.
public enum WindowTint: String, CaseIterable, Sendable {
    case glass = "Glass", frosted = "Frosted", solid = "Solid"
    public static let key = "windowTint"

    /// How far the glass is tinted toward the window background: 40% (the design's sheet of glass), 72%, all of it.
    public var amount: CGFloat {
        switch self {
        case .glass: 0.4
        case .frosted: 0.72
        case .solid: 1
        }
    }

    public static var chosen: WindowTint { WindowTint(rawValue: UserDefaults.standard.string(forKey: key) ?? "") ?? .glass }

    /// The tint for a glass view now.
    public static var color: NSColor { NSColor.windowBackgroundColor.withAlphaComponent(chosen.amount) }
}

/// The whole window as one sheet of glass: put it behind a window's content. Makes its window non-opaque and
/// tints the glass toward the window background (`WindowTint`, 40% by default) so text reads over anything; it
/// follows the setting as it changes.
public struct WindowGlass: NSViewRepresentable {
    public init() {}
    public func makeNSView(context: Context) -> NSView { GlassView() }
    public func updateNSView(_ view: NSView, context: Context) {}

    private final class GlassView: NSGlassEffectView {
        nonisolated(unsafe) private var watch: NSObjectProtocol?

        override init(frame: NSRect) {
            super.init(frame: frame)
            tintColor = WindowTint.color
            watch = NotificationCenter.default.addObserver(forName: UserDefaults.didChangeNotification, object: nil, queue: .main) { [weak self] _ in
                MainActor.assumeIsolated { self?.retint() }
            }
        }
        required init?(coder: NSCoder) { fatalError() }
        deinit { if let watch { NotificationCenter.default.removeObserver(watch) } }

        private var shown = WindowTint.chosen

        private func retint() {
            guard WindowTint.chosen != shown else { return }  // every defaults write lands here; only a change acts
            shown = WindowTint.chosen
            tintColor = WindowTint.color
        }

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            guard let window else { return }
            window.isOpaque = false
            window.backgroundColor = .clear
        }
    }
}
