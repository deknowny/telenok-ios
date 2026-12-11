#!/bin/bash
set -euo pipefail
config=$1
/usr/bin/time -p python3 build-system/Make/Make.py query \
  --configurationPath="$config" --xcodeManagedCodesigning \
  --queryArgs=//submodules/TlkRing:TlkRingTests >/dev/null
bazel_version=$(jq -er '.bazel | split(":")[0]' versions.json)
/usr/bin/time -p "build-input/bazel-$bazel_version-darwin-arm64" test \
  --jobs=2 --local_resources=memory=4096 --test_output=errors \
  //submodules/TlkRing:TlkRingTests \
  //submodules/TlkMotion:TlkMotionTests \
  //submodules/TlkMicGesture:TlkMicGestureTests \
  //submodules/TlkSlider:TlkSliderTests
