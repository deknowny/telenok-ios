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

stage=$(mktemp -d)
unzip -q bazel-bin/Telegram/Telegram.ipa -d "$stage"
app="$stage/Payload/Telenok.app"
test -f "$app/Telenok"
if test -x third-party/mthell-engine/verify-link.sh; then
  third-party/mthell-engine/verify-link.sh "$app/Frameworks/TelegramUIFramework.framework/TelegramUIFramework"
fi
runtime="com.apple.CoreSimulator.SimRuntime.iOS-$(jq -er .xcode versions.json | tr '\.' '-')"
device=$(xcrun simctl list devices available --json | jq -er --arg runtime "$runtime" '
  [.devices[$runtime][] |
   select(.name | startswith("iPhone"))] | first.udid')
xcrun simctl boot "$device"
xcrun simctl bootstatus "$device" -b
xcrun simctl install "$device" "$app"
bundle=$(jq -er .bundle_id "$control/configuration.json")
pid=$(xcrun simctl launch "$device" "$bundle" --ui-test | awk '{print $NF}')
sleep 5
xcrun simctl spawn "$device" launchctl list | awk -v pid="$pid" '$1 == pid {found=1} END {exit !found}'
