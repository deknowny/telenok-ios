load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library", "swift_test")

# Telenok's own camera (group 15, OD-349/OD-350: the story editor and its camera in our code). Core: the capture
# decisions (which lens, format limits, frame rate, zoom, exposure, flash, the recording's start, end and sound,
# placeholders, the microphone level) on Foundation and Core Graphics only, Swift 6 language mode, tested on the Mac
# host. Capture: AVFoundation applying them behind the Camera module's CameraImpl/CameraProtocol.
swift_library(
    name = "TlkLens",
    module_name = "TlkLens",
    srcs = glob([
        "Core/**/*.swift",
    ]),
    copts = [
        "-swift-version",
        "6",
        "-warnings-as-errors",
    ],
    visibility = [
        "//visibility:public",
    ],
)

swift_library(
    name = "TlkLensCapture",
    module_name = "TlkLensCapture",
    srcs = glob([
        "Capture/**/*.swift",
    ]),
    copts = [
        "-warnings-as-errors",
    ],
    deps = [
        ":TlkLens",
        "//submodules/AppBundle",
        "//submodules/Camera",
        "//submodules/Display:Display",
        "//submodules/SSignalKit/SwiftSignalKit:SwiftSignalKit",
        "//submodules/Utils/DeviceModel",
    ],
    visibility = [
        "//visibility:public",
    ],
)

# Host (macOS) test: `./build-input/bazel-9.2.0-darwin-arm64 test //submodules/TlkLens:TlkLensTests`.
swift_test(
    name = "TlkLensTests",
    srcs = glob([
        "Tests/**/*.swift",
    ]),
    copts = [
        "-swift-version",
        "6",
        "-warnings-as-errors",
    ],
    deps = [
        ":TlkLens",
    ],
)
