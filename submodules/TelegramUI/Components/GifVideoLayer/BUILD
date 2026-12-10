load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library")

swift_library(
    name = "GifVideoLayer",
    module_name = "Labutenu",
    srcs = glob([
        "Sources/**/*.swift",
    ]),
    copts = [
        "-warnings-as-errors",
    ],
    deps = [
        "//submodules/Display",
        "//submodules/TelegramUI/Components/BatchVideoRendering",
        "//submodules/AccountContext",
        "//submodules/TelegramCore",
        "//submodules/SSignalKit/SwiftSignalKit",
        "//submodules/PhotoResources",
    ],
    visibility = [
        "//visibility:public",
    ],
)
