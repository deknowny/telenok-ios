load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library", "swift_test")

# Telenok's own stories code (S6a: the stories row and the viewer; docs/tlk-story.md). Core: the row's order, fold and
# grid, the rings' look and outline, the viewer's progress bar and its moves between stories and authors. Foundation
# and Core Graphics over the core's contract (TlkModel), Swift 6 language mode, so it is tested on the Mac host.
swift_library(
    name = "TlkStory",
    module_name = "TlkStory",
    srcs = glob([
        "Core/**/*.swift",
    ]),
    copts = [
        "-swift-version",
        "6",
        "-warnings-as-errors",
    ],
    deps = [
        "//submodules/TlkModel:TlkModel",
    ],
    visibility = [
        "//visibility:public",
    ],
)

# The UIKit side: the viewer's progress bar view. Swift 6 language mode.
swift_library(
    name = "TlkStoryUI",
    module_name = "TlkStoryUI",
    srcs = glob([
        "UI/**/*.swift",
    ]),
    copts = [
        "-swift-version",
        "6",
    ],
    deps = [
        ":TlkStory",
    ],
    visibility = [
        "//visibility:public",
    ],
)

# Host (macOS) test: `./build-input/bazel-9.2.0-darwin-arm64 test //submodules/TlkStory:TlkStoryTests`.
swift_test(
    name = "TlkStoryTests",
    srcs = glob([
        "Tests/**/*.swift",
    ]),
    copts = [
        "-swift-version",
        "6",
        "-warnings-as-errors",
    ],
    deps = [
        ":TlkStory",
        "//submodules/TlkModel:TlkModel",
    ],
)
