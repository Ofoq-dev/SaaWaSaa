# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Build Commands

```bash
make build        # swift build -c release
make run          # build + run executable directly
make bundle       # build + create SaaWaSaa.app bundle
make run-bundle   # build + create bundle + open app
make dist         # universal (arm64 + x86_64) app → SaaWaSaa.dmg + SaaWaSaa.zip for releases
make clean        # remove .build/ and SaaWaSaa.app
make test         # compile and run all tests
make messages     # regenerate MotivationalMessage+Catalog.swift from Shared/messages.json
swift build       # debug build
```

> **Note:** `swift test` does not work — there is no `.testTarget` in `Package.swift`. Use `make test` which compiles tests directly with `swiftc`.

No Xcode required — builds with Swift CLI + SPM only (Swift 6.2+, macOS 13+).

## What This Is

SaaWaSaa (ساعة وساعة) is a macOS menu bar break reminder app. It runs as an accessory app (no dock icon), shows a cup icon in the menu bar, and displays full-screen overlay windows with Arabic motivational messages when break time arrives.

## Architecture

**Pattern**: MVVM + Services, wired together in `AppDelegate`.

**Data flow**: `AppDelegate` is the coordinator. It creates `AppState` (which holds all services), subscribes to `BreakTimerService.breakTriggered` (a Combine PassthroughSubject), and orchestrates the timer → overlay pipeline:

1. `BreakTimerService` counts down using **absolute Date targets** (not relative durations) — survives sleep/wake
2. When time's up, `breakTriggered` fires → `AppDelegate.triggerBreak()`
3. `triggerBreak()` creates an `OverlayViewModel` and passes it to `OverlayWindowService`
4. `OverlayWindowService` creates one borderless `NSWindow` per screen at maximum window level
5. Break ends (timeout/skip/snooze) → overlay dismissed → timer restarted for next cycle

**Settings changes**: `AppDelegate` watches `settingsService.$configuration.map(\.breakIntervalMinutes).removeDuplicates()` — only work interval changes restart the timer, and only when running (not paused/onBreak).

## Windows & Linux (`desktop/`)

A separate Tauri 2 app (Rust + static HTML/JS, no bundler) — see `desktop/README.md`. It ports the same behaviour: `timer.rs` ↔ `BreakTimerService`, `messages.rs` ↔ `MessageService`, `lib.rs` ↔ `AppDelegate`. Both apps read `Shared/messages.json`. When changing break behaviour, settings or constants, change **both** apps.

```bash
cd desktop && npm install && npm run dev   # runs on macOS too, for quick iteration
cd desktop/src-tauri && cargo test
```

## Releasing

1. `Scripts/bump-version.sh X.Y.Z` — sets the version in Info.plist, tauri.conf.json, Cargo.toml and package.json (keeps formatting; never use PlistBuddy on Info.plist).
2. Commit via a PR to `dev`, merge to `main`, then push the tag `vX.Y.Z`.
3. `.github/workflows/release.yml` creates a **draft** release and uploads `SaaWaSaa.dmg` / `SaaWaSaa.zip` (macOS) and the Windows/Linux installers under stable names (`SaaWaSaa-Windows-Setup.exe`, `SaaWaSaa-Windows.msi`, `SaaWaSaa-Linux.deb/.rpm/.AppImage`). The draft's notes start with the Arabic download/install guide in `.github/release-notes.md` (`{{TAG}}` is replaced), followed by GitHub's generated changelog. Check them and publish the draft by hand.

For a test build without a release (to send to testers), run `gh workflow run desktop-build.yml --ref dev` and download the Windows/Linux installers from the run's artifacts (`gh run download`).

All file names are stable so `releases/latest/download/<name>` links (README download table, Homebrew cask in `packaging/homebrew/`) always point at the newest release — never rename them.

## Key Design Decisions

