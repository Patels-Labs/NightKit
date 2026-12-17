import AppKit
import SwiftUI

/// An app's Settings: one fixed-size sheet of glass, owned by AppKit rather than a SwiftUI scene (a scene's window
/// sized itself past its content, showing a second frame below the glass). A full-height sidebar of coloured tiles on
/// the clear glass, the page beside it on frostier glass, the traffic lights set into the sidebar's head.
///
///     SettingsWindow.show(title: "Loom Settings") { MySettings() }
@MainActor public enum SettingsWindow {
    public static let size = CGSize(width: 780, height: 580)
    private static var window: NSWindow?

    /// Opens it (once; later calls bring it front). `content` is usually a `SettingsLayout`.
    public static func show<Content: View>(title: String, size: CGSize = size, @ViewBuilder content: () -> Content) {
        if window == nil {
            let w = NSWindow(contentRect: CGRect(origin: .zero, size: size), styleMask: [.titled, .closable, .miniaturizable, .fullSizeContentView],
                             backing: .buffered, defer: false)
            w.titlebarAppearsTransparent = true
            w.titleVisibility = .hidden
            w.title = title
            w.identifier = NSUserInterfaceItemIdentifier("settings")
            w.isReleasedWhenClosed = false
            w.isMovableByWindowBackground = true
            w.isOpaque = false
            w.backgroundColor = .clear
            let glass = NSGlassEffectView(frame: CGRect(origin: .zero, size: size))
            glass.tintColor = WindowTint.color  // frosted enough to read over anything, or more as the user chose
            tintWatch = NotificationCenter.default.addObserver(forName: UserDefaults.didChangeNotification, object: nil, queue: .main) { [weak glass] _ in
                MainActor.assumeIsolated {
                    guard WindowTint.chosen != tinted else { return }  // only a change of the setting acts
                    tinted = WindowTint.chosen
                    glass?.tintColor = WindowTint.color
                }
            }
            let host = NSHostingView(rootView: content().frame(width: size.width, height: size.height).ignoresSafeArea())
            host.sizingOptions = []
            host.frame = glass.bounds
            host.autoresizingMask = [.width, .height]
            glass.contentView = host
            w.contentView = glass
            TrafficLights.follow(w)
            w.center()
            window = w
        }
        NSApp.activate()
        opened += 1
        window?.makeKeyAndOrderFront(nil)
        if let window { TrafficLights.place(window) }
    }

    private static var tintWatch: NSObjectProtocol?
    private static var tinted = WindowTint.chosen

    public static var isOpen: Bool { window?.isVisible == true }
    /// Counts opens: pages are built once, so ones showing live state (a login item, what's installed) re-read it
    /// on `.onReceive(SettingsWindow.reopened)`.
    private static var opened = 0 { didSet { NotificationCenter.default.post(name: reopenedName, object: nil) } }
    private static let reopenedName = Notification.Name("LoomKit.SettingsWindow.reopened")
    public static var reopened: NotificationCenter.Publisher { NotificationCenter.default.publisher(for: reopenedName) }
}

/// A page of Settings: its name, an SF Symbol and the tile colour behind it (as System Settings colours them).
public protocol SettingsPage: Hashable, CaseIterable, Sendable where AllCases: RandomAccessCollection {
    var title: String { get }
    var symbol: String { get }
    var tile: Color { get }
}

/// The sidebar and the page in front. Every page is built once and kept: switching fades one out and the next in,
/// rising a few points, so a click lands at once however fast pages are flipped.
public struct SettingsLayout<Page: SettingsPage, Detail: View>: View {
    @Binding var selection: Page
    let detail: (Page) -> Detail
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public static var sidebarWidth: CGFloat { 200 }
    static var rowHeight: CGFloat { 32 }
    /// The sidebar's rows start under the traffic lights.
    static var top: CGFloat { 46 }

    public init(selection: Binding<Page>, @ViewBuilder detail: @escaping (Page) -> Detail) {
        _selection = selection
        self.detail = detail
    }

