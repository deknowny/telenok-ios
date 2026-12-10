load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library", "swift_test")

# MIME type <-> file extension tables of shared and imported files (ObjC->Swift stage 2, plan 1.6: replaces
# TGMimeTypeMap.m with a Swift enum of the same name and methods). Foundation only, so it is tested on the Mac host.
swift_library(
    name = "MimeTypes",
    module_name = "Zamusi",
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

# Host (macOS) test, run by telenok-scripts/citrus/build.sh host-tests.
swift_test(
    name = "MimeTypesTests",
    srcs = glob([
        "Tests/**/*.swift",
    ]),
    deps = [
        ":MimeTypes",
    ],
)
