import AppKit
import SwiftUI

/// The whole window as one sheet of glass: put it behind a window's content. Makes its window non-opaque and
/// tints the glass 40% toward the window background so text reads over anything.
public struct WindowGlass: NSViewRepresentable {
    public init() {}
    public func makeNSView(context: Context) -> NSView { GlassView() }
    public func updateNSView(_ view: NSView, context: Context) {}

    private final class GlassView: NSGlassEffectView {
        override init(frame: NSRect) {
            super.init(frame: frame)
            tintColor = NSColor.windowBackgroundColor.withAlphaComponent(0.4)
        }
        required init?(coder: NSCoder) { fatalError() }

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            guard let window else { return }
            window.isOpaque = false
            window.backgroundColor = .clear
        }
    }
}
