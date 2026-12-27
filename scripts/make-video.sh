#!/bin/sh
# Erzeugt docs/erklaervideo.mp4 und die Bilder für die README.
# Braucht ffmpeg und Python mit Pillow.
set -eu
cd "$(dirname "$0")/.."
W=$(mktemp -d)
swiftc -parse-as-library -emit-library -emit-module -module-name BackupCore \
  -emit-module-path "$W/BackupCore.swiftmodule" -o "$W/libBackupCore.dylib" Sources/BackupCore/*.swift
swiftc -parse-as-library -swift-version 5 -I "$W" -L "$W" -lBackupCore -o "$W/shots" \
  Sources/BackupVerify/Model.swift Sources/BackupVerify/MenuView.swift \
  Sources/BackupVerify/About.swift scripts/shots.swift
# In einem Kopie-Paket ausführen, damit Version und Lizenz stimmen. Ohne
# Bundle-Kennung fragt die Kopie nicht nach Mitteilungen.
./scripts/make-app.sh >/dev/null
cp -R build/BackupVerify.app "$W/Shots.app"
plutil -remove CFBundleIdentifier "$W/Shots.app/Contents/Info.plist"
cp "$W/shots" "$W/Shots.app/Contents/MacOS/BackupVerify"
DYLD_LIBRARY_PATH="$W" "$W/Shots.app/Contents/MacOS/BackupVerify" "$W"
cp "$W/ergebnis.png" docs/ergebnis.png
cp "$W/about.png" docs/about.png
python3 scripts/video.py "$W" docs/erklaervideo.mp4 de
# Englische Fassung nur, wenn Kokoro angegeben ist (siehe scripts/video.py).
if [ -n "${TTS_PYTHON:-}" ] && [ -n "${TTS_MODEL:-}" ]; then
  python3 scripts/video.py "$W" docs/explainer-en.mp4 en
fi
echo "Fertig"
