load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library")

swift_library(
    name = "FetchVideoMediaResource",
    module_name = "Vomumo",
    srcs = glob([
        "Sources/**/*.swift",
    ]),
    copts = [
        "-warnings-as-errors",
    ],
    deps = [
        "//submodules/Postbox",
        "//submodules/SSignalKit/SwiftSignalKit",
        "//submodules/TelegramCore",
        "//submodules/LocalMediaResources",
        "//submodules/TelegramUI/Components/MediaEditor",
        "//submodules/TlkVideoPreset",
        "//submodules/TlkGifVideo",
    ],
    visibility = [
        "//visibility:public",
    ],
)
