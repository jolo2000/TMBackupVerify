#!/bin/sh
# Baut aus dem Swift-Paket eine startbare BackupVerify.app im Ordner build/.
set -eu
cd "$(dirname "$0")/.."
swift build -c release
APP=build/BackupVerify.app
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp Resources/AppIcon.icns LICENSE "$APP/Contents/Resources/"
cp "$(swift build -c release --show-bin-path)/BackupVerify" "$APP/Contents/MacOS/"
cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleExecutable</key><string>BackupVerify</string>
  <key>CFBundleIdentifier</key><string>org.backupverify.app</string>
  <key>CFBundleName</key><string>BackupVerify</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>0.1.0</string>
  <key>CFBundleVersion</key><string>1</string>
  <key>CFBundleIconFile</key><string>AppIcon</string>
  <key>NSHumanReadableCopyright</key><string>Copyright © 2026 J. Lorenz</string>
  <key>LSMinimumSystemVersion</key><string>14.0</string>
  <key>LSUIElement</key><true/>
</dict></plist>
PLIST
# Mit einem Entwicklerzertifikat bleibt der Festplattenzugriff nach Neubauten erhalten.
ID=$(security find-identity -v -p codesigning | awk '/Apple Development/ {print $2; exit}')
codesign --force --sign "${ID:--}" "$APP"
echo "Fertig: $APP"
