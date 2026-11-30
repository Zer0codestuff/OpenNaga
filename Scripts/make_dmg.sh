#!/usr/bin/env bash
# Builds a distributable DMG: app bundle plus an Applications shortcut.
# The app is ad-hoc signed by default because a local development identity
# means nothing on other Macs. Not notarized: first launch needs right-click
# > Open, or: xattr -dr com.apple.quarantine /Applications/OpenNaga.app
set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APP_BUNDLE="$PROJECT_ROOT/OpenNaga.app"
VERSION="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$PROJECT_ROOT/Resources/Info.plist")"
DMG="${1:-$PROJECT_ROOT/OpenNaga-v$VERSION.dmg}"

ARCHS="${ARCHS:-arm64 x86_64}"
SIGNING_IDENTITY="${SIGNING_IDENTITY:--}" ARCHS="$ARCHS" bash "$PROJECT_ROOT/Scripts/build_app.sh"
BUILT_ARCHS="$(lipo -archs "$APP_BUNDLE/Contents/MacOS/OpenNaga")"
for arch in $ARCHS; do
  if ! grep -qw "$arch" <<<"$BUILT_ARCHS"; then
    printf 'Expected architecture %s missing from %s (got: %s)\n' "$arch" "$APP_BUNDLE" "$BUILT_ARCHS" >&2
    exit 1
  fi
done

STAGING="$(mktemp -d)"
trap 'rm -rf "$STAGING"' EXIT
cp -R "$APP_BUNDLE" "$STAGING/OpenNaga.app"
ln -s /Applications "$STAGING/Applications"

rm -f "$DMG"
hdiutil create -quiet -volname "OpenNaga $VERSION" -srcfolder "$STAGING" -ov -format UDZO "$DMG"
hdiutil verify -quiet "$DMG"
printf 'DMG: %s\n' "$DMG"
shasum -a 256 "$DMG"
