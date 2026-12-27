#!/bin/sh
# Erzeugt docs/erklaervideo.mp4 und die Bilder für die README.
# Braucht ffmpeg und Python mit Pillow.
set -eu
cd "$(dirname "$0")/.."
W=$(mktemp -d)
swiftc -parse-as-library -emit-library -emit-module -module-name BackupCore \
  -emit-module-path "$W/BackupCore.swiftmodule" -o "$W/libBackupCore.dylib" Sources/BackupCore/*.swift
swiftc -parse-as-library -swift-version 5 -I "$W" -L "$W" -lBackupCore -o "$W/shots" \
  $(ls Sources/BackupVerify/*.swift | grep -v '/App.swift$') scripts/shots.swift
# In einem Kopie-Paket ausführen, damit Version und Lizenz stimmen. Ohne
# Bundle-Kennung fragt die Kopie nicht nach Mitteilungen.
./scripts/make-app.sh >/dev/null
cp -R build/BackupVerify.app "$W/Shots.app"
plutil -remove CFBundleIdentifier "$W/Shots.app/Contents/Info.plist"
cp "$W/shots" "$W/Shots.app/Contents/MacOS/BackupVerify"
# Je Sprache ein Durchlauf; "-language" überschreibt nur für diesen Start die Einstellung.
for L in de en; do
  mkdir "$W/$L"
  DYLD_LIBRARY_PATH="$W" "$W/Shots.app/Contents/MacOS/BackupVerify" "$W/$L" -language $L
done
cp "$W/de/ergebnis.png" docs/ergebnis.png
cp "$W/de/about.png" docs/about.png
cp "$W/de/settings.png" docs/settings.png
python3 scripts/video.py "$W" docs/erklaervideo.mp4 de
# Englische Fassung nur, wenn Kokoro angegeben ist (siehe scripts/video.py).
if [ -n "${TTS_PYTHON:-}" ] && [ -n "${TTS_MODEL:-}" ]; then
  python3 scripts/video.py "$W" docs/explainer-en.mp4 en
fi
echo "Fertig"
