#!/bin/bash
set -euo pipefail

control=$1
asset=$(jq -er .asset "$control/mthell.json")
url=$(jq -er .url "$control/mthell.json")
digest=$(jq -er .sha256 "$control/mthell.json")
headers=$(jq -er .headers_sha256 "$control/mthell.json")

actual_headers=$(find third-party/mthell-engine/include -type f | LC_ALL=C sort | xargs shasum -a 256 | shasum -a 256 | cut -d' ' -f1)
test "$actual_headers" = "$headers"
archive=third-party/mthell-engine/prebuilt/aarch64-apple-ios-sim/libmthell_engine_ffi.a
mkdir -p "$(dirname "$archive")"
curl --fail --silent --show-error --location --retry 3 "$url/$asset" --output "$archive"
printf '%s  %s\n' "$digest" "$archive" | shasum -a 256 --check
test "$(xcrun lipo -archs "$archive")" = arm64

df -h .
/usr/bin/time -lp python3 -u build-system/Make/Make.py \
  --bazelArguments="--jobs=2 --local_resources=memory=4096 --experimental_repository_cache_hardlinks --disk_cache= --remote_cache=" \
  build --unsignedSimulator --configurationPath="$control/configuration.json" \
  --configuration=debug_sim_arm64 --buildNumber=100000
df -h .
test -s bazel-bin/Telegram/Telegram.ipa

bazel_version=$(jq -er '.bazel | split(":")[0]' versions.json)
"build-input/bazel-$bazel_version-darwin-arm64" shutdown
