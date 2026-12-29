#!/bin/bash
# Builds Rama North Pole Tasks Manager.app (macOS 13+, Xcode command line tools required).
set -euo pipefail
cd "$(dirname "$0")"

APP_NAME="Rama North Pole Tasks Manager"
EXEC="rama_north_pole_menubar_task_manager"
BUNDLE_ID="com.ramanorthpolemenubartaskmanager.rama"
OUT_DIR="build"
APP="$OUT_DIR/$APP_NAME.app"

echo "==> Compiling (release)"
swift build -c release

echo "==> Assembling bundle"
rm -rf "$OUT_DIR"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp ".build/release/$EXEC" "$APP/Contents/MacOS/$EXEC"
cp Resources/Info.plist "$APP/Contents/Info.plist"

echo "==> Building app icon"
if [ ! -d Resources/AppIcon.iconset ]; then python3 Tools/make_icon.py; fi
iconutil -c icns Resources/AppIcon.iconset -o "$APP/Contents/Resources/AppIcon.icns"

echo "==> Code signing (ad-hoc)"
codesign --force --deep --sign - --identifier "$BUNDLE_ID" "$APP"

echo "==> Zipping"
ditto -c -k --keepParent "$APP" "$OUT_DIR/$APP_NAME.zip"

echo "Done: $APP"
echo "Zip:  $OUT_DIR/$APP_NAME.zip"
