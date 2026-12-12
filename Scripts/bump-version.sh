#!/bin/sh
# Sets the app version everywhere it lives, keeping each file's formatting:
#   Info.plist (macOS), tauri.conf.json, Cargo.toml and package.json (Windows/Linux).
# Usage: Scripts/bump-version.sh 1.10.0   (run from the repository root)
set -eu

version="${1:-}"
if ! printf '%s' "$version" | grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+$'; then
    echo "usage: $0 MAJOR.MINOR.PATCH" >&2
    exit 1
fi

# perl -pi edits in place the same way on macOS and Linux (unlike sed -i).
perl -0pi -e "s|(<key>CFBundleShortVersionString</key>\s*<string>)[^<]*|\${1}$version|" \
    Sources/SaaWaSaa/Resources/Info.plist
perl -0pi -e "s|(\"version\": \")[^\"]*|\${1}$version|" \
    desktop/src-tauri/tauri.conf.json desktop/package.json
perl -0pi -e "s|(\[package\][^\[]*?\nversion = \")[^\"]*|\${1}$version|" \
    desktop/src-tauri/Cargo.toml

# Keep the lockfiles in step without touching dependencies.
(cd desktop && npm install --package-lock-only --no-audit --no-fund >/dev/null)
(cd desktop/src-tauri && cargo update --workspace --offline >/dev/null 2>&1 || cargo update --workspace >/dev/null)

echo "Version set to $version:"
grep -A1 CFBundleShortVersionString Sources/SaaWaSaa/Resources/Info.plist | tail -1
grep '"version"' desktop/src-tauri/tauri.conf.json desktop/package.json
grep -m1 '^version' desktop/src-tauri/Cargo.toml
