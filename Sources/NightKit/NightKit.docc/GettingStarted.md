# Getting Started

Add NightKit, import it, and use its components in your views.

## Add the package

In Xcode: **File › Add Package Dependencies…**, enter `https://github.com/Patels-Labs/NightKit`, and add the
`NightKit` library to your app target. In a `Package.swift`:

```swift
.package(url: "https://github.com/Patels-Labs/NightKit", from: "0.2.0")
```

and `.product(name: "NightKit", package: "NightKit")` in your target's dependencies. NightKit needs macOS 26 and Swift 6.

## Use a component

```swift
import NightKit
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
            SettingsRow(label: "Sounds") { NightSwitch("Sounds", isOn: $sounds) }
        }
    }
}
```

## See them all

Run `swift run NightKitDemo` in the package to open every component live, in light and dark. ``Gallery`` is the same
view, if you want it in your own app's debug menu.

## What it keeps

Two keys in `UserDefaults.standard`, shared by every NightKit control in your app:

- `accentColor`: written by ``AccentPicker`` (until one is picked, the Mac's own accent).
- `windowTint`: read by ``WindowGlass`` (``WindowTint``'s raw values). NightKit has no picker for it: set it from your own Settings.
