load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library", "swift_test")

# Telenok's GIF → MP4 conversion instead of TGGifConverter
# (LegacyComponents, plan O3.4; docs/tlk-gif-video.md): ImageIO frames into AVAssetWriter H.264,
# the old size and frame-delay rules. System frameworks only, Swift 6 language mode, tested on the Mac host.
swift_library(
    name = "TlkGifVideo",
    module_name = "TlkGifVideo",
    srcs = glob([
        "Model/**/*.swift",
    ]),
    copts = [
        "-swift-version",
        "6",
        "-warnings-as-errors",
        # The macOS 27 host SDK deprecates AVAssetWriterInput/PixelBufferAdaptor; the iOS target does not.
        "-Wwarning",
        "DeprecatedDeclaration",
    ],
    visibility = [
        "//visibility:public",
    ],
)

# Host (macOS) test: `./build-input/bazel-9.2.0-darwin-arm64 test //submodules/TlkGifVideo:TlkGifVideoTests`.
swift_test(
    name = "TlkGifVideoTests",
    srcs = glob([
        "Tests/**/*.swift",
    ]),
    copts = [
        "-swift-version",
        "6",
        "-warnings-as-errors",
    ],
    deps = [
        ":TlkGifVideo",
    ],
)
