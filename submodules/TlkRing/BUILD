load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library", "swift_test")

# Telenok's own call screens (S5, the UI plan's variant B; docs/tlk-ring.md): what the call log row says and where its
# parts sit, and what the call screen shows at each stage. Foundation and Core Graphics only, Swift 6 language mode,
# so it is tested on the Mac host. Signaling and media are not here (the call engine's business).
swift_library(
    name = "TlkRing",
    module_name = "TlkRing",
    srcs = glob([
        "Model/**/*.swift",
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

# Host (macOS) test: `./build-input/bazel-9.2.0-darwin-arm64 test //submodules/TlkRing:TlkRingTests`.
swift_test(
    name = "TlkRingTests",
    srcs = glob([
        "Tests/**/*.swift",
    ]),
    copts = [
        "-swift-version",
        "6",
        "-warnings-as-errors",
    ],
    deps = [
        ":TlkRing",
    ],
)
