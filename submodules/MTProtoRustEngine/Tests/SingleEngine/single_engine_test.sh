#!/bin/bash
# OD-342: every network runs only mthell. Pins, in the sources the app is built from, that the
# transport choice has no switch and no fallback: the app always passes mthell's factory, a factory
# always yields its engine (types carry the Tlk prefix since uniq B, OD-349), and since plan 1.1 step 1 every process (the app extensions too) must pass a
# factory, so MtProtoKit's transport carries no network. Arguments: Network.swift NetworkEngine.swift
# RustNetworkEngine.swift, then files among which AppDelegate.swift.
set -u
network="$1"
protocol="$2"
factory="$3"
shift 3
app=""
for file in "$@"; do
  case "$file" in
    */AppDelegate.swift) app="$file" ;;
  esac
done
failures=0
if [ -z "$app" ]; then
  echo "FAIL: no AppDelegate.swift among the arguments" >&2
  exit 1
fi

fail() {
  echo "FAIL: $*" >&2
  failures=$((failures + 1))
}

has() {
  grep -q -F -- "$2" "$1"
}

count() {
  grep -c -F -- "$2" "$1"
}

# Type and module names are not pinned: every uniq pass renames them (OD-349, opaque names from
# telenok-scripts/uniq/salt.txt). They are read from the sources instead: the factory protocol is the
# protocol whose requirement is makeEngine(context:), the account and engine types are that requirement's
# parameter and result, and mthell's factory is the type in RustNetworkEngine.swift conforming to it.
ident='[A-Za-z_][A-Za-z0-9_]*'
requirement="$(grep -E "^[[:space:]]+func makeEngine\(context: $ident\) -> $ident\??[[:space:]]*$" "$protocol" | head -n 1)"
account="$(printf '%s\n' "$requirement" | sed -n -E 's/.*makeEngine\(context: ([A-Za-z_][A-Za-z0-9_]*)\).*/\1/p')"
engine="$(printf '%s\n' "$requirement" | sed -n -E 's/.*\) -> ([A-Za-z_][A-Za-z0-9_]*)\??[[:space:]]*$/\1/p')"
factory_protocol="$(awk '
  /^(public )?protocol [A-Za-z_][A-Za-z0-9_]*/ { name = $0; sub(/^(public )?protocol /, "", name); sub(/[^A-Za-z0-9_].*$/, "", name) }
  /^[[:space:]]+func makeEngine\(context: / { print name; exit }
' "$protocol")"
if [ -z "$requirement" ] || [ -z "$account" ] || [ -z "$engine" ] || [ -z "$factory_protocol" ]; then
  echo "FAIL: no factory protocol with a makeEngine(context:) requirement in $protocol" >&2
  exit 1
fi
factory_type="$(sed -n -E "s/^public (final class|class|struct) ($ident): $factory_protocol([ ,{].*)?$/\2/p" "$factory" | head -n 1)"
if [ -z "$factory_type" ]; then
  echo "FAIL: no public type conforming to $factory_protocol in $factory" >&2
  exit 1
fi

# The app passes mthell's factory and nothing chooses another engine or library.
grep -q -E "networkEngineFactory: ($ident\.)?$factory_type\(\)" "$app" || fail "AppDelegate does not pass mthell's factory"
for word in "MTProtoRustEngine." "RustLibrar" "FirstAnswerWatchdog" "NetworkEngineSettings" "TELENOK_NETWORK_ENGINE" "TELENOK_MTHELL_FAIL"; do
  if has "$app" "$word"; then fail "AppDelegate still has $word"; fi
done

# A factory always yields an engine: no optional result, no WEB-proxy hand-off to MtProtoKit.
has "$protocol" "func makeEngine(context: $account) -> $engine" || fail "NetworkEngineFactory.makeEngine is not non-optional"
if has "$protocol" "func makeEngine(context: $account) -> $engine?"; then fail "NetworkEngineFactory.makeEngine is optional"; fi
if has "$protocol" "supportsWebProxy"; then fail "NetworkEngineFactory still hands WEB proxies to MtProtoKit"; fi
has "$factory" "public func makeEngine(context: $account) -> $engine {" || fail "mthell's factory is not non-optional"
if has "$factory" "isAppExtension"; then fail "mthell's factory still declines for extensions"; fi

# Every process passes a factory (no optional, no default: the compiler makes each extension pass one),
# and MtProtoKit's transport is made nowhere.
grep -q -E "public let networkEngineFactory: $factory_protocol[[:space:]]*$" "$network" || fail "NetworkInitializationArguments has no factory"
if has "$network" "networkEngineFactory: $factory_protocol?"; then fail "the factory is optional again"; fi
if has "$network" "networkEngineFactory: $factory_protocol = "; then fail "the factory has a default again"; fi
if has "$network" "MtProtoKitEngine"; then fail "Network.swift still makes MtProtoKit's transport"; fi
# Plan 1.1 step 3: the network core is off MtProtoKit (the account context in place of MTContext).
for file in "$network" "$protocol" "$factory"; do
  if has "$file" "import MtProtoKit"; then fail "$file still imports MtProtoKit"; fi
  if has "$file" "MTContext("; then fail "$file still makes an MTContext"; fi
done
grep -q -E "func resolveNetworkEngine\(accountId: $ident, context: $account, factory: $factory_protocol\) -> $engine \{" "$network" || fail "resolveNetworkEngine takes an optional factory"
has "$network" "let engine = factory.makeEngine(context: context)" || fail "resolveNetworkEngine does not take the factory's engine as is"

# No switch, kill switch or local health fallback anywhere in the network.
for word in "SwitchingNetworkEngine" "switchEngine(" "disableRustEngine" "mtproto_engine_rust_disabled" "NetworkLivenessMonitor" "NetworkEngineInputs" "rustDisabledReason"; do
  if has "$network" "$word"; then fail "Network.swift still has $word"; fi
done

if [ "$failures" -ne 0 ]; then
  echo "$failures failure(s)" >&2
  exit 1
fi
echo "OK: every network runs only mthell"
