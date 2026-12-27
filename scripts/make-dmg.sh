#!/bin/sh
# Builds build/TMBackupVerify-<version>.dmg for distribution.
set -eu
cd "$(dirname "$0")/.."
DIST=1 ./scripts/make-app.sh
APP=build/dist/TMBackupVerify.app
VERSION=$(plutil -extract CFBundleShortVersionString raw "$APP/Contents/Info.plist")
STAGE=$(mktemp -d)
cp -R "$APP" "$STAGE/"
ln -s /Applications "$STAGE/Applications"
hdiutil create -quiet -ov -volname TMBackupVerify -srcfolder "$STAGE" -format UDZO "build/TMBackupVerify-$VERSION.dmg"
rm -rf "$STAGE"
echo "Done: build/TMBackupVerify-$VERSION.dmg"
