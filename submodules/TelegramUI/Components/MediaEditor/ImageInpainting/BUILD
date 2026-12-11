load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library")

swift_library(
    name = "ImageInpainting",
    module_name = "Pukozita",
    srcs = glob([
        "Sources/**/*.swift",
    ]),
    copts = [
        "-O",
        "-warnings-as-errors",
    ],
    deps = [
        "//submodules/TelegramCore",
        "//submodules/SSignalKit/SwiftSignalKit",
        "//submodules/AccountContext",
        "//submodules/FileMediaResourceStatus",
        "//submodules/TlkUtils:TlkUtils",
    ],
    visibility = [
        "//visibility:public",
    ],
)
