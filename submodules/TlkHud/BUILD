load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library", "swift_test")

# The rules of the app's status HUDs (OverlayStatusController: the loading spinner, the done checkmark, the shield /
# generic / star toasts) in Telenok's own code (objc-audit stage 3, group 1, OD-349): the animation constants, the
# checkmark's frame-by-frame motion, the arc and checkmark geometry, the toast's layout and the shield's outline.
# Ported from telenok-main's ObjC OverlayStatusController/Impl @591d0d8f40 (ProgressSpinnerView.m, ProgressWindow.m,
# ProxyWindow.m) with the same constants. Foundation + CoreGraphics, Swift 6 language mode, tested on the Mac host.
swift_library(
    name = "TlkHud",
    module_name = "TlkHud",
    srcs = glob([
        "Core/**/*.swift",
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

# Host (macOS) test: `./build-input/bazel-9.2.0-darwin-arm64 test //submodules/TlkHud:TlkHudTests`. The expected
# values are the removed ObjC code's literals and arithmetic (float literals promoted to double, as clang did).
swift_test(
    name = "TlkHudTests",
    srcs = glob([
        "Tests/**/*.swift",
    ]),
    copts = [
        "-swift-version",
        "6",
        "-warnings-as-errors",
    ],
    deps = [
        ":TlkHud",
    ],
)
