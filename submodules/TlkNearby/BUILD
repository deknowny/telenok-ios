load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library", "swift_test")

# Messages without internet through phones nearby (OD-355, garvis docs/telenok/offline-relay.md): the switch, this
# device's node id, the relay's day ledger, the neighbour table and the advert both radios carry. Foundation only, a
# leaf: the engine wrapper (MTHellEngine, RustNearbyLink) and the UI (chat list notice, the sheet, Data and Storage)
# both read it.
swift_library(
    name = "TlkNearby",
    module_name = "TlkNearby",
    srcs = glob([
        "Sources/**/*.swift",
    ]),
    copts = [
        "-warnings-as-errors",
    ],
    visibility = [
        "//visibility:public",
    ],
)

# Host (macOS) test: `./build-input/bazel-9.2.0-darwin-arm64 test //submodules/TlkNearby:TlkNearbyTests`.
swift_test(
    name = "TlkNearbyTests",
    srcs = glob([
        "Tests/**/*.swift",
    ]),
    deps = [
        ":TlkNearby",
    ],
)
