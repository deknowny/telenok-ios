load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library", "swift_test")

# The proximity sensor for voice playback and calls (ObjC→Swift stage 2, plan 1.6: replaces DeviceProximityManager.m
# and DeviceProximityBag.m with the same Swift API). UIKit behind canImport, so the subscription logic is tested on
# the Mac host with a fake sensor.
swift_library(
    name = "DeviceProximity",
    module_name = "Bidudu",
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
    name = "DeviceProximityTests",
    srcs = glob([
        "Tests/**/*.swift",
    ]),
    deps = [
        ":DeviceProximity",
    ],
)
