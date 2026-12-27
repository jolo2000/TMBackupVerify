#!/bin/sh
# Baut aus dem Swift-Paket eine startbare BackupVerify.app im Ordner build/.
set -eu
cd "$(dirname "$0")/.."
# Für die Weitergabe: DIST=1 baut für Apple Silicon und Intel, signiert anonym
# und lässt keine Pfade des Build-Rechners im Programm.
if [ -n "${DIST:-}" ]; then
  APP=build/dist/BackupVerify.app
  set -- --arch arm64 --arch x86_64 --scratch-path .build/dist \
    -Xswiftc -file-prefix-map -Xswiftc "$PWD=." -Xswiftc -gnone
else
  APP=build/BackupVerify.app
  set --
fi
swift build -c release "$@"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp Resources/AppIcon.icns LICENSE "$APP/Contents/Resources/"
cp "$(swift build -c release "$@" --show-bin-path)/BackupVerify" "$APP/Contents/MacOS/"
[ -z "${DIST:-}" ] || strip -S -x "$APP/Contents/MacOS/BackupVerify"
cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleExecutable</key><string>BackupVerify</string>
  <key>CFBundleIdentifier</key><string>org.backupverify.app</string>
  <key>CFBundleName</key><string>BackupVerify</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>0.1</string>
  <key>CFBundleVersion</key><string>2</string>
  <key>CFBundleIconFile</key><string>AppIcon</string>
  <key>NSHumanReadableCopyright</key><string>Copyright © 2026 J. Lorenz</string>
  <key>LSMinimumSystemVersion</key><string>14.0</string>
  <key>LSUIElement</key><true/>
  <key>CFBundleDevelopmentRegion</key><string>en</string>
  <key>CFBundleLocalizations</key><array><string>en</string><string>de</string></array>
</dict></plist>
PLIST
# Mit einem Entwicklerzertifikat bleibt der Festplattenzugriff nach Neubauten erhalten.
# Nicht für DIST: Das Zertifikat enthält Name bzw. Adresse des Entwicklers.
ID=""
[ -n "${DIST:-}" ] || ID=$(security find-identity -v -p codesigning | awk '/Apple Development/ {print $2; exit}')
codesign --force --sign "${ID:--}" "$APP"
echo "Fertig: $APP"
