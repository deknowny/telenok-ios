load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library", "swift_test")

# Still-image decoding on ImageIO in place of libwebp's and mozjpeg's decoders (C audit 2, stage M1). Foundation,
# Core Graphics and ImageIO only, so it is tested on the Mac host.
swift_library(
    name = "TlkImageDecode",
    module_name = "TlkImageDecode",
    srcs = glob([
        "Sources/**/*.swift",
    ]),
    visibility = [
        "//visibility:public",
    ],
)

# Host (macOS) test, run by telenok-scripts/citrus/build.sh host-tests.
swift_test(
    name = "TlkImageDecodeTests",
    srcs = glob([
        "Tests/**/*.swift",
    ]),
    deps = [
        ":TlkImageDecode",
    ],
)
