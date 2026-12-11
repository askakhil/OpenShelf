#!/bin/sh
# Builds the Finder right-click extension and embeds it in OpenShelf.app.
set -eu

app="${1:?usage: finder-extension.sh <OpenShelf.app> <sdk> <arch>}"
sdk="${2:?}"
arch="${3:?}"
src="$(dirname "$0")/../FinderExtension"
ext="$app/Contents/PlugIns/FinderExtension.appex"

rm -rf "$ext"
mkdir -p "$ext/Contents/MacOS"
swiftc -sdk "$sdk" -swift-version 6 -parse-as-library -O -application-extension \
    -module-name FinderExtension -target "$arch-apple-macosx14.0" \
    -Xlinker -e -Xlinker _NSExtensionMain \
    "$src/FinderSync.swift" -framework FinderSync -o "$ext/Contents/MacOS/FinderExtension"
cp "$src/Info.plist" "$ext/Contents/Info.plist"
