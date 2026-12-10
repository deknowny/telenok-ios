load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library", "swift_test")

# Raise to listen for voice messages (ObjC→Swift stage 2, plan 1.6: the activator of the removed
# RaiseToListen/Impl is Swift here; the private CoreMotion raise gesture is created through the runtime as before).
swift_library(
    name = "RaiseToListen",
    module_name = "Tagobafa",
    srcs = glob([
        "Sources/**/*.swift",
    ]),
    copts = [
        "-warnings-as-errors",
    ],
    deps = [
        "//submodules/DeviceProximity:DeviceProximity",
    ],
    visibility = [
        "//visibility:public",
    ],
)

# Host (macOS) test, run by telenok-scripts/citrus/build.sh host-tests: the activator's states with a fake sensor
# and a fake gesture.
swift_test(
    name = "RaiseToListenTests",
    srcs = glob([
        "Tests/**/*.swift",
    ]),
    deps = [
        ":RaiseToListen",
        "//submodules/DeviceProximity:DeviceProximity",
    ],
)
