#!/usr/bin/env bash
set -euo pipefail

EXE_PATH="${1:-build/bin/CarlosOkupa.exe}"
VERSION="${2:-0.1.0}"
OUT_DIR="dist"
TEMPLATE="scripts/windows/installer.nsi.template"
NSI="scripts/windows/installer.nsi"
OUT_FILE="$OUT_DIR/CarlosOkupa-${VERSION}-win-installer.exe"

mkdir -p "$OUT_DIR"

if [ ! -f "$EXE_PATH" ]; then
  echo "Error: Executable not found at $EXE_PATH" >&2
  exit 2
fi

if ! command -v makensis >/dev/null 2>&1; then
  echo "Error: makensis (NSIS) is required but not found in PATH" >&2
  exit 3
fi

# Generate installer script from template
sed "s|@EXE_PATH@|$EXE_PATH|g; s|@VERSION@|$VERSION|g; s|@OUT_FILE@|$OUT_FILE|g" "$TEMPLATE" > "$NSI"

# Run makensis
makensis -V2 "$NSI"

if [ -f "$OUT_FILE" ]; then
  echo "Created $OUT_FILE"
else
  echo "makensis completed but installer not found at $OUT_FILE" >&2
  exit 4
fi
