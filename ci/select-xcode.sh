#!/bin/bash
set -euo pipefail
version=$(jq -er .xcode versions.json)
developer="/Applications/Xcode_${version}.app/Contents/Developer"
test "$(uname -m)" = arm64
test -d "$developer"
test "$(DEVELOPER_DIR="$developer" xcodebuild -version | head -1)" = "Xcode $version"
DEVELOPER_DIR="$developer" xcodebuild -version
DEVELOPER_DIR="$developer" xcrun --sdk iphonesimulator --show-sdk-version
printf 'DEVELOPER_DIR=%s\n' "$developer" >> "$GITHUB_ENV"
df -h .
