load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library", "swift_test")

# JPEG encoding in Swift in place of mozjpeg (the photo's progressive JPEG, the mini thumbnail's baseline one),
# byte for byte with the stock; Foundation only, so it is tested on the Mac host.
swift_library(
    name = "TlkJpeg",
    module_name = "TlkJpeg",
    srcs = glob([
        "Jpeg/Sources/**/*.swift",
    ]),
    visibility = [
        "//visibility:public",
    ],
)

# Host (macOS) test against the stock's output, run by telenok-scripts/citrus/build.sh host-tests.
swift_test(
    name = "TlkJpegTests",
    srcs = glob([
        "Jpeg/Tests/**/*.swift",
    ]),
    deps = [
        ":TlkJpeg",
    ],
)

swift_library(
    name = "ImageCompression",
    module_name = "Nilobepo",
    srcs = glob([
        "Sources/**/*.swift",
    ]),
    copts = [
        "-warnings-as-errors",
    ],
    deps = [
        ":TlkJpeg",
    ],
    visibility = [
        "//visibility:public",
    ],
)
