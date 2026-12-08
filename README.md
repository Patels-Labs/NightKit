# LoomKit

Glass & Motion components for Patels-Labs macOS apps: tokens and SwiftUI primitives that implement the
Glass & Motion design system. macOS 26+, Swift 6 language mode.

**The `design-system.md` spec wins over this code.** If they disagree, the code is the bug.

## Add it

SwiftPM:

```swift
.package(url: "https://github.com/Patels-Labs/LoomKit.git", branch: "main")
```

or as a git submodule with a local path:

```sh
git submodule add https://github.com/Patels-Labs/LoomKit.git Packages/LoomKit
```
```swift
.package(path: "Packages/LoomKit")
```

Then depend on the `LoomKit` product.

## Components

- Tokens: `Space`, `Height`, `Radius`, `Scale`, `LoomFont` (+ `.loomText(_:)`), `Motion` (spring specs, `.animation`
  honouring Reduce Motion, `.caSpring()` for Core Animation), `Ink` (ink / light / paper, resolved at draw time).
- `GlassSurface` / `.glassSurface(radius:)`: `.glassEffect(.regular, ...)` with an Increase Contrast border.
- `.cardSurface()`: `surface.card`.
- `Keycap`.
- `QuietCapsuleButtonStyle` (28 pt, `.small` 24 pt) and `ProminentButtonStyle` (at most one per group).
- `.hoverFill()`: 6% hover fill, press scales to 0.97 (macOS 26; interactive glass covers 27).
- `.glint(trigger:)`: one 600 ms sweep per trigger change; Reduce Motion gives a 200 ms brighten.
- `Surface.content`: the solid surface work sits on (light #EDEDF1, dark #161619).
- `Surface.tile` / `.tileSurface()`: a card of content on `surface.content` (light white, dark #222226, radius 12).
- `GlyphButtonStyle`: a bare glyph in a quiet capsule (hover fill, press scale).
- `CapsuleTabs`: a glass tab strip; the selected tab rides an ink capsule that glides (`motion.glide`), close on hover.
- `WindowGlass`: a window as one sheet of glass (non-opaque, tinted 40% toward the window background).
- `Lens`: raised selection tile, for `matchedGeometryEffect` with `Motion.glide`.
- `Gallery`: every token and primitive, light and dark. `swift run GalleryRender` writes `Docs/gallery-{light,dark}.png`.

## Develop

`swift build && swift test`
