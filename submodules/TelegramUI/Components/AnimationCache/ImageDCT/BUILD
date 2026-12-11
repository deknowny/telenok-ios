
load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library", "swift_test")

# The YUVA planes and the delta-frame arithmetic in Swift on vImage (replaced the core's YuvConversion.m);
# Foundation and Accelerate only, so it is tested on the Mac host.
swift_library(
    name = "ImageDCTYuv",
    module_name = "ImageDCTYuv",
    srcs = glob([
        "Yuv/**/*.swift",
    ]),
    visibility = [
        "//visibility:private",
    ],
)

# Host (macOS) test, run by telenok-scripts/citrus/build.sh host-tests.
swift_test(
    name = "ImageDCTYuvTests",
    srcs = glob([
        "Tests/**/*.swift",
    ]),
    deps = [
        ":ImageDCTYuv",
    ],
)

# The animation cache's DCT in Swift (tables, 8x8 key-frame and 4x4 delta transforms, bit for bit with the
# stock arm64 path; replaced DCT.cpp/DCT_Neon.c/DCT_C.c), with the YUV helpers re-exported (the module keeps the
# name its importers use). Foundation only, so it is tested on the Mac host.
swift_library(
    name = "ImageDCT",
    module_name = "Zulidog",
    srcs = glob([
        "Swift/**/*.swift",
    ]),
    deps = [
        ":ImageDCTYuv",
    ],
    visibility = [
        "//visibility:public",
    ],
)

# Host (macOS) test against the stock's outputs, run by telenok-scripts/citrus/build.sh host-tests.
swift_test(
    name = "ImageDCTTests",
    srcs = glob([
        "DctTests/**/*.swift",
    ]),
    deps = [
        ":ImageDCT",
    ],
)
