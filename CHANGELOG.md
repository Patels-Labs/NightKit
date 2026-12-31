# Changelog

## [0.5.0](https://github.com/Patels-Labs/NightKit/compare/v0.4.0...v0.5.0) (2026-12-31)


### Features

* buttons come in three designs: quiet, glass and bare ([#40](https://github.com/Patels-Labs/NightKit/issues/40)) ([5a592f3](https://github.com/Patels-Labs/NightKit/commit/5a592f3c39f4490591cd53943896989378363794))

## [0.4.0](https://github.com/Patels-Labs/NightKit/compare/v0.3.1...v0.4.0) (2026-12-21)


### Features

* glass buttons are capsules, and a delete style joins them ([#36](https://github.com/Patels-Labs/NightKit/issues/36)) ([7f03a06](https://github.com/Patels-Labs/NightKit/commit/7f03a06d87cf0eee9c56f522f8f825f03dfd2203))

## [0.3.1](https://github.com/Patels-Labs/NightKit/compare/v0.3.0...v0.3.1) (2026-12-21)


### Bug Fixes

* a menu's popover stays put when its value changes length ([#34](https://github.com/Patels-Labs/NightKit/issues/34)) ([38939c8](https://github.com/Patels-Labs/NightKit/commit/38939c83c190566a80bc5dbb848cabd2fdaf16fa))

## [0.3.0](https://github.com/Patels-Labs/NightKit/compare/v0.2.0...v0.3.0) (2026-12-20)


### ⚠ BREAKING CHANGES

* remove four parts nothing used: `Lens` (use `TrackLens`), `ChoicePopover` (a headline over a `ChoiceCard`), `NightFont.nsFont` and `SettingsWindow.isOpen`

### Features

* remove four parts nothing used: `Lens` (use `TrackLens`), `ChoicePopover` (a headline over a `ChoiceCard`), `NightFont.nsFont` and `SettingsWindow.isOpen` ([b72ded1](https://github.com/Patels-Labs/NightKit/commit/b72ded10944698583259e98faee1d83bb9ac3d01))


### Bug Fixes

* `SettingsWindow` follows the first change of `WindowTint` after it opens ([b72ded1](https://github.com/Patels-Labs/NightKit/commit/b72ded10944698583259e98faee1d83bb9ac3d01))

## 0.2.0

The package and everything in it take their present names: `NightKit`, `NightFont`, `NightSwitch` and `.nightText()`.

## 0.1.0

The first tagged version: everything Nightkite uses.

- **Tokens:** `Space`, `Height`, `Radius`, `Scale`, `NightFont`, `Motion`, `Ink` (the accent, with `AccentPicker`), `Surface`, `Syntax`, `Diff`.
- **Surfaces:** `.glassSurface()`, `.cardSurface()`, `.tileSurface()`, `WindowGlass` and `WindowTint`.
- **Controls:**
  - `ChoiceTrack`, iOS 26's segmented control: press, drag the glass lens, let go.
  - `NightSwitch`, iOS 26's switch.
  - `MenuPicker`, plus `MenuChip`, `ChoiceRow`, `ChoiceCard` and `ChoicePopover`.
  - `IconButton`, `CopyButton`, `NavRow`, `FoldHeader` and `TagChip`.
  - `.quietButton()`, `.prominentButton()`, `CircleButtonStyle`, `HoverButtonStyle`, `GlyphButtonStyle`, `RowButtonStyle` and `.quietField()`.
- **Structure:** `SettingsWindow`, `SettingsLayout`, `SettingsGroup`, `SettingsRow`, `CapsuleTabs` and `TileGroup`.
- **Small pieces:**
  - `Keycap`, `KeycapRow`, `ShortcutRecorder` and `Meter`.
  - `ProgressRing`, `InlineError`, `CodeBlock` and `WrittenText`.
  - `Lens`, `.glint()`, `.hoverFill()`, `.arrive()`, `HostWindow` and `TrafficLights`.
- `Gallery`, `swift run NightKitDemo` and `swift run GalleryRender`.
