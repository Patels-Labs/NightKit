# NightKit

**Glass & Motion for macOS 26.** Tokens and SwiftUI components for Mac apps that feel native and crafted down to the motion: Liquid Glass surfaces, iOS 26's segmented control and switch (press, drag the glass lens, let go), menu pickers, Settings windows, tabs and more. It's the design system [Nightkite](https://github.com/Patels-Labs/nightkite) is built from.

<p align="center">
  <img src="Docs/gallery-light.png" width="420" alt="NightKit's components in light mode">
  <img src="Docs/gallery-dark.png" width="420" alt="NightKit's components in dark mode">
</p>

- **Nothing to set up.** Import it and use the views as you would SwiftUI's. There are no resources to copy, no app delegate hooks and no configuration.
- **Follows the system.** Colours resolve for light and dark when drawn, every animation honours Reduce Motion, and VoiceOver sees native controls.
- **Native where macOS has the control.** Buttons are the system's Liquid Glass ones. The switch and the segmented control copy iOS 26's, because macOS has no equivalent.

## Install

**Xcode:** File › Add Package Dependencies…, enter `https://github.com/Patels-Labs/NightKit`, then add the **NightKit** library to your app target.

**Package.swift:**

<!-- x-release-please-start-version -->
```swift
dependencies: [
    .package(url: "https://github.com/Patels-Labs/NightKit", from: "0.4.0"),
],
targets: [
    .target(name: "MyApp", dependencies: [.product(name: "NightKit", package: "NightKit")]),
]
```
<!-- x-release-please-end -->

Requires **macOS 26** and **Swift 6**.

## Quick start: a Settings window

```swift
import NightKit
import SwiftUI

enum Page: String, SettingsPage {
    case general = "General", about = "About"
    var title: String { rawValue }
    var symbol: String { self == .general ? "gearshape" : "info.circle" }
    var tile: Color { self == .general ? .gray : .indigo }
}

struct MySettings: View {
    @State private var page = Page.general
    @AppStorage("theme") private var theme = "auto"
    @AppStorage("sounds") private var sounds = true
    @AppStorage("keep") private var keep = "30"

    var body: some View {
        SettingsLayout(selection: $page) { page in
            switch page {
            case .general:
                SettingsGroup(title: "Appearance") {
                    SettingsRow(label: "Theme") {
                        ChoiceTrack("Theme", options: [.init(id: "light", name: "Light"), .init(id: "dark", name: "Dark"), .init(id: "auto", name: "Auto")],
                                    chosen: theme) { theme = $0 }
                    }
                    SettingsRow(label: "Accent colour") { AccentPicker() }
                }
                SettingsGroup(title: "Behaviour", foot: "Kept on this Mac only.") {
                    SettingsRow(label: "Sounds", detail: "A chime when a task finishes") { NightSwitch("Sounds", isOn: $sounds) }
                    SettingsRow(label: "Keep history") {
                        MenuPicker("Keep history", options: [.init(id: "7", name: "7 days"), .init(id: "30", name: "30 days"), .init(id: "0", name: "Forever")],
                                   chosen: keep) { keep = $0 }
                    }
                }
            case .about:
                SettingsGroup(title: "About") {
                    SettingsRow(label: "Version") { Text("1.0").foregroundStyle(.secondary) }
                }
            }
        }
    }
}

// From a menu item, a button or ⌘, (it's main-actor, as UI is):
SettingsWindow.show(title: "Settings") { MySettings() }
```

That's the whole thing: a glass window with a sidebar of pages, the highlight gliding between them, and native-feeling controls. The same code is compiled in [`Sources/NightKitDemo/QuickStart.swift`](Sources/NightKitDemo/QuickStart.swift), so it can't drift.

## See every component

```bash
swift run NightKitDemo
```

This opens a window with every component live, in light and dark side by side. Drag the segmented control's thumb, flip a switch, open a menu. `Gallery()` is the same view, if you want it in your own app's debug menu.

## Components

### Choosing

```swift
// iOS 26's segmented control: press the thumb, drag the glass lens, let go. `fill: true` shares a popover's width.
ChoiceTrack("Theme", options: [.init(id: "light", name: "Light"), .init(id: "dark", name: "Dark")], chosen: theme) { theme = $0 }

// iOS 26's switch: the knob becomes a draggable lens.
NightSwitch("Sounds", isOn: $sounds)

// A chip that opens a popover of choices: groups, disabled options, details, and an action under them.
MenuPicker("Agent", options: [
    .init(id: "claude", name: "Claude Code", detail: "Chat or terminal"),
    .init(id: "shell", name: "Terminal", group: 1),
], chosen: agent, action: (label: "Add an Agent…", run: { /* … */ })) { agent = $0 }

// The accent family, picked from the Mac's own hues. Every NightKit control follows it.
AccentPicker()
```

For a popover of your own, build it from `MenuChip`, `ChoiceCard` and `ChoiceRow`, the parts `MenuPicker` uses.

### Buttons and fields

```swift
Button("Cancel") { }.quietButton()                 // a capsule, 28 pt (24 with small: true)
Button("Start") { }.prominentButton()              // in the accent: one per group
Button("Delete") { }.destructiveButton()           // a red label, for deleting or removing
IconButton("plus", help: "Attach") { }             // a glyph with a hover fill; `filled: true` for a back button
CopyButton(text: { code }, copied: $copied)        // turns into a check and glints when it copies
Button { send() } label: { Image(systemName: "arrow.up") }.buttonStyle(CircleButtonStyle())
TextField("Search", text: $query).quietField()     // a quiet capsule, or `multiline: true` for a box
```

The first three come in three designs: `.glass` (Liquid Glass, the default), `.quiet` (flat fills) and `.bare` (no fill until hover). They're the same size, so switching never moves your layout.

```swift
ButtonDesign.standard = .quiet                     // the whole app, once at launch; change it and every window follows
HStack { /* … */ }.buttonDesign(.bare)             // one section
Button("Skip") { }.quietButton().buttonDesign(.glass)  // one button
```

There's also `HoverButtonStyle` (rows and links), `RowButtonStyle` (a row that can be selected) and `GlyphButtonStyle`.

### Structure

```swift
SettingsWindow.show(title: "Settings") { … }       // one glass Settings window, reused
SettingsLayout(selection: $page) { page in … }     // sidebar + pages (`SettingsPage`)
SettingsGroup(title: "Startup", foot: "…") { … }   // a card of rows with a heading and a footnote
SettingsRow(label: "Open at login", detail: "…") { NightSwitch("Open at login", isOn: $login) }
NavRow(label: "Acknowledgements") { showAcknowledgements() }

TileGroup("Recent") { ForEach(recent) { … } }      // a headline over rows on a tile
FoldHeader("Thought for 4s", open: open) { open.toggle() }

@State var tab: Int? = 0
let tabs = [CapsuleTab(id: 0, symbol: "sparkle", title: "Fix tests"),
            CapsuleTab(id: 1, symbol: "terminal", title: "Shell", note: "needs you")]
CapsuleTabs(tabs, selection: $tab, onClose: { close($0) })   // a glass tab strip; the selection glides
```

### Pieces

```swift
Keycap("⌘"); KeycapRow(["⇧", "⌘", "K"])
ShortcutRecorder(caps: caps, record: { event in … }, clear: { … })
Meter(0.62)                                         // a thin usage bar
ProgressRing(0.8)                                   // a small ring, in the accent past `alertAt`
TagChip("notes.md", symbol: "doc") { remove() }
InlineError("Couldn't reach the server.") { retry() }
CodeBlock(code: source, language: "swift")         // pass `text:` to show your own highlighting
WrittenText("Welcome", shown: shown)                // letters write themselves in
```

### Surfaces and motion

```swift
content.glassSurface(radius: Radius.lg)            // Liquid Glass, with an Increase Contrast border
content.cardSurface()                               // a card on glass
content.tileSurface()                               // a tile on a solid page (`Surface.content`)

Button("Save") { saved += 1 }.glint(trigger: saved) // one light sweep when something commits
row.hoverFill()                                     // 6% fill on hover, 0.97 when pressed
part.arrive(2)                                      // a screen's parts arrive in reading order

withAnimation(Motion.glide.animation) { … }         // the motion table; Reduce Motion aware
layer.add(Motion.hop.caSpring(keyPath: "position"), forKey: nil)
```

`WindowGlass` makes a whole window one sheet of glass, as Settings does. Its tint is `WindowTint`: Glass, Frosted or Solid.

### Tokens

| Token | What it is |
| --- | --- |
| `Space` | 4, 8, 12, 16, 20, 24: `Space.s12` |
| `Height` | Control heights 24, 28, 36, 44: `Height.h28` |
| `Radius` | xs 6, sm 8, md 12, lg 18 (for a capsule, use SwiftUI's `Capsule()`) |
| `NightFont` | `.title`, `.headline`, `.body`, `.footnote`, `.mono`: `Text("…").nightText(.body)` |
| `Motion` | snap, follow, quick, hop, glide, smooth, bouncy, push: springs as `.animation` and `.caSpring()` |
| `Ink` | The accent, resolved when drawn: `.ink`, `.light` (glyphs on dark glass), `.paper` (a faint tint) |
| `Surface` | `.content` (the page under work) and `.tile` (a card on it) |
| `Syntax` | Code colours for keyword, type, function, string, comment |
| `Diff` | Added and removed, as text and as a fill |

## What it stores

NightKit uses two keys in `UserDefaults.standard`, so every NightKit control in your app agrees on them:

- `accentColor`: written by `AccentPicker`. Until one is picked, the accent follows the Mac's own (it reads the system's `AppleAccentColor`).
- `windowTint`: read by `WindowGlass`, for how much the desktop shows through (`WindowTint`'s raw values). NightKit has no picker for it; set it from your own Settings, for example with a `ChoiceTrack` bound to `@AppStorage(WindowTint.key)`.

NightKit writes nothing else, and makes no network calls.

## Documentation

Every public type has doc comments, so Xcode's Quick Help shows them. Product › Build Documentation opens the full reference, with a Getting Started article.

## Develop

```bash
swift build && swift test
swift run NightKitDemo            # every component, live
swift run GalleryRender          # rewrites Docs/gallery-{light,dark}.png
```

Changes are listed in [CHANGELOG.md](CHANGELOG.md).

## License

MIT. See [LICENSE](LICENSE).
