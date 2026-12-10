load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library", "swift_test")

# Telenok's own MP4 writer (group 15, OD-349/OD-350: the story editor in our code). Replaces FFmpeg's mp4 muxer
# (FFMpegMP4StreamWriter) under MediaEditorVideoStreamingWriter: a head-first file whose bytes after the head are final
# when written, so a story or a chat video uploads while it is exported. Foundation only, Swift 6 language mode.
swift_library(
    name = "TlkMux",
    module_name = "TlkMux",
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

# Host (macOS) test: `./build-input/bazel-9.2.0-darwin-arm64 test //submodules/TlkMux:TlkMuxTests`.
# The playback test encodes with VideoToolbox and AVAudioConverter and reads back with AVAssetReader, whose reading
# calls macOS 27 deprecates: no -warnings-as-errors here.
swift_test(
    name = "TlkMuxTests",
    srcs = glob([
        "Tests/**/*.swift",
    ]),
    copts = [
        "-swift-version",
        "6",
    ],
    deps = [
        ":TlkMux",
    ],
)
