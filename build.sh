#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")"

# Signing identity — set via environment or local config file.
# Falls back to ad-hoc signing (-) if not configured.
if [[ -f .build.env ]]; then
    source .build.env
fi
CODESIGN_IDENTITY="${CODESIGN_IDENTITY:--}"

echo "Building ClipboardInspector..."
swift build -c release 2>&1

BINARY=".build/release/ClipboardInspector"
APP_DIR="ClipboardInspector.app/Contents/MacOS"

RESOURCES_DIR="ClipboardInspector.app/Contents/Resources"

mkdir -p "$APP_DIR"
mkdir -p "$RESOURCES_DIR"
cp "$BINARY" "$APP_DIR/"
cp Info.plist "ClipboardInspector.app/Contents/"
cp AppIcon.icns "$RESOURCES_DIR/"

echo ""
if [[ "$CODESIGN_IDENTITY" == "-" ]]; then
    echo "Signing (ad-hoc)..."
    codesign --force --sign - "ClipboardInspector.app"
else
    echo "Signing with $CODESIGN_IDENTITY..."
    codesign --force --sign "$CODESIGN_IDENTITY" \
        --options runtime \
        --timestamp \
        "ClipboardInspector.app"
fi

echo ""
echo "Installing to /Applications..."
cp -R ClipboardInspector.app /Applications/

echo ""
echo "Built, signed, and installed: /Applications/ClipboardInspector.app"
