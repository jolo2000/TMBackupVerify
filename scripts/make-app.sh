#!/bin/sh
# Builds a runnable TMBackupVerify.app in build/ from the Swift package.
set -eu
cd "$(dirname "$0")/.."
# For distribution: DIST=1 builds for Apple Silicon and Intel, signs anonymously
# and leaves no paths of the build machine in the binary.
if [ -n "${DIST:-}" ]; then
  APP=build/dist/TMBackupVerify.app
  set -- --arch arm64 --arch x86_64 --scratch-path .build/dist \
    -Xswiftc -file-prefix-map -Xswiftc "$PWD=." -Xswiftc -gnone
else
  APP=build/TMBackupVerify.app
  set --
fi
swift build -c release "$@"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp Resources/AppIcon.icns LICENSE "$APP/Contents/Resources/"
cp "$(swift build -c release "$@" --show-bin-path)/TMBackupVerify" "$APP/Contents/MacOS/"
[ -z "${DIST:-}" ] || strip -S -x "$APP/Contents/MacOS/TMBackupVerify"
cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleExecutable</key><string>TMBackupVerify</string>
  <key>CFBundleIdentifier</key><string>org.tmbackupverify.app</string>
  <key>CFBundleName</key><string>TMBackupVerify</string>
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
# With a developer certificate, Full Disk Access survives rebuilds.
# Not for DIST: the certificate contains the developer's name or address.
ID=""
[ -n "${DIST:-}" ] || ID=$(security find-identity -v -p codesigning | awk '/Apple Development/ {print $2; exit}')
codesign --force --sign "${ID:--}" "$APP"
echo "Done: $APP"
