#!/bin/zsh
set -euo pipefail

fixture_dir="${0:A:h}"
app_dir="$fixture_dir/VoiceOverFixture.app"
sdk_path="$(xcrun --sdk iphonesimulator --show-sdk-path)"

mkdir -p "$app_dir"
cp "$fixture_dir/Info.plist" "$app_dir/Info.plist"
xcrun --sdk iphonesimulator swiftc \
    -parse-as-library \
    -module-name VoiceOverFixture \
    -module-cache-path "$fixture_dir/.module-cache" \
    -sdk "$sdk_path" \
    -target arm64-apple-ios17.0-simulator \
    "$fixture_dir/VoiceOverFixture.swift" \
    -o "$app_dir/VoiceOverFixture"
codesign --force --sign - "$app_dir"
print -r -- "$app_dir"
