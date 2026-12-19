// SPDX-License-Identifier: MIT
import AppKit
import NightKit
import ScreenCaptureKit
import SwiftUI

// Usage: swift run GalleryRender [outputDir]   (default: ./Docs)
// Shows each page in a real window and captures it, so Liquid Glass and scroll views draw as they do in an app
// (an offscreen ImageRenderer leaves both blank). Capturing your own windows needs no Screen Recording permission.
@MainActor func render() async {
    let dir = URL(fileURLWithPath: CommandLine.arguments.dropFirst().first ?? "Docs")
    try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
    for (name, scheme) in [("light", ColorScheme.light), ("dark", .dark)] {
        let host = NSHostingView(rootView: GalleryPage(scheme: scheme))
        let size = host.fittingSize
        let window = KeyWindow(contentRect: NSRect(origin: NSPoint(x: 80, y: 80), size: size), styleMask: [.borderless], backing: .buffered, defer: false)
        window.appearance = NSAppearance(named: scheme == .dark ? .darkAqua : .aqua)
        window.contentView = host
        NSApp.activate()
        window.makeKeyAndOrderFront(nil)  // active, so controls draw as they do in use
        try? await Task.sleep(for: .seconds(1.5))  // let glass and fonts settle
        do {
            let content = try await SCShareableContent.currentProcess
            guard let sc = content.windows.first(where: { $0.windowID == CGWindowID(window.windowNumber) }) else { throw CocoaError(.fileNoSuchFile) }
            let config = SCStreamConfiguration()
            config.width = Int(sc.frame.width * window.backingScaleFactor)
            config.height = Int(sc.frame.height * window.backingScaleFactor)
            config.ignoreShadowsSingleWindow = true
            let image = try await SCScreenshotManager.captureImage(contentFilter: SCContentFilter(desktopIndependentWindow: sc), configuration: config)
            try NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:])?.write(to: dir.appending(path: "gallery-\(name).png"))
            print("wrote \(dir.path)/gallery-\(name).png")
        } catch {
            print("render failed: \(name): \(error)")
        }
        window.orderOut(nil)
    }
}

/// A borderless window that can still be the key window.
final class KeyWindow: NSWindow { override var canBecomeKey: Bool { true } }

NSApplication.shared.setActivationPolicy(.accessory)
Task { @MainActor in
    await render()
    exit(0)
}
NSApplication.shared.run()
