# Changelog

## 0.1.0

The first tagged version: everything Loom uses.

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
