#!/bin/bash
set -euo pipefail

control=$1
stage=$(mktemp -d)
cp "$control/Package.swift" "$stage/"
for module in TlkRing TlkMotion TlkMicGesture TlkSlider; do
  mkdir "$stage/$module"
  cp -R "submodules/$module/Model" "submodules/$module/Tests" "$stage/$module/"
done
/usr/bin/time -p swift test --package-path "$stage" --jobs 2 -Xswiftc -warnings-as-errors
