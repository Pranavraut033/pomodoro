![Pomodoro: a tiny focus timer that floats above your work](docs/banner.jpg)

# Pomodoro

A tiny Pomodoro timer for macOS that floats above your other windows, built with Apple's Liquid Glass design. One Swift file, no dependencies.

![macOS 26+](https://img.shields.io/badge/macOS-26%2B-black?logo=apple)
![Swift](https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white)
[![Release](https://img.shields.io/github/v/release/Pranavraut033/pomodoro)](https://github.com/Pranavraut033/pomodoro/releases/latest)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

<p align="center"><img src="docs/screenshot.jpg" alt="Pomodoro floating window with Liquid Glass" width="520"></p>

## Features

- **Presets:** 25/5, 50/10, 15/3, and a plain 5-minute timer
- **Always on top:** stays above other windows, on every Space and over full-screen apps (pin to toggle)
- **Liquid Glass UI:** borderless rounded glass panel with glass buttons
- **Adjustable transparency:** fade the window from 100% down to 30%
- **Menu bar mode:** hide the Dock icon and keep a live countdown in the menu bar
- **Hands-off cycles:** chime and notification when time is up, then the break (or next focus block) starts automatically
- **Preferences:** pick the chime from the macOS sounds, set its volume, turn notifications on or off
- **Accurate timing:** counts down to a fixed end time, so it doesn't drift

## Size

| | Size |
|---|---|
| `Pomodoro.dmg` download | ~526 KB |
| `Pomodoro.zip` download | ~331 KB |
| Installed app | ~612 KB (universal: Apple silicon + Intel) |

No frameworks are bundled; it uses only what ships with macOS.

## Requirements

- macOS 26 (Tahoe) or later
- To build from source: Xcode or the Xcode Command Line Tools (`xcode-select --install`)

## Install

### Homebrew

```sh
brew install --cask pranavraut033/tap/pomodoro-glass
```

### Download

1. Download `Pomodoro.dmg` from the [latest release](https://github.com/Pranavraut033/pomodoro/releases/latest) and open it.
2. Drag `Pomodoro.app` onto the `Applications` shortcut.
3. Open it. The app is signed and notarized by Apple, so there are no warnings.

### Build from source

```bash
git clone https://github.com/Pranavraut033/pomodoro.git
cd pomodoro
./build.sh              # -> build/Pomodoro.app and build/Pomodoro.dmg
open build/Pomodoro.app
```

`build.sh` signs with the first `Apple Development` certificate in your keychain. If you don't have one, use ad-hoc signing:

```bash
SIGN_ID=- ./build.sh
```

### Mac App Store build

```bash
./build.sh appstore     # -> build/appstore/Pomodoro.pkg (sandboxed)
```

Needs an `Apple Distribution` certificate, a `3rd Party Mac Developer Installer` certificate, and a Mac App Store provisioning profile saved as `Pomodoro_AppStore.provisionprofile` (or pass `PROFILE=path`). Upload the `.pkg` with [Transporter](https://apps.apple.com/app/transporter/id1450874784).

## Usage

| Control | What it does |
|---|---|
| `25/5`, `50/10`, `15/3`, `5` | Pick a preset (focus/break minutes) and reset the timer |
| **Start / Pause** or <kbd>Space</kbd> | Start or pause the countdown |
| **Reset** | Restart the current focus or break |
| **Skip** | Jump between focus and break |
| Opacity slider | Set window transparency |
| Menu bar button | Move the app to the menu bar: live countdown there, click it for a popover (works over full-screen apps). Click the button again to return to the floating window. The choice is remembered |
| 📌 | Keep the window on top, or let it fall behind |
| ⋯ | Preferences, About, Quit (also in the app menu: ⌘, and ⌘Q) |
| Drag the glass background | Move the window |

## Configuration

There are no settings files; edit the source and rebuild.

| What | Where |
|---|---|
| Presets | `presets` array at the top of `Pomodoro.swift` |
| Chime, volume, notifications | Preferences window (⋯ → Preferences…, or ⌘,) |
| Signing identity | `SIGN_ID` environment variable for `build.sh` (default: `Developer ID Application` if present, else `Apple Development`; `-` for ad-hoc) |
| Notarization | `NOTARY_PROFILE=<profile> ./build.sh` with a profile from `xcrun notarytool store-credentials` (needs a Developer ID Application certificate) |
| Bundle ID, version | `Info.plist` |
| Icon | Edit `make-icon.swift`, then run `swift make-icon.swift && iconutil -c icns AppIcon.iconset -o AppIcon.icns && rm -r AppIcon.iconset` |

## Project layout

| File | Purpose |
|---|---|
| `Pomodoro.swift` | The whole app (SwiftUI view, timer model, window setup) |
| `build.sh` | Compiles, bundles and signs `build/Pomodoro.app`, then packs `build/Pomodoro.dmg` |
| `Info.plist` | App bundle metadata |
| `AppStore.entitlements` | Sandbox entitlements for the App Store build |
| `make-icon.swift` | Draws the app icon |
| `AppIcon.icns` | The generated icon |
| `make-banner.swift` | Draws `docs/banner.jpg` (`swift make-banner.swift docs/screenshot.jpg`) |
| `docs/` | README banner and screenshot |
| `PRIVACY.md` | Privacy policy |

## Contributing

Issues and pull requests are welcome. Keep it small: the goal is one file and no dependencies.

## License

[MIT](LICENSE)
