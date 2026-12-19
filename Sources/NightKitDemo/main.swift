// SPDX-License-Identifier: MIT
import AppKit
import NightKit
import SwiftUI

// `swift run NightKitDemo`: every NightKit component, live, in light and dark side by side. Drag the choice track's
// thumb, flip the switch, open the menu: this is how they feel in an app.

struct Demo: App {
    var body: some Scene {
        WindowGroup("NightKit") {
            ScrollView { Gallery() }
                .frame(minWidth: 900, minHeight: 640)
                .toolbar { Button("Settings…") { SettingsWindow.show(title: "Settings") { MySettings() } }.quietButton() }
        }
    }
}

NSApplication.shared.setActivationPolicy(.regular)  // a window and a Dock icon, though it's run from a terminal
NSApplication.shared.activate()
Demo.main()
