# Working on NightKit

NightKit is a Swift package of design tokens and SwiftUI components for macOS 26 and later. [Nightkite](https://github.com/Patels-Labs/nightkite) is built from it, and other apps can use it too. [README.md](README.md) shows every component; this file is what you need to change them.

## Build and test

You need Xcode 27 on macOS 26 or later.

```bash
swift build && swift test      # what CI runs
swift run NightKitDemo         # every component, live, in light and dark
swift run GalleryRender        # rewrites Docs/gallery-{light,dark}.png
```

Tests can't tell you how a control looks or feels. Try it in the demo, in light and dark, or run `GalleryRender` and look at the pictures.

## The design

The spec is [Glass & Motion](https://github.com/Patels-Labs/glint/blob/main/docs/design-system.md), and it's followed closely. A § in a comment is a section of it. The rules people trip over:

- **Native first.** Use the system's control where macOS has one. Draw your own only where it doesn't.
- **Glass is for chrome, never content.** One fill per level, and no divider lines: space separates things.
- **Use the tokens**: `Space`, `Height`, `Radius`, `NightFont`, `Motion`, `Ink`, `Surface`. Don't type in a number or a colour that has one, and don't add a token the spec doesn't have.
- **The accent is the user's.** Read `Ink` when drawing. Never cache it or hard-code a brand colour.
- **Every animation can be interrupted** and honours Reduce Motion.
- **Every control** works from the keyboard, has a VoiceOver label, and holds up with Increase Contrast.

## Code

- This is a public API. Every public type and function has a doc comment, and a change that breaks callers needs `!` in the PR title. Keep anything that needn't be public internal.
- No dependencies, no resources to copy, no set-up for the app using it.
- It writes nothing to `UserDefaults` beyond the keys README lists, and makes no network calls.
- A new or changed component also goes in `Sources/NightKit/Gallery.swift` and README, with the gallery pictures redrawn. README's quick start is compiled as `Sources/NightKitDemo/QuickStart.swift`: change both together.
- Every Swift file starts with `// SPDX-License-Identifier: MIT`. Nightkite's build fails without it.
- Match the file you're in, and don't run a formatter over it: the code isn't formatted with one.

## Pull requests

**Read [CONTRIBUTING.md](CONTRIBUTING.md) before you commit or open a PR, and follow it.** It applies to PRs you open for someone. For you, that means:

- **A person has to try the change before the PR is opened.** Tell them exactly what to run and what to look for, and wait. Never write that someone tested something unless they told you they did.
- **For a new component, or a change to how one looks, moves or is called, ask whether it's been discussed.** If it hasn't been, help them write the issue before you open a PR.
- **Measure what it costs** in a release build and put the numbers in the PR. Never estimate them.
- **Commit as you go**, one piece of work at a time, not the whole PR at the end.
- **Write a short description for a person**: what changed, why, what was tested and what wasn't. Don't list files or retell the diff.

And for the PR itself:

- Work on a branch; `main` only takes PRs. Keep each PR to one thing.
- **The title is a [Conventional Commit](https://www.conventionalcommits.org)**, because release-please writes the version and changelog from it: `feat: …`, `fix: …`, `feat!: …` when it breaks callers, and `docs`, `chore`, `ci`, `refactor` or `test` for the rest.
- Put pictures in the PR when the change is visible, and say what you couldn't check.
- Leave `CHANGELOG.md`, the version in README and the release PRs alone: release-please does those.
- Nightkite uses this repo as a git submodule, so it gets your change when a PR there moves the submodule. To try it there first, check out your branch in its `Packages/NightKit`.
