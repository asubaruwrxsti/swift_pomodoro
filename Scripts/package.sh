#!/bin/zsh
set -euo pipefail

ROOT_DIR=${0:A:h}/..
APP_BUNDLE="$ROOT_DIR/MenuBarTimer.app"
MACOS_DIR="$APP_BUNDLE/Contents/MacOS"

mkdir -p "$MACOS_DIR"

BIN_DIR=$(cd "$ROOT_DIR" && swift build --show-bin-path -c release)
cp "$BIN_DIR/MenuBarTimer" "$MACOS_DIR/MenuBarTimer"
chmod +x "$MACOS_DIR/MenuBarTimer"

echo "Packaged release binary into $APP_BUNDLE"
