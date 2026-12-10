load("@build_bazel_rules_swift//swift:swift.bzl", "swift_binary", "swift_library", "swift_test")

# Calls through Telenok's relay (Q-332, OD-271; docs/calls-relay.md): the setting, the local TURN
# endpoint (third-party/telenok-relay) and its WebSocket (URLSessionWebSocketTask). Foundation only, so
# the stand harness below builds for macOS with the same code the app runs.
swift_library(
    name = "TelenokCallRelay",
    module_name = "TelenokCallRelay",
    srcs = glob([
        "Sources/**/*.swift",
    ]),
    copts = [
        "-warnings-as-errors",
    ],
    deps = [
        "//third-party/telenok-relay:TelenokRelayFFI",
    ],
    visibility = [
        "//visibility:public",
    ],
)

# Stand harness (macOS host): the app's tunnel as a process, for tgcalls_cli --mode turn.
#   telenok_call_relay_cli <ws url> <token file> <dest ip:port>...
swift_binary(
    name = "telenok_call_relay_cli",
    srcs = ["cli/main.swift"],
    deps = [":TelenokCallRelay"],
)

# Host (macOS) test of the path rules (TelenokCallRelayDecision): `./build-input/bazel-9.2.0-darwin-arm64 test
# //submodules/TelenokCallRelay:TelenokCallRelayTests`.
swift_test(
    name = "TelenokCallRelayTests",
    srcs = glob([
        "Tests/**/*.swift",
    ]),
    copts = [
        "-warnings-as-errors",
    ],
    deps = [
        ":TelenokCallRelay",
    ],
)
