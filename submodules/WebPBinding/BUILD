load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library", "swift_test")

# Our WebP encoder in Swift (VP8 key frame + lossless alpha), Foundation only: replaces libwebp's encoder, the last
# part of libwebp in the app. Tested on the Mac host against ImageIO's decoder.
swift_library(
    name = "WebPEncoder",
    module_name = "TlkWebPEncoder",
    srcs = glob([
        "Core/**/*.swift",
    ]),
    visibility = [
        "//visibility:public",
    ],
)

# `WebP.convert(fromWebP:)` / `WebP.convert(toWebP:quality:)` as before: decoding on ImageIO (TlkImageDecode),
# encoding on TlkWebPEncoder.
swift_library(
    name = "WebPBinding",
    module_name = "Godililoz",
    srcs = glob([
        "Sources/**/*.swift",
    ]),
    deps = [
        ":WebPEncoder",
        "//submodules/TlkImageDecode:TlkImageDecode",
    ],
    visibility = [
        "//visibility:public",
    ],
)

# Host (macOS) test, run by telenok-scripts/citrus/build.sh host-tests.
swift_test(
    name = "WebPEncoderTests",
    srcs = glob([
        "Tests/**/*.swift",
    ]),
    deps = [
        ":WebPEncoder",
    ],
)
