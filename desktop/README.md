# SaaWaSaa for Windows and Linux

The Windows and Linux version of ساعة وساعة, built with [Tauri 2](https://tauri.app) (Rust + HTML/CSS/JS).
The macOS app stays native Swift (repository root). Both read their messages from `../Shared/messages.json`.

## Layout

| Path | What |
|---|---|
| `src-tauri/src/lib.rs` | Coordinator (counterpart of `AppDelegate.swift`): tray, break lifecycle, overlay windows, settings window, commands |
| `src-tauri/src/timer.rs` | Timer state machine (`BreakTimerService.swift`); sleep detected as a gap between ticks |
| `src-tauri/src/messages.rs` | Shuffle bag + category adjacency (`MessageService.swift`) |
| `src-tauri/src/config.rs` | Settings and constants (`BreakConfiguration.swift`, `Constants.swift`) |
| `src-tauri/src/storage.rs` | `state.json` in the app data directory |
| `ui/` | Static pages (no bundler): `overlay.*`, `settings.*`, `sounds.js` (Web Audio chimes), bundled OFL fonts |

## Develop

```bash
npm install
npm run dev            # runs on macOS too: tray + overlay work for quick iteration
cd src-tauri && cargo test
```

## Build

```bash
npm run build          # Windows: NSIS .exe + .msi — Linux: .deb, .rpm, .AppImage
```

Linux build dependencies (Debian/Ubuntu):

```bash
sudo apt install libwebkit2gtk-4.1-dev libayatana-appindicator3-dev librsvg2-dev build-essential
```

## Platform notes

- **Linux tray:** needs `libayatana-appindicator3-1` (a `.deb` dependency). On GNOME, the tray icon only shows with the *AppIndicator* extension (preinstalled on Ubuntu).
- **Linux Wayland:** the overlay uses fullscreen windows; some compositors limit always-on-top and window placement.
- **Windows SmartScreen:** unsigned builds show "Windows protected your PC" on first run — *More info → Run anyway*.
