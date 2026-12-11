load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library", "swift_test")

# OD-350 group 11: media on Rust — the app's only path for video stickers and voice messages. See README.md here.

# Pure Swift + Accelerate: YUV(A) -> BGRA. No Rust, so the host test links it on macOS.
swift_library(
    name = "TelenokRustMediaCore",
    module_name = "TelenokRustMediaCore",
    srcs = glob(["Core/**/*.swift"]),
    copts = [
        "-warnings-as-errors",
    ],
    visibility = ["//visibility:public"],
)

# The bridge to mthell-media (third-party/mthell-engine: MTHellMediaFFI, the engine archive built with `media`):
# WebM/VP9 stickers, Ogg Opus read/write/trim, Opus through AudioToolbox.
swift_library(
    name = "TelenokRustMedia",
    module_name = "TelenokRustMedia",
    srcs = glob(["Sources/**/*.swift"]),
    copts = [
        "-warnings-as-errors",
    ],
    deps = [
        ":TelenokRustMediaCore",
        "//third-party/mthell-engine:MTHellMediaFFI",
    ],
    visibility = ["//visibility:public"],
)

# Host (macOS) test of the core: BT.601 limited/full and BT.709 conversion against the formula,
# the alpha plane copied as is, odd sizes refused.
# `./build-input/bazel-9.2.0-darwin-arm64 test //submodules/TelenokRustMedia:TelenokRustMediaCoreTests`.
swift_test(
    name = "TelenokRustMediaCoreTests",
    srcs = glob(["Tests/*.swift"]),
    deps = [":TelenokRustMediaCore"],
)
