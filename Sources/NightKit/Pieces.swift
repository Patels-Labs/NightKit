// SPDX-License-Identifier: MIT
import AppKit
import SwiftUI

// Pieces Nightkite drew for itself that any screen can use: a progress ring, a group of rows on a tile, a staggered
// entrance, an inline error, a code block, text that writes itself in, the diff colours, and a window probe.

/// A small ring that fills to `fraction` (0…1), secondary until `alertAt`, then in the accent. 13 pt, 2 pt line.
public struct ProgressRing: View {
    let fraction: Double
    let alertAt: Double
    let size: CGFloat

    public init(_ fraction: Double, alertAt: Double = 0.8, size: CGFloat = 13) { (self.fraction, self.alertAt, self.size) = (fraction, alertAt, size) }

    public var body: some View {
        ZStack {
            Circle().stroke(Color.primary.opacity(0.1), lineWidth: 2)
            Circle().trim(from: 0, to: max(0.02, fraction))
                .stroke(fraction >= alertAt ? AnyShapeStyle(Ink.ink.color) : AnyShapeStyle(.secondary), style: StrokeStyle(lineWidth: 2, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
        .frame(width: size, height: size)
        .animation(Motion.smooth.animation, value: fraction)
    }
}

/// A headline over rows on a tile (`surface.tile`, radius 12, 4 pt above and below the rows).
public struct TileGroup<Content: View>: View {
    let title: String
    let content: Content

    public init(_ title: String, @ViewBuilder content: () -> Content) { (self.title, self.content) = (title, content()) }

    public var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).nightText(.headline).padding(.horizontal, Space.s12)
            VStack(spacing: 0) { content }
                .padding(.vertical, Space.s4)
                .background(Surface.tile, in: RoundedRectangle(cornerRadius: Radius.md, style: .continuous))
        }
    }
}

/// Fades up 8 pt as it appears, 20 ms after the one before (`order`, capped at 6); just fades with Reduce Motion.
struct Arrive: ViewModifier {
    let order: Int
    @State private var here = false

    func body(content: Content) -> some View {
        content
            .opacity(here ? 1 : 0)
            .offset(y: here || Motion.reduced ? 0 : 8)
            .onAppear {
                withAnimation(.easeOut(duration: 0.18).delay(Motion.reduced ? 0 : Double(min(order, 6)) * 0.02)) { here = true }
            }
    }
}

public extension View {
    /// See `Arrive`: a staggered entrance for the parts of a screen, in reading order.
    func arrive(_ order: Int) -> some View { modifier(Arrive(order: order)) }
}

/// Something that failed, said in a line, with Try Again when it can be.
public struct InlineError: View {
    let text: String
    let retry: (() -> Void)?

    public init(_ text: String, retry: (() -> Void)? = nil) { (self.text, self.retry) = (text, retry) }

    public var body: some View {
        HStack(spacing: Space.s8) {
            Image(systemName: "exclamationmark.triangle").font(.system(size: 13)).foregroundStyle(Diff.removed)
            Text(text).lineLimit(3).frame(maxWidth: .infinity, alignment: .leading)
            if let retry { Button("Try Again", action: retry).quietButton() }
        }
        .accessibilityElement(children: .contain)
    }
}

/// Code on a tile: its language and Copy above, the code below in mono, scrolling sideways rather than wrapping.
/// `text` is the code as shown (highlighted by the caller, or plain).
public struct CodeBlock: View {
    let code: String
    let text: AttributedString
    let language: String
    @State private var copied = false

    public init(code: String, text: AttributedString? = nil, language: String) {
        (self.code, self.text, self.language) = (code, text ?? AttributedString(code), language)
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: Space.s4) {
                Text(language.isEmpty ? "code" : language).nightText(.footnote)
                Spacer(minLength: 0)
                if copied { Text("Copied").font(NightFont.footnote.font).foregroundStyle(Ink.ink.color).transition(.opacity) }
                CopyButton(text: { code }, copied: $copied, help: "Copy code")
            }
            .padding(.leading, Space.s12)
            .padding(.trailing, Space.s4)
            .frame(height: 34)
            ScrollView(.horizontal, showsIndicators: false) {
                Text(text)
                    .font(.system(size: 12, design: .monospaced))
                    .lineSpacing(3)
                    .textSelection(.enabled)
                    .fixedSize(horizontal: true, vertical: false)
                    .padding(.horizontal, Space.s12)
                    .padding(.bottom, Space.s12)
            }
        }
        .tileSurface()
        .animation(Motion.quick.animation, value: copied)
    }
}

