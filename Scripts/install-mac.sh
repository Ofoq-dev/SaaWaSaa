#!/bin/bash
# Installs SaaWaSaa on macOS without the Gatekeeper prompt.
# Usage: curl -fsSL https://raw.githubusercontent.com/Ofoq-dev/SaaWaSaa/main/Scripts/install-mac.sh | bash
#
# Files fetched with curl carry no quarantine flag, so macOS opens the
# (not yet notarized) app straight away.
set -euo pipefail

URL="https://github.com/Ofoq-dev/SaaWaSaa/releases/latest/download/SaaWaSaa.zip"
APP="SaaWaSaa.app"

if [ "$(uname)" != "Darwin" ]; then
  echo "هذا الأمر لأجهزة ماك فقط." >&2
  exit 1
fi

DEST="/Applications"
if [ ! -w "$DEST" ]; then
  DEST="$HOME/Applications"
  mkdir -p "$DEST"
fi

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

echo "⬇️  جارٍ تحميل ساعة وساعة..."
curl -fL --progress-bar "$URL" -o "$TMP/SaaWaSaa.zip"
ditto -x -k "$TMP/SaaWaSaa.zip" "$TMP"

if [ ! -d "$TMP/$APP" ]; then
  echo "تعذّر فتح الملف الذي تم تحميله." >&2
  exit 1
fi

# Quit a running copy before replacing it.
if pgrep -xq SaaWaSaa; then
  osascript -e 'quit app id "com.ofoq-dev.saawasaa"' >/dev/null 2>&1 || true
  sleep 1
  pkill -x SaaWaSaa >/dev/null 2>&1 || true
fi

rm -rf "${DEST:?}/$APP"
ditto "$TMP/$APP" "$DEST/$APP"
xattr -dr com.apple.quarantine "$DEST/$APP" 2>/dev/null || true

open "$DEST/$APP"
echo "✅ تم تثبيت ساعة وساعة في $DEST"
echo "☕ ستجد أيقونة الكوب في شريط القوائم أعلى الشاشة."
