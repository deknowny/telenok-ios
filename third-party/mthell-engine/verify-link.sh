#!/bin/sh
# Checks a linked, unstripped Mach-O (TelegramUIFramework of a debug_sim_arm64 build) for mthell:
#   1. all 43 entry points linked under mthell's prefixed names, and none of another MTProto engine (OD-342);
#   2. one Rust std/core/alloc for every Rust library in the app (mthell, tlottie, telenok-relay, ...);
#   3. ARMv8 AES instructions in mthell's own AES (IGE/CTR) code.
set -eu
BIN="${1:?usage: verify-link.sh <Mach-O binary>}"
SYMS="$(mktemp)"
trap 'rm -f "$SYMS"' EXIT
status=0
mthell=$(nm -U "$BIN" | awk '{print $NF}' | grep -c '^_mthell_mt_' || true)
other=$(nm -U "$BIN" | awk '{print $NF}' | grep -c '^_mt_\(engine\|session\|stream\|buffer\)_' || true)
if [ "$mthell" = "43" ]; then echo "ok: 43 mthell_mt_* entry points"; else echo "FAIL: $mthell mthell_mt_* entry points"; status=1; fi
if [ "$other" = "0" ]; then echo "ok: no other MTProto engine"; else echo "FAIL: $other mt_* entry points of another engine"; status=1; fi
nm "$BIN" | awk '{print $NF}' | grep '^__R' > "$SYMS" || true
if [ ! -s "$SYMS" ]; then
  echo "FAIL: no Rust symbols in $BIN (stripped binary?)"
  exit 1
fi
for crate in 4core 5alloc 3std; do
  copies=$(grep -oE "Cs[0-9A-Za-z]{1,13}_${crate}[0-9]" "$SYMS" | sed -E 's/[0-9]$//' | sort -u | wc -l | tr -d ' ')
  if [ "$copies" = "1" ]; then echo "ok: one ${crate#?}"; else echo "FAIL: $copies copies of ${crate#?}"; status=1; fi
done
aes=$(otool -arch arm64 -tV "$BIN" | awk '/^[^ \t0-9].*:$/ { current = $0; next } /\t(aese|aesd)\./ { if (current ~ /6mthell6crypto3aes/) n++ } END { print n + 0 }')
if [ "$aes" -gt 0 ]; then echo "ok: $aes ARMv8 AES instructions in mthell::crypto::aes"; else echo "FAIL: no aese/aesd in mthell::crypto::aes"; status=1; fi
exit $status
