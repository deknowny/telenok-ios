load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library")

swift_library(
    name = "LottieComponent",
    module_name = "Rifetup",
    srcs = glob([
        "Sources/**/*.swift",
    ]),
    copts = [
        "-warnings-as-errors",
    ],
    deps = [
        "//submodules/Display",
        "//submodules/ComponentFlow",
        "//submodules/Components/HierarchyTrackingLayer",
        "//submodules/LottieBinding:LottieBinding",
        "//submodules/SSignalKit/SwiftSignalKit",
        "//submodules/AppBundle",
        "//submodules/TlkUtils",
        "//submodules/TelegramUI/Components/Utils/GenerateStickerPlaceholderImage",
    ],
    visibility = [
        "//visibility:public",
    ],
)
