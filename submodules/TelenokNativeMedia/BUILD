load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library", "swift_test")

# t-telenok-ios-media-no-ffmpeg: native (AVFoundation/VideoToolbox) replacements for ffmpeg uses, and the choice
# between the native path and the ffmpeg fallback. No -warnings-as-errors: copyCGImage is deprecated on the
# macOS the host test builds for, and its async replacement needs iOS 16 (the app supports iOS 15).
swift_library(
    name = "TelenokNativeMedia",
    module_name = "TelenokNativeMedia",
    srcs = glob(["Sources/**/*.swift"]),
    visibility = ["//visibility:public"],
)

# Host (macOS) test: container sniffing, the route choice, and a real frame from an MP4 the test writes with
# AVAssetWriter. Run with `./build-input/bazel-9.2.0-darwin-arm64 test //submodules/TelenokNativeMedia:TelenokNativeMediaTests`.
swift_test(
    name = "TelenokNativeMediaTests",
    srcs = glob(["Tests/*.swift"]),
    deps = [":TelenokNativeMedia"],
)
