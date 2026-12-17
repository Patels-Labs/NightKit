# Getting Started

Add LoomKit, import it, and use its components in your views.

## Add the package

In Xcode: **File › Add Package Dependencies…**, enter `https://github.com/Patels-Labs/LoomKit`, and add the
`LoomKit` library to your app target. In a `Package.swift`:

```swift
.package(url: "https://github.com/Patels-Labs/LoomKit", from: "0.1.0")
```

and `.product(name: "LoomKit", package: "LoomKit")` in your target's dependencies. LoomKit needs macOS 26 and Swift 6.

## Use a component

```swift
import LoomKit
import SwiftUI

struct Preferences: View {
    @AppStorage("theme") private var theme = "auto"
    @AppStorage("sounds") private var sounds = true

    var body: some View {
        SettingsGroup(title: "Appearance") {
            SettingsRow(label: "Theme") {
                ChoiceTrack("Theme", options: [.init(id: "light", name: "Light"), .init(id: "dark", name: "Dark"), .init(id: "auto", name: "Auto")],
                            chosen: theme) { theme = $0 }
            }
            SettingsRow(label: "Sounds") { LoomSwitch("Sounds", isOn: $sounds) }
        }
    }
}
```

## See them all

Run `swift run LoomKitDemo` in the package to open every component live, in light and dark. ``Gallery`` is the same
view, if you want it in your own app's debug menu.

## What it keeps

Two keys in `UserDefaults.standard`, shared by every LoomKit control in your app:

- `accentColor`: written by ``AccentPicker`` (until one is picked, the Mac's own accent).
- `windowTint`: read by ``WindowGlass`` (``WindowTint``'s raw values). LoomKit has no picker for it: set it from your own Settings.
