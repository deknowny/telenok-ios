load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library")

swift_library(
    name = "FetchAudioMediaResource",
    module_name = "FetchAudioMediaResource",
    srcs = glob([
        "Sources/**/*.swift",
    ]),
    copts = [
        "-warnings-as-errors",
    ],
    deps = [
        "//submodules/SSignalKit/SwiftSignalKit",
        "//submodules/TelegramCore",
        "//submodules/LocalMediaResources",
        "//submodules/TelenokRustMedia:TelenokRustMedia",
    ],
    visibility = [
        "//visibility:public",
    ],
)
