load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library", "swift_test")

# The traffic counters of Settings → Data and Storage → Network Usage in Swift, in place of MtProtoKit's
# MTNetworkUsageManager and MTNetworkUsageCalculationInfo (OD-342, plan 1.1 step 3; the map:
# the migration notes). Foundation only, a leaf: TelegramCore and MTProtoRustEngine count with it.
swift_library(
    name = "TlkNetworkUsage",
    module_name = "TlkNetworkUsage",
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

# Host (macOS) test: `./build-input/bazel-9.2.0-darwin-arm64 test //submodules/TlkNetworkUsage:TlkNetworkUsageTests`.
swift_test(
    name = "TlkNetworkUsageTests",
    srcs = glob([
        "Tests/**/*.swift",
    ]),
    copts = [
        "-swift-version",
        "6",
    ],
    deps = [
        ":TlkNetworkUsage",
    ],
)
