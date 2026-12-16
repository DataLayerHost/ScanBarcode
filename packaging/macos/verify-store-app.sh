#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -ne 2 ]; then
	echo 'Usage: verify-store-app.sh APP EXPECTED_BUILD_NUMBER' >&2
	exit 2
fi

app="$1"
expected_build="$2"
plist="$app/Contents/Info.plist"
binary="$app/Contents/MacOS/ScanBarcode"

test -f "$plist"
test -f "$binary"
plutil -lint "$plist"
version="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$plist")"
build="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleVersion' "$plist")"
bundle_id="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$plist")"
test "$version" = '0.1.4'
test "$build" = "$expected_build"
test "$bundle_id" = 'host.datalayer.scanbarcode'

for arch in arm64 x86_64; do
	lipo -verify_arch "$arch" "$binary"
done
bash "$(dirname "$0")/check-store-apis.sh" "$binary"
codesign --verify --deep --strict "$app"
echo "Verified $bundle_id $version ($build)"
shasum -a 256 "$binary"
xcrun dwarfdump --uuid "$binary"
