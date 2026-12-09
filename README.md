# Pomodoro

Tiny always-on-top Pomodoro timer for macOS 26, with Liquid Glass UI.

- Presets: 25/5, 50/10, 15/3, 5
- Floats above other windows (pin toggle), on all Spaces and over fullscreen apps
- Opacity slider, drag anywhere to move, Space to start/pause
- Auto-switches focus ↔ break with a sound

Icon: `swift make-icon.swift && iconutil -c icns AppIcon.iconset -o AppIcon.icns`

## Build

```sh
./build.sh            # -> build/Pomodoro.app, signed with your "Apple Development" identity
open build/Pomodoro.app
```

Requires Xcode command line tools and macOS 26+.
