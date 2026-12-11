load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library")

swift_library(
    name = "TelegramAnimatedStickerNode",
    module_name = "Pumegozo",
    srcs = glob([
        "Sources/**/*.swift",
    ]),
    copts = [
        "-warnings-as-errors",
    ],
    deps = [
    	"//submodules/Postbox:Postbox",
        "//submodules/TelegramCore:TelegramCore",
        "//submodules/StickerResources:StickerResources",
        "//submodules/MediaResources:MediaResources",
        "//submodules/LocalMediaResources:LocalMediaResources",
        "//submodules/Tuples:Tuples",
        "//submodules/AnimatedStickerNode:AnimatedStickerNode",
        "//submodules/LottieBinding:LottieBinding",
        "//submodules/YuvConversion:YuvConversion",
        "//submodules/TlkUtils",
        "//submodules/ManagedFile:ManagedFile",
        "//submodules/TelenokRustMedia:TelenokRustMedia",
        "//submodules/SoftwareVideo:SoftwareVideo",
    ],
    visibility = [
        "//visibility:public",
    ],
)
