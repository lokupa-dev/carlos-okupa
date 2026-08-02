#!/usr/bin/env bash
set -euo pipefail

APP_PATH="${1:-build/bin/CarlosOkupa.app}"
VERSION="${2:-0.1.0}"
OUT_DIR="dist"
OUT_FILE="$OUT_DIR/CarlosOkupa-${VERSION}.dmg"

mkdir -p "$OUT_DIR"

if [ ! -d "$APP_PATH" ]; then
  echo "Error: App bundle not found at $APP_PATH" >&2
  exit 2
fi

# Prefer create-dmg if available (npm package 'create-dmg')
if command -v create-dmg >/dev/null 2>&1; then
  echo "Using create-dmg to build $OUT_FILE"
  # Try to find an app icon inside the bundle
  ICON_PATH="$APP_PATH/Contents/Resources/app.icns"
  if [ -f "$ICON_PATH" ]; then
    create-dmg --volname "Carlos Okupa ${VERSION}" --volicon "$ICON_PATH" --window-size 660 400 --icon-size 128 --app-drop-link 480 120 "$OUT_FILE" "$APP_PATH"
  else
    create-dmg --volname "Carlos Okupa ${VERSION}" --window-size 660 400 --icon-size 128 --app-drop-link 480 120 "$OUT_FILE" "$APP_PATH"
  fi
else
  echo "create-dmg not found, using hdiutil fallback"
  TMPDIR=$(mktemp -d)
  APPDIR="$TMPDIR/AppDir"
  mkdir -p "$APPDIR/Applications"
  cp -R "$APP_PATH" "$APPDIR/Applications/"

  # Create a temporary DMG from the directory
  hdiutil create -volname "Carlos Okupa ${VERSION}" -srcfolder "$APPDIR" -ov -format UDZO "$OUT_FILE"
  rm -rf "$TMPDIR"
fi

echo "Created $OUT_FILE"
