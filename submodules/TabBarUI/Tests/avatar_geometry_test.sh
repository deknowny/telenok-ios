#!/bin/sh
# The tab bar's profile picture as in 1.0.100041 (owner hub 16181): at rest it fills the 56 pt key, 4 pt from the rim
# in the profile chip; selected it is 48 (k - 8). ed18258783 shrank it silently to the icons' size; this guards it.
set -eu
f="$1"
fail() { echo "FAIL: $1"; exit 1; }
grep -q 'key: 56.0' "$f" || fail "the key is not 56 pt"
grep -q 'side = isSelected ? k - 8.0 : k' "$f" || fail "at rest the picture does not fill the key (56), selected not 48"
grep -q 'CGRect(x: width - 4.0 - side, y: (k - side) / 2.0, width: side, height: side)' "$f" || fail "the picture is not 4 pt from the rim"
if grep -q 'telenokTabBarPictureChipSide' "$f"; then fail "the icons-size picture (ed18258783) is back"; fi
echo "OK: tab bar picture 56x56 at rest, 4 pt from the rim, 48 selected"
