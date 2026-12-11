load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library", "swift_test")

# Telenok's own slider instead of TGPhotoEditorSliderView (LegacyComponents, plan O3.3; docs/tlk-slider.md):
# the value <-> knob position arithmetic. Foundation only, Swift 6 language mode, so it is tested on the Mac host.
swift_library(
    name = "TlkSlider",
    module_name = "TlkSlider",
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

# The control itself (UIKit drawing, gestures, haptics).
swift_library(
    name = "TlkSliderUI",
    module_name = "TlkSliderUI",
    srcs = glob([
        "UI/**/*.swift",
    ]),
    copts = [
        "-warnings-as-errors",
    ],
    deps = [
        ":TlkSlider",
    ],
    visibility = [
        "//visibility:public",
    ],
)

# Host (macOS) test: `./build-input/bazel-9.2.0-darwin-arm64 test //submodules/TlkSlider:TlkSliderTests`.
swift_test(
    name = "TlkSliderTests",
    srcs = glob([
        "Tests/**/*.swift",
    ]),
    copts = [
        "-swift-version",
        "6",
        "-warnings-as-errors",
    ],
    deps = [
        ":TlkSlider",
    ],
)
