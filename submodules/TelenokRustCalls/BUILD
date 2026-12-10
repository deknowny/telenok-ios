load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library", "swift_test")

# Telenok's own call engine behind a switch (docs/calls-rust.md, OD-350): the switch, the media
# framing and the candidate choice (pure, tested on the Mac host)...
swift_library(
    name = "TelenokRustCallsCore",
    module_name = "TelenokRustCallsCore",
    srcs = glob([
        "CoreSources/**/*.swift",
    ]),
    copts = [
        "-warnings-as-errors",
    ],
    visibility = [
        "//visibility:public",
    ],
)

# ...and the engine: garvis mthell-calls through mthell's archive (MTHellCallsFFI), Darwin UDP
# sockets, AVAudioEngine voice processing and Opus via AudioToolbox.
swift_library(
    name = "TelenokRustCalls",
    module_name = "TelenokRustCalls",
    srcs = glob([
        "Sources/**/*.swift",
    ]),
    copts = [
        "-warnings-as-errors",
    ],
    deps = [
        ":TelenokRustCallsCore",
        "//third-party/mthell-engine:MTHellCallsFFI",
    ],
    visibility = [
        "//visibility:public",
    ],
)

# Host (macOS) test: `./build-input/bazel-9.2.0-darwin-arm64 test //submodules/TelenokRustCalls:TelenokRustCallsCoreTests`.
swift_test(
    name = "TelenokRustCallsCoreTests",
    srcs = glob([
        "Tests/**/*.swift",
    ]),
    copts = [
        "-warnings-as-errors",
    ],
    deps = [
        ":TelenokRustCallsCore",
    ],
)
