load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library", "swift_test")

# Telenok's own value animations instead of POP (LegacyComponents, plan O3.2; docs/tlk-motion.md): timing curves and
# POP's spring over media time. Foundation only, Swift 6 language mode, so it is tested on the Mac host.
swift_library(
    name = "TlkMotion",
    module_name = "TlkMotion",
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

# The animations on objects (tlk_add/tlk_removeAnimation on NSObject) and the display link that runs them.
swift_library(
    name = "TlkMotionUI",
    module_name = "TlkMotionUI",
    srcs = glob([
        "UI/**/*.swift",
    ]),
    copts = [
        "-warnings-as-errors",
    ],
    deps = [
        ":TlkMotion",
    ],
    visibility = [
        "//visibility:public",
    ],
)

# Host (macOS) test: `./build-input/bazel-9.2.0-darwin-arm64 test //submodules/TlkMotion:TlkMotionTests`.
swift_test(
    name = "TlkMotionTests",
    srcs = glob([
        "Tests/**/*.swift",
    ]),
    copts = [
        "-swift-version",
        "6",
        "-warnings-as-errors",
    ],
    deps = [
        ":TlkMotion",
    ],
)