- **Info.plist embedding**: Linked into binary via `__sectcreate` linker flags in Package.swift. The Makefile `bundle` target also copies it to `SaaWaSaa.app/Contents/`.
- **No dock icon**: `LSUIElement=true` in Info.plist + `NSApp.setActivationPolicy(.accessory)` in AppDelegate.
- **Settings window**: Managed directly by `AppDelegate` as an `NSWindow` + `NSHostingView` (not via SwiftUI Settings scene) to share the same `SettingsService` instance.
- **Sleep/wake**: Timer uses absolute `Date` targets. On wake, checks if break was due during sleep. Uses `ProcessInfo.beginActivity()` to prevent App Nap.
- **Arabic RTL**: Views use `.environment(\.layoutDirection, .rightToLeft)`. All UI text is Arabic.
- **Overlay windows**: Borderless, `window.level = maximumWindow`, `collectionBehavior: [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]`. Fade in 0.8s, fade out 0.6s via `NSAnimationContext`.

## Gotchas

- **Never use `@State`** (or other SwiftUI macros like `#Preview`, `@Entry`). Since the macOS 27 SDK, `@State` is a macro whose plugin (`SwiftUIMacros`) ships only with Xcode, so the build fails with Command Line Tools alone. For local view state use `@StateObject private var x = ViewState(false)` and read/write `x.value` (see `Utilities/ViewState.swift`).
- `SaaWaSaaApp` is a plain AppKit entry point (`NSApplication.shared` + `AppDelegate`), not a SwiftUI `App`. Don't turn it back into an `App` with a `Settings` scene: on macOS 27 an empty `Settings` scene opens a blank "<App> Settings" window at launch. All real UI is managed by `AppDelegate`.
- The `isBreakActive` flag on `AppState` prevents double break triggers from race conditions between timer expiry and manual trigger.
- `UpdateCheckService` reads GitHub's latest release (launch, every 6 hours, and on popover open if the last check is over 30 minutes old; the Tauri app every 6 hours) and shows "تحديث متوفر" in the popover. Pressing it runs `UpdateInstaller`: it downloads `SaaWaSaa.zip` with URLSession (so no quarantine flag → no Gatekeeper prompt), verifies the Ed25519 signature in `SaaWaSaa.zip.sig` against `UpdateInstaller.publicKey`, checks the bundle id/version/code signature, swaps the bundle in place with `replaceItemAt` and relaunches; on any failure (e.g. `swift run`, App Translocation, read-only `/Applications`) it falls back to opening the releases page. This relies on the stable `SaaWaSaa.zip` and `SaaWaSaa.zip.sig` asset names. The release workflow signs the zip with the `SAAWASAA_UPDATE_KEY` repository secret via `Scripts/update-signing.swift`; to rotate the key run `swift Scripts/update-signing.swift keygen`, store the private key in the secret and put the public key in `UpdateInstaller.publicKey` (apps with the old key then fall back to the releases page once). The Tauri app shows the same notice in `desktop/src-tauri/src/update.rs` (a "تحديث متوفر" tray item inserted before Settings), but it still only opens the releases page. The popover sizes itself to its content (`sizingOptions = .preferredContentSize`), so don't reintroduce a fixed `contentSize`.
- **Overlay themes**: `OverlayTheme` (stored in `BreakConfiguration.overlayTheme`) picks the break overlay's colours; Swift views read them from the `overlayPalette` environment value (`Utilities/OverlayPalette.swift`). The Tauri app mirrors the ids in `config.rs` and the colours in `desktop/ui/themes.css` (shared by the overlay and the settings swatches). Adding or changing a theme means updating all three. `BreakConfiguration` decodes each field with a fallback, so settings saved by older versions keep their values; keep that when adding fields.
- `MessageService` uses a **shuffle bag** (deck of all message IDs, reshuffled when exhausted) so every message appears once before any repeats. `fixCategoryAdjacency` post-processes each deck so no two adjacent messages share a category.
- **Messages live in `Shared/messages.json`** (single source for every platform). `Sources/SaaWaSaa/Models/MotivationalMessage+Catalog.swift` is generated from it — never edit it by hand; edit the JSON and run `make messages`, and commit both files.
- `MessageService` and `SettingsService` persist state to `UserDefaults`. `MessageService(defaults:)` accepts an injected `UserDefaults`; the test runner gives each test a fresh suite (deleted afterwards), so tests never depend on earlier runs. New tests must use the `defaults` passed into `test(_:_:)`, never `.standard`.
