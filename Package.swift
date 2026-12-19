// swift-tools-version: 6.2
// SPDX-License-Identifier: MIT
import PackageDescription

let package = Package(
    name: "NightKit",
    platforms: [.macOS(.v26)],
    products: [.library(name: "NightKit", targets: ["NightKit"])],
    targets: [
        .target(name: "NightKit"),
        // Renders Gallery to Docs/gallery-{light,dark}.png: `swift run GalleryRender`
        .executableTarget(name: "GalleryRender", dependencies: ["NightKit"]),
        // Every component, live, in a window: `swift run NightKitDemo`
        .executableTarget(name: "NightKitDemo", dependencies: ["NightKit"]),
        .testTarget(name: "NightKitTests", dependencies: ["NightKit"]),
    ],
    swiftLanguageModes: [.v6]
)
