#!/bin/bash
# Builds StayAwake.app into ./build without needing an Xcode project.
set -euo pipefail
cd "$(dirname "$0")"

APP_NAME="StayAwake"
BUILD_DIR="build"
APP_BUNDLE="$BUILD_DIR/$APP_NAME.app"
ARCH="$(uname -m)"

rm -rf "$APP_BUNDLE"
mkdir -p "$APP_BUNDLE/Contents/MacOS"

swiftc StayAwakeApp.swift AppDelegate.swift WakeLock.swift \
    -target "$ARCH-apple-macos12.0" \
    -O \
    -o "$APP_BUNDLE/Contents/MacOS/$APP_NAME"

cp Info.plist "$APP_BUNDLE/Contents/Info.plist"

mkdir -p "$APP_BUNDLE/Contents/Resources"
cp AppIcon.icns "$APP_BUNDLE/Contents/Resources/AppIcon.icns"

codesign --force --sign - "$APP_BUNDLE"

echo "Built $APP_BUNDLE — run with: open $APP_BUNDLE"
