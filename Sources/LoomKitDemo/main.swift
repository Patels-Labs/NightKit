// SPDX-License-Identifier: MIT
import AppKit
import LoomKit
import SwiftUI

// `swift run LoomKitDemo`: every LoomKit component, live, in light and dark side by side. Drag the choice track's
// thumb, flip the switch, open the menu: this is how they feel in an app.

struct Demo: App {
    var body: some Scene {
        WindowGroup("LoomKit") {
            ScrollView { Gallery() }
                .frame(minWidth: 900, minHeight: 640)
                .toolbar { Button("Settings…") { SettingsWindow.show(title: "Settings") { MySettings() } }.quietButton() }
        }
    }
}

NSApplication.shared.setActivationPolicy(.regular)  // a window and a Dock icon, though it's run from a terminal
NSApplication.shared.activate()
Demo.main()
