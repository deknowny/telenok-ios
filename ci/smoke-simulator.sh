#!/bin/bash
set -euo pipefail

control=$1
stage=$(mktemp -d)
unzip -q bazel-bin/Telegram/Telegram.ipa -d "$stage"
app="$stage/Payload/Telenok.app"
test -f "$app/Telenok"
test -z "$(find "$app" -name embedded.mobileprovision -print)"
signature=$(codesign -dv --verbose=4 "$app" 2>&1 || true)
test -z "$(printf '%s\n' "$signature" | grep '^Authority=' || true)"

# The engine can be linked into the app or a framework as the graph evolves.
# The release asset is separately checked against every declared ABI symbol.
symbols="$stage/linked-symbols.txt"
xcrun nm -U -j "$app/Telenok" > "$symbols"
for framework in "$app"/Frameworks/*.framework; do
  name=$(basename "$framework" .framework)
  xcrun nm -U -j "$framework/$name" >> "$symbols"
done
grep -qx _mthell_mt_engine_abi_version "$symbols"
grep -qx _mthell_mt_engine_create "$symbols"

runtime="com.apple.CoreSimulator.SimRuntime.iOS-$(jq -er .xcode versions.json | tr . -)"
device=$(xcrun simctl list devices available --json | jq -er --arg runtime "$runtime" '
  [.devices[$runtime][] | select(.name | startswith("iPhone"))] | first.udid')
xcrun simctl boot "$device"
xcrun simctl bootstatus "$device" -b
xcrun simctl install "$device" "$app"
bundle=$(jq -er .bundle_id "$control/configuration.json")
pid=$(xcrun simctl launch "$device" "$bundle" --ui-test | awk '{print $NF}')
sleep 5
xcrun simctl spawn "$device" launchctl list | awk -v pid="$pid" '$1 == pid {found=1} END {exit !found}'
