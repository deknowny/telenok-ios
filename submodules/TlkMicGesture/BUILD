load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library", "swift_test")

# Telenok's chat microphone press in numbers instead of TGModernConversationInputMicButton's (LegacyComponents,
# plan O3, group 13): drag to cancel / lock, release decisions, the lock panel, the blob's easing.
# CoreGraphics only, Swift 6, host-tested.
swift_library(
    name = "TlkMicGesture",
    module_name = "TlkMicGesture",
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

# Host (macOS) test: `./build-input/bazel-9.2.0-darwin-arm64 test //submodules/TlkMicGesture:TlkMicGestureTests`.
swift_test(
    name = "TlkMicGestureTests",
    srcs = glob([
        "Tests/**/*.swift",
    ]),
    copts = [
        "-swift-version",
        "6",
        "-warnings-as-errors",
    ],
    deps = [
        ":TlkMicGesture",
    ],
)
