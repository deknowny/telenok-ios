load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library", "swift_test")

# Telenok's video conversion presets instead of TGMediaVideoConverter's arithmetic
# (LegacyComponents, plan O3.4; docs/tlk-video-preset.md): output size, bitrates, estimated file size,
# best preset for a source, the gallery video file hash. Foundation/CoreGraphics/CryptoKit, Swift 6, host-tested.
swift_library(
    name = "TlkVideoPreset",
    module_name = "TlkVideoPreset",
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

# Host (macOS) test: `./build-input/bazel-9.2.0-darwin-arm64 test //submodules/TlkVideoPreset:TlkVideoPresetTests`.
swift_test(
    name = "TlkVideoPresetTests",
    srcs = glob([
        "Tests/**/*.swift",
    ]),
    copts = [
        "-swift-version",
        "6",
        "-warnings-as-errors",
    ],
    deps = [
        ":TlkVideoPreset",
    ],
)
