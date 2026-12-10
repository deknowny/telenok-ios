load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library", "swift_test")

swift_library(
    name = "Camera",
    module_name = "Bimozis",
    srcs = glob([
        "Sources/**/*.swift",
    ]),
    copts = [
        "-warnings-as-errors",
    ],
    deps = [
        "//submodules/SSignalKit/SwiftSignalKit:SwiftSignalKit",
        "//submodules/Utils/DeviceModel",
    ],
    visibility = [
        "//visibility:public",
    ],
)

swift_test(
    name = "CameraTests",
    srcs = [
        "Sources/CameraCaptureMode.swift",
        "Sources/CameraCaptureModeChange.swift",
        "Sources/CameraVideoOrientation.swift",
        "Tests/CameraCaptureModeTests.swift",
        "Tests/CameraCaptureModeChangeTests.swift",
        "Tests/CameraVideoOrientationTests.swift",
    ],
    copts = [
        "-warnings-as-errors",
    ],
)
