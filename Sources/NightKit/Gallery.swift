// SPDX-License-Identifier: MIT
import SwiftUI

/// Every token and primitive, light and dark side by side. For visual review.
public struct Gallery: View {
    public init() {}
    public var body: some View {
        HStack(spacing: 0) {
            GalleryPage(scheme: .light)
            GalleryPage(scheme: .dark)
        }
    }
}

/// One colour scheme of the gallery (also rendered alone to Docs/gallery-*.png).
public struct GalleryPage: View {
    let scheme: ColorScheme
    @Namespace private var lensNS
    @State private var selected = 1
    @State private var glintCount = 0
    @State private var tab: Int? = 0
    @State private var theme = "dark"
    @State private var on = true
    @State private var copied = false

    public init(scheme: ColorScheme) { self.scheme = scheme }

    public var body: some View {
        VStack(alignment: .leading, spacing: Space.s20) {
            Text(scheme == .dark ? "Dark" : "Light").nightText(.title)
            group("Space") { HStack(alignment: .bottom, spacing: Space.s12) { ForEach(Space.all, id: \.self) { bar($0, label: "\(Int($0))") } } }
            group("Height") { HStack(alignment: .bottom, spacing: Space.s12) { ForEach([Height.h24, Height.h28, Height.h36, Height.h44], id: \.self) { bar($0, label: "\(Int($0))", wide: true) } } }
            group("Radius") {
                HStack(spacing: Space.s12) {
                    ForEach([("xs", Radius.xs), ("sm", Radius.sm), ("md", Radius.md), ("lg", Radius.lg)], id: \.0) { n, r in
                        VStack(spacing: Space.s4) {
                            RoundedRectangle(cornerRadius: r, style: .continuous).fill(Ink.ink.color.opacity(0.35)).frame(width: 44, height: 44)
                            Text("\(n) \(Int(r))").nightText(.footnote)
                        }
                    }
                    VStack(spacing: Space.s4) { Capsule().fill(Ink.ink.color.opacity(0.35)).frame(width: 44, height: 28); Text("capsule").nightText(.footnote) }
                }
            }
            group("Type") {
                VStack(alignment: .leading, spacing: Space.s4) {
                    Text("Title 20 semibold").nightText(.title)
                    Text("Headline 12 semibold").nightText(.headline)
                    Text("Body 13 regular").nightText(.body)
                    Text("Footnote 11 regular").nightText(.footnote)
                    Text("Mono 1234567890 0.35 s").nightText(.mono)
                }
            }
            group("Ink") {
                HStack(spacing: Space.s8) {
                    ForEach(Ink.allCases, id: \.self) { i in
                        VStack(spacing: Space.s4) {
                            RoundedRectangle(cornerRadius: Radius.sm, style: .continuous).fill(i.color).frame(width: 56, height: Height.h36)
                            Text(String(describing: i)).nightText(.footnote)
                        }
                    }
                }
            }
            group("Motion") {
                VStack(alignment: .leading, spacing: 2) {
                    ForEach(Motion.allCases, id: \.self) { m in
                        Text("\(String(describing: m))  (\(m.spec.duration.formatted()), \(m.spec.bounce.formatted()))").nightText(.mono)
                    }
                    Text("glint  600 ms, 105°, 55% white").nightText(.mono)
                    Text("press 0.97 · appear 0.94").nightText(.mono)
                }
            }
            group("Keycap") { HStack(spacing: Space.s4) { Keycap("⌘"); Keycap("⇧"); Keycap("4") } }
            group("Meter") { VStack(spacing: Space.s8) { Meter(0.02); Meter(0.62); Meter(1) }.frame(width: 200) }
            group("Syntax") {
                HStack(spacing: Space.s8) {
                    ForEach(Syntax.allCases, id: \.self) { Text(String(describing: $0)).foregroundStyle(Color(nsColor: $0.color)) }
                }
                .font(.system(size: 12, design: .monospaced))
            }
            group("Buttons") {
                VStack(alignment: .leading, spacing: Space.s8) {
                    ForEach(ButtonDesign.allCases, id: \.self) { design in
                        HStack(spacing: Space.s8) {
                            Text(design.rawValue.capitalized).nightText(.footnote).frame(width: 36, alignment: .leading)
                            Button("Done") { glintCount += 1 }.prominentButton().glint(trigger: glintCount)
                            Button("Cancel") {}.quietButton()
                            Button("Delete") {}.destructiveButton()
                            Button("Small") {}.quietButton(small: true)
                            Button("Off") {}.quietButton(small: true).disabled(true)
                        }
                        .buttonDesign(design)
                    }
                }
            }
            group("Hover fill (shown on)") {
                Text("Row").nightText(.body).padding(Space.s8).background(Color(nsColor: .labelColor).opacity(0.06), in: RoundedRectangle(cornerRadius: Radius.sm, style: .continuous)).hoverFill()
            }
            group("Card surface") {
                VStack(alignment: .leading, spacing: Space.s8) {
                    Text("Row one").nightText(.body)
                    Text("Row two").nightText(.body)
                }.padding(Space.s12).frame(maxWidth: .infinity, alignment: .leading).cardSurface()
            }
            group("Glass + Lens") {
                ZStack {
                    LinearGradient(colors: [.orange, .pink, .purple, .blue], startPoint: .topLeading, endPoint: .bottomTrailing)
                        .clipShape(RoundedRectangle(cornerRadius: Radius.md, style: .continuous))
                    HStack(spacing: Space.s4) {
                        ForEach(0..<3, id: \.self) { i in
                            ZStack {
                                if selected == i { TrackLens(radius: Radius.sm).matchedGeometryEffect(id: "lens", in: lensNS) }
                                Image(systemName: ["pencil", "rectangle", "textformat"][i])
                                    .foregroundStyle(selected == i ? Ink.ink.color : Color.primary)
                            }
                            .frame(width: Height.h36, height: Height.h36)
                            .contentShape(Rectangle())
                            .onTapGesture { withAnimation(Motion.glide.animation) { selected = i } }
                        }
                    }
                    .padding(Space.s4).glassSurface(radius: Radius.lg)
                }.frame(height: 72)
            }
            group("Choice track (drag the thumb)") {
                ChoiceTrack("Theme", options: [.init(id: "light", name: "Light"), .init(id: "dark", name: "Dark"), .init(id: "auto", name: "Auto")],
                            chosen: theme) { theme = $0 }
            }
            group("Switch, icon buttons, copy") {
                HStack(spacing: Space.s12) {
                    NightSwitch("Example", isOn: $on)
                    IconButton("plus", help: "Add") {}
                    IconButton("chevron.left", help: "Back", filled: true) {}
                    CopyButton(text: { "copied" }, copied: $copied)
                    ProgressRing(0.62)
                }
            }
            group("Menu picker, tag") {
                HStack(spacing: Space.s12) {
                    MenuPicker("Archive after", options: [.init(id: "7", name: "7 days"), .init(id: "30", name: "30 days")], chosen: "7") { _ in }
                    TagChip("notes.md", symbol: "doc") {}
                }
            }
            group("Tile group, inline error") {
                VStack(alignment: .leading, spacing: Space.s12) {
                    TileGroup("Recent") {
                        Text("Nightkite").nightText(.body).padding(.horizontal, Space.s12).frame(maxWidth: .infinity, alignment: .leading).frame(height: 34)
                        Text("Glint").nightText(.body).padding(.horizontal, Space.s12).frame(maxWidth: .infinity, alignment: .leading).frame(height: 34)
                    }
                    InlineError("Couldn't reach the server.") {}
                }
            }
            group("Code block") {
                CodeBlock(code: "let x = 42", language: "swift")
            }
            group("Capsule tabs + glyph buttons") {
                HStack(spacing: Space.s8) {
                    CapsuleTabs([CapsuleTab(id: -1, symbol: "square.grid.2x2", title: "", closable: false, accessibilityLabel: "All agents"),
                                 CapsuleTab(id: 0, symbol: "sparkle", title: "Fix flaky tests"),
                                 CapsuleTab(id: 1, symbol: "terminal", title: "Shell", note: "needs you")],
                                selection: $tab, onClose: { _ in })
                    Button {} label: { Image(systemName: "magnifyingglass") }.buttonStyle(GlyphButtonStyle(width: Height.h36))
                }
                .padding(Space.s8)
                .background(Surface.content, in: RoundedRectangle(cornerRadius: Radius.md, style: .continuous))
            }
        }
        .padding(Space.s24)
        .frame(width: 440, alignment: .topLeading)
        .background(scheme == .dark ? Color(white: 0.12) : Color(white: 0.96))
        .environment(\.colorScheme, scheme)
    }

    private func group<C: View>(_ title: String, @ViewBuilder _ content: () -> C) -> some View {
        VStack(alignment: .leading, spacing: 6) { Text(title).nightText(.headline); content() }
    }

    private func bar(_ v: CGFloat, label: String, wide: Bool = false) -> some View {
        VStack(spacing: Space.s4) {
            RoundedRectangle(cornerRadius: 2).fill(Ink.ink.color).frame(width: wide ? 28 : v, height: wide ? v : Space.s8)
            Text(label).nightText(.footnote)
        }
    }
}
