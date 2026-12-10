load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library", "swift_test")

# Thumbnail blurs, the passcode background's brightening and the screenshot cover effect on vImage (ObjC→Swift
# stage 2, plan 1.6: replaces FastBlur.m and ApplyScreenshotEffect.m with the same function names). Foundation and
# Accelerate (UIKit only for the screenshot effect, behind canImport), so it is tested on the Mac host.
swift_library(
    name = "FastBlur",
    module_name = "FastBlur",
    srcs = glob([
        "Sources/**/*.swift",
    ]),
    copts = [
        "-warnings-as-errors",
    ],
    visibility = [
        "//visibility:public",
    ],
)

# Host (macOS) test, run by telenok-scripts/citrus/build.sh host-tests. The expected buffers were produced by the
# removed C (FastBlur.m @e1544f03f7) on the same input.
swift_test(
    name = "FastBlurTests",
    srcs = glob([
        "Tests/**/*.swift",
    ]),
    deps = [
        ":FastBlur",
    ],
)
