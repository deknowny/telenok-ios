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
launch=$(xcrun simctl launch "$device" "$bundle" --ui-test)
printf '%s\n' "$launch"
pid=${launch##* }
[[ "$pid" =~ ^[0-9]+$ ]]
sleep 5
# Simulator apps are host processes. launchctl's default domain need not
# include applications launched by SpringBoard.
if ! ps -p "$pid" -o pid=,state=,comm= | awk '$2 !~ /^Z/ && $1 > 0 {print; found=1} END {exit !found}'; then
  xcrun simctl spawn "$device" log show --last 2m --style compact \
    --predicate 'process == "Telenok"' | tail -60 || true
  echo "Telenok exited during the simulator smoke test" >&2
  exit 1
fi