/// Added and removed, in text and as a fill (GitHub's greens and reds, light and dark).
public enum Diff {
    public static let added = dynamic(light: (0x1A, 0x7F, 0x37, 1), dark: (0x56, 0xD3, 0x64, 1))
    public static let removed = dynamic(light: (0xCF, 0x22, 0x2E, 1), dark: (0xFF, 0x7B, 0x72, 1))
    public static let addedFill = dynamic(light: (0x1A, 0x7F, 0x37, 0.1), dark: (0x56, 0xD3, 0x64, 0.12))
    public static let removedFill = dynamic(light: (0xCF, 0x22, 0x2E, 0.08), dark: (0xFF, 0x7B, 0x72, 0.12))

    private static func dynamic(light: (Int, Int, Int, Double), dark: (Int, Int, Int, Double)) -> Color {
        Color(nsColor: NSColor(name: nil) { a in
            let c = a.bestMatch(from: [.darkAqua, .vibrantDark]) != nil ? dark : light
            return NSColor(srgbRed: CGFloat(c.0) / 255, green: CGFloat(c.1) / 255, blue: CGFloat(c.2) / 255, alpha: c.3)
        })
    }
}

/// Finds the window a view is in (for an event monitor scoped to it): put it in a background; `box.window` fills in.
public struct HostWindow: NSViewRepresentable {
    public final class Box { public weak var window: NSWindow?; public init() {} }
    let box: Box
    public init(box: Box) { self.box = box }
    public func makeNSView(context: Context) -> NSView { Probe(box: box) }
    public func updateNSView(_ view: NSView, context: Context) {}

    private final class Probe: NSView {
        let box: Box
        init(box: Box) { self.box = box; super.init(frame: .zero) }
        required init?(coder: NSCoder) { fatalError() }
        override func viewDidMoveToWindow() { super.viewDidMoveToWindow(); box.window = window }
    }
}

/// Text that writes itself in: each letter rises, unblurs and turns upright on its own spring, 20 ms after the last.
public struct WrittenText: View {
    let text: String
    let shown: Bool
    public init(_ text: String, shown: Bool) {
        self.text = text
        self.shown = shown
    }

    /// Each letter starts 20 ms after the last and settles on its own spring.
    nonisolated static let stagger = 0.02
    nonisolated static let spring = Spring(duration: 0.6, bounce: 0.26)

    public var body: some View {
        if Motion.reduced {
            Text(text).opacity(shown ? 1 : 0).animation(Motion.quick.animation, value: shown)
        } else {
            let total = Double(text.count) * Self.stagger + Self.spring.settlingDuration
            Text(text)
                .textRenderer(Writing(elapsed: shown ? total : 0))
                .animation(.linear(duration: total), value: shown)
                .accessibilityLabel(text)
        }
    }

    private struct Writing: TextRenderer, Animatable {
        var elapsed: Double
        var animatableData: Double {
            get { elapsed }
            set { elapsed = newValue }
        }

        func draw(layout: Text.Layout, in ctx: inout GraphicsContext) {
            var i = 0
            for line in layout {
                for run in line {
                    for glyph in run {
                        let t = max(0, elapsed - Double(i) * WrittenText.stagger)
                        let v = WrittenText.spring.value(target: 1.0, time: t)
                        let rest = 1 - v
                        var g = ctx
                        let box = glyph.typographicBounds.rect
                        g.opacity = min(1, max(0, v))
                        g.addFilter(.blur(radius: max(0, 10 * rest)))
                        g.translateBy(x: 0, y: rest * box.height)
                        // A slight turn about the letter's foot, settling upright.
                        g.translateBy(x: box.minX, y: box.maxY)
                        g.rotate(by: .degrees(20 * rest))
                        g.translateBy(x: -box.minX, y: -box.maxY)
                        g.draw(glyph)
                        i += 1
                    }
                }
            }
        }
    }
}
