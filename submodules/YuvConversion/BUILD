load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library", "swift_test")

# YUVA frames of the animation caches and call video's I420 -> NV12, on vImage (C audit 2, stage M1: replaces the
# Objective-C YUV.m and the libyuv binding). Foundation and Accelerate only, so it is tested on the Mac host.
swift_library(
    name = "YuvConversion",
    module_name = "YuvConversion",
    srcs = glob([
        "Sources/**/*.swift",
    ]),
    visibility = [
        "//visibility:public",
    ],
)

# Host (macOS) test, run by telenok-scripts/citrus/build.sh host-tests.
swift_test(
    name = "YuvConversionTests",
    srcs = glob([
        "Tests/**/*.swift",
    ]),
    deps = [
        ":YuvConversion",
    ],
)
