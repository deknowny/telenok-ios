load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library", "swift_test")

# The data contract of Telenok's core (K1, docs/core-contract.md): Sendable models (account, peers, chats, messages,
# media references, call signals) and the async service protocols new screens are written against. Foundation only,
# Swift 6 language mode (strict concurrency), so it is tested on the Mac host.
swift_library(
    name = "TlkModel",
    module_name = "TlkModel",
    srcs = glob([
        "Sources/**/*.swift",
    ]),
    copts = [
        "-swift-version",
        "6",
        "-warnings-as-errors",
    ],
    visibility = [
        "//visibility:public",
    ],
)

# An in-memory implementation of the contract: host tests, screen previews, and the reference behaviour.
swift_library(
    name = "TlkFixtures",
    module_name = "TlkFixtures",
    srcs = glob([
        "Fixtures/**/*.swift",
    ]),
    copts = [
        "-swift-version",
        "6",
        "-warnings-as-errors",
    ],
    deps = [
        ":TlkModel",
    ],
    visibility = [
        "//visibility:public",
    ],
)

# Host (macOS) test: `./build-input/bazel-9.2.0-darwin-arm64 test //submodules/TlkModel:TlkModelTests`.
swift_test(
    name = "TlkModelTests",
    srcs = glob([
        "Tests/**/*.swift",
    ]),
    copts = [
        "-swift-version",
        "6",
        "-warnings-as-errors",
    ],
    deps = [
        ":TlkModel",
        ":TlkFixtures",
    ],
)
