// SPDX-License-Identifier: MIT
import NightKit
import SwiftUI

// The README's quick start, compiled here so it can't drift: a Settings window with a sidebar of pages, groups of
// rows, a choice track, switches and a menu picker. Open it from the demo's "Settings…" button.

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

// Opening it: SettingsWindow.show(title: "Settings") { MySettings() }
