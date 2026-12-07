import AppKit
import LoomKit
import SwiftUI

// Usage: swift run GalleryRender [outputDir]   (default: ./Docs)
@MainActor func render() {
    let dir = URL(fileURLWithPath: CommandLine.arguments.dropFirst().first ?? "Docs")
    try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
    for (name, scheme) in [("light", ColorScheme.light), ("dark", .dark)] {
        let r = ImageRenderer(content: GalleryPage(scheme: scheme))
        r.scale = 2
        guard let cg = r.cgImage, let png = NSBitmapImageRep(cgImage: cg).representation(using: .png, properties: [:]) else {
            print("render failed: \(name)"); continue
        }
        try? png.write(to: dir.appending(path: "gallery-\(name).png"))
    }
}
MainActor.assumeIsolated { render() }