    public var body: some View {
        HStack(spacing: 0) {
            sidebar.frame(width: Self.sidebarWidth)
            ZStack(alignment: .top) {
                ForEach(Array(Page.allCases), id: \.self) { p in
                    let on = p == selection
                    ScrollView {
                        detail(p)
                            .padding(EdgeInsets(top: 8, leading: Space.s20, bottom: Space.s20, trailing: Space.s20))
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .scrollIndicators(.automatic)
                    .opacity(on ? 1 : 0)
                    .offset(y: on || reduceMotion ? 0 : 8)
                    .allowsHitTesting(on)
                    .disabled(!on)  // out of the key-view loop too
                    .accessibilityHidden(!on)
                    // The old page goes almost at once; the new one eases in.
                    .animation(on ? .easeOut(duration: 0.18) : .easeOut(duration: 0.06), value: on)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .background(Self.pageFill)
        }
        .loomText(.body)
        .ignoresSafeArea()
    }

    private var sidebar: some View {
        let pages = Array(Page.allCases)
        return ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 9, style: .continuous)
                .fill(Color.primary.opacity(0.1))
                .frame(height: Self.rowHeight)
                .offset(y: CGFloat(pages.firstIndex(of: selection) ?? 0) * Self.rowHeight)
                .animation(Self.glide, value: selection)
            VStack(spacing: 0) {
                ForEach(pages, id: \.self) { p in
                    row(p)
                        // On mouse down, as native sidebars do, rather than once the click ends.
                        .gesture(DragGesture(minimumDistance: 0).onChanged { _ in select(p) })
                        .accessibilityElement(children: .combine)
                        .accessibilityAddTraits(selection == p ? [.isButton, .isSelected] : .isButton)
                        .accessibilityAction { select(p) }
                }
            }
        }
        .padding(.horizontal, Space.s8)
        .padding(.top, Self.top)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }

    private func row(_ p: Page) -> some View {
        HStack(spacing: 9) {
            Image(systemName: p.symbol)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 22, height: 22)
                .background(RoundedRectangle(cornerRadius: 6, style: .continuous).fill(p.tile.gradient))
            // Bold follows the highlight as it travels (a row it passes brightens for a moment), not the selection,
            // which changes at once: otherwise both rows swap weight before the highlight has moved.
            RowLabel(title: p.title, index: Double(Array(Page.allCases).firstIndex(of: p) ?? 0),
                     highlight: Double(Array(Page.allCases).firstIndex(of: selection) ?? 0))
                .animation(Self.glide, value: selection)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 7)
        .frame(height: Self.rowHeight)
        .contentShape(Rectangle())
    }

    private func select(_ p: Page) {
        guard p != selection else { return }
        selection = p  // the highlight and the labels glide on their own (`glide`), whatever changed the page
    }

    /// Quick: the highlight has to keep up with fast clicking.
    private static var glide: Animation { Motion.reduced ? .easeOut(duration: 0.15) : .spring(duration: 0.22, bounce: 0) }

    /// The page's own surface over the window's glass (light 246/246/248, dark 30/30/34, both at 45%).
    static var pageFill: Color {
        Color(nsColor: NSColor(name: nil) { a in
            a.bestMatch(from: [.darkAqua, .vibrantDark]) != nil
                ? NSColor(srgbRed: 30 / 255, green: 30 / 255, blue: 34 / 255, alpha: 0.45)
                : NSColor(srgbRed: 246 / 255, green: 246 / 255, blue: 248 / 255, alpha: 0.45)
        })
    }
}

/// A page's title, in the title-bar row level with the traffic lights. Put it first in a page.
public struct SettingsTitle<Leading: View>: View {
    let text: String
    let leading: Leading
    public init(_ text: String, @ViewBuilder leading: () -> Leading = { EmptyView() }) {
        self.text = text
        self.leading = leading()
    }
    public var body: some View {
        HStack(spacing: Space.s4) {
            leading
            Text(text).font(.system(size: 15, weight: .semibold))
        }
        .frame(height: 28)
        .padding(.bottom, 10)
    }
}

/// A titled group of rows on one faint card (space between rows, never lines), with an optional note under it.
public struct SettingsGroup<Content: View>: View {
    let title: String
    let foot: String
    let content: Content

    public init(title: String = "", foot: String = "", @ViewBuilder content: () -> Content) {
        self.title = title
        self.foot = foot
        self.content = content()
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if !title.isEmpty { Text(title).loomText(.headline).padding(.horizontal, Space.s12) }
            VStack(spacing: 0) { content }
                .padding(.vertical, Space.s4)
                .background(Color.primary.opacity(0.05), in: RoundedRectangle(cornerRadius: Radius.md, style: .continuous))
            if !foot.isEmpty {
                Text(foot).loomText(.footnote).lineSpacing(3).fixedSize(horizontal: false, vertical: true).padding(.horizontal, Space.s12)
            }
        }
    }
}

/// One setting: what it is (and a line on it), then its control.
public struct SettingsRow<Control: View>: View {
    let label: String
    let detail: String
    let control: Control

    public init(label: String, detail: String = "", @ViewBuilder control: () -> Control) {
        self.label = label
        self.detail = detail
        self.control = control()
    }

    public var body: some View {
        HStack(spacing: Space.s12) {
            VStack(alignment: .leading, spacing: 1) {
                Text(label)
                if !detail.isEmpty { Text(detail).font(.system(size: 11)).foregroundStyle(.secondary).lineLimit(1).truncationMode(.middle) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            control
        }
        .padding(.horizontal, Space.s12)
        .frame(minHeight: detail.isEmpty ? 34 : 42)
        .accessibilityElement(children: .combine)
    }
}

/// A sidebar row's name, semibold as the highlight covers it: interpolated every frame of the highlight's move.
private struct RowLabel: View, @MainActor Animatable {
    let title: String
    let index: Double
    var highlight: Double
    var animatableData: Double {
        get { highlight }
        set { highlight = newValue }
    }

    var body: some View {
        // How much of this row the highlight covers, eased twice so it's one weight or the other except for a moment
        // (the two weights cross-fading mid-way read as a double image if it lingers).
        let c = Self.ease(Self.ease(max(0, 1 - abs(highlight - index))))
        ZStack(alignment: .leading) {
            Text(title).font(.system(size: 13, weight: .regular)).opacity(1 - c)
            Text(title).font(.system(size: 13, weight: .semibold)).opacity(c)
        }
    }

    private static func ease(_ x: Double) -> Double { x * x * (3 - 2 * x) }
}
