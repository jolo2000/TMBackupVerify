#!/bin/sh
# Builds build/BackupVerify-<version>.dmg for distribution.
set -eu
cd "$(dirname "$0")/.."
DIST=1 ./scripts/make-app.sh
APP=build/dist/BackupVerify.app
VERSION=$(plutil -extract CFBundleShortVersionString raw "$APP/Contents/Info.plist")
STAGE=$(mktemp -d)
cp -R "$APP" "$STAGE/"
ln -s /Applications "$STAGE/Applications"
hdiutil create -quiet -ov -volname BackupVerify -srcfolder "$STAGE" -format UDZO "build/BackupVerify-$VERSION.dmg"
rm -rf "$STAGE"
echo "Done: build/BackupVerify-$VERSION.dmg"
