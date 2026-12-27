#!/bin/sh
# Creates docs/explainer-en.mp4 and the images for the README.
# Needs ffmpeg and Python with Pillow.
set -eu
cd "$(dirname "$0")/.."
W=$(mktemp -d)
swiftc -parse-as-library -emit-library -emit-module -module-name BackupCore \
  -emit-module-path "$W/BackupCore.swiftmodule" -o "$W/libBackupCore.dylib" Sources/BackupCore/*.swift
swiftc -parse-as-library -swift-version 5 -I "$W" -L "$W" -lBackupCore -o "$W/shots" \
  $(ls Sources/TMBackupVerify/*.swift | grep -v '/App.swift$') scripts/shots.swift
# Run inside a copy of the bundle so that version and license are right. Without
# a bundle identifier the copy does not ask for notification permission.
./scripts/make-app.sh >/dev/null
cp -R build/TMBackupVerify.app "$W/Shots.app"
plutil -remove CFBundleIdentifier "$W/Shots.app/Contents/Info.plist"
cp "$W/shots" "$W/Shots.app/Contents/MacOS/TMBackupVerify"
# "-language" overrides the setting for this launch only.
DYLD_LIBRARY_PATH="$W" "$W/Shots.app/Contents/MacOS/TMBackupVerify" "$W" -language en
cp "$W/result.png" docs/result.png
cp "$W/about.png" docs/about.png
cp "$W/settings.png" docs/settings.png
# The video only if Kokoro is given (see scripts/video.py).
if [ -n "${TTS_PYTHON:-}" ] && [ -n "${TTS_MODEL:-}" ]; then
  python3 scripts/video.py "$W" docs/explainer-en.mp4
fi
echo "Done"
