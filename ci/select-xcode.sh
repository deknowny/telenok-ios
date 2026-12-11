#!/bin/bash
set -euo pipefail
version=$(jq -er .xcode versions.json)
developer="/Applications/Xcode_${version}.app/Contents/Developer"
test "$(uname -m)" = arm64
test -d "$developer"
xcode=$(DEVELOPER_DIR="$developer" xcodebuild -version)
test "${xcode%%$'\n'*}" = "Xcode $version"
if test "$version" = "27.1"; then
  test "${xcode##*$'\n'}" = "Build version 27A9275"
fi
DEVELOPER_DIR="$developer" xcodebuild -version
DEVELOPER_DIR="$developer" xcrun --sdk iphonesimulator --show-sdk-version
printf 'DEVELOPER_DIR=%s\n' "$developer" >> "$GITHUB_ENV"
df -h .
