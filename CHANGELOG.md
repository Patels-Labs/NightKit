# Changelog

## Unreleased

- `SettingsWindow` follows the first change of `WindowTint` after it opens; it used to miss that one.
- Removed, as nothing used them: `Lens` (use `TrackLens`), `ChoicePopover` (a headline over a `ChoiceCard`), `NightFont.nsFont` and `SettingsWindow.isOpen`.

## 0.2.0

Renamed from LoomKit. `LoomFont`, `LoomSwitch` and `.loomText()` are now `NightFont`, `NightSwitch` and `.nightText()`.

## 0.1.0

The first tagged version: everything Nightkite (then Loom) uses.

- **Tokens:** `Space`, `Height`, `Radius`, `Scale`, `LoomFont`, `Motion`, `Ink` (the accent, with `AccentPicker`), `Surface`, `Syntax`, `Diff`.
- **Surfaces:** `.glassSurface()`, `.cardSurface()`, `.tileSurface()`, `WindowGlass` and `WindowTint`.
- **Controls:**
  - `ChoiceTrack`, iOS 26's segmented control: press, drag the glass lens, let go.
  - `LoomSwitch`, iOS 26's switch.
  - `MenuPicker`, plus `MenuChip`, `ChoiceRow`, `ChoiceCard` and `ChoicePopover`.
  - `IconButton`, `CopyButton`, `NavRow`, `FoldHeader` and `TagChip`.
  - `.quietButton()`, `.prominentButton()`, `CircleButtonStyle`, `HoverButtonStyle`, `GlyphButtonStyle`, `RowButtonStyle` and `.quietField()`.
- **Structure:** `SettingsWindow`, `SettingsLayout`, `SettingsGroup`, `SettingsRow`, `CapsuleTabs` and `TileGroup`.
- **Small pieces:**
  - `Keycap`, `KeycapRow`, `ShortcutRecorder` and `Meter`.
  - `ProgressRing`, `InlineError`, `CodeBlock` and `WrittenText`.
  - `Lens`, `.glint()`, `.hoverFill()`, `.arrive()`, `HostWindow` and `TrafficLights`.
- `Gallery`, `swift run LoomKitDemo` and `swift run GalleryRender`.
