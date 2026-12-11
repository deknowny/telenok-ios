load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library", "swift_test")

# The chat feed's pure part (S2a, task t-telenok-ui-s2a-messages): which drawer a message goes to, decided on the core's
# data contract (K1, TlkModel), and the photo bubble's arithmetic, one-to-one with the chat's own bubble (OD-345).
# Foundation and Core Graphics only, Swift 6 language mode, host-tested. Its manual is TlkFeedMedia/CLAUDE.md.
swift_library(
    name = "TlkFeedCore",
    module_name = "TlkFeedCore",
    srcs = glob([
        "Sources/**/*.swift",
    ]),
    copts = [
        "-swift-version",
        "6",
        "-warnings-as-errors",
    ],
    deps = [
        "//submodules/TlkModel:TlkModel",
    ],
    visibility = [
        "//visibility:public",
    ],
)

# Host (macOS) test: `./build-input/bazel-9.2.0-darwin-arm64 test //submodules/TlkFeedCore:TlkFeedCoreTests`.
swift_test(
    name = "TlkFeedCoreTests",
    srcs = glob([
        "Tests/**/*.swift",
    ]),
    copts = [
        "-swift-version",
        "6",
        "-warnings-as-errors",
    ],
    deps = [
        ":TlkFeedCore",
        "//submodules/TlkModel:TlkModel",
    ],
)
