// swift-tools-version: 6.2
// SPDX-License-Identifier: MIT
import PackageDescription

let package = Package(
    name: "LoomKit",
    platforms: [.macOS(.v26)],
    products: [.library(name: "LoomKit", targets: ["LoomKit"])],
    targets: [
        .target(name: "LoomKit"),
        // Renders Gallery to Docs/gallery-{light,dark}.png: `swift run GalleryRender`
        .executableTarget(name: "GalleryRender", dependencies: ["LoomKit"]),
        // Every component, live, in a window: `swift run LoomKitDemo`
        .executableTarget(name: "LoomKitDemo", dependencies: ["LoomKit"]),
        .testTarget(name: "LoomKitTests", dependencies: ["LoomKit"]),
    ],
    swiftLanguageModes: [.v6]
)
