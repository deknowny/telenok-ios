load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library")

# The story's round video reply (OD-352 group 13, audit item 4): the stock's legacyInstantVideoController API with
# TGVideoMessageCaptureController (LegacyComponents) rewritten in Swift on CameraNeo — RoundReplyCaptureView.
swift_library(
    name = "LegacyInstantVideoController",
    module_name = "Gefufazu",
    srcs = glob([
        "Sources/**/*.swift",
    ]),
    copts = [
        "-warnings-as-errors",
    ],
    deps = [
        "//submodules/AsyncDisplayKit",
        "//submodules/Display",
        "//submodules/TelegramCore",
        "//submodules/SSignalKit/SwiftSignalKit",
        "//submodules/TelegramPresentationData",
        "//submodules/MediaResources",
        "//submodules/AccountContext",
        "//submodules/ImageCompression",
        "//submodules/LocalMediaResources",
        "//submodules/AppBundle",
        "//submodules/ChatPresentationInterfaceState",
        "//submodules/TelegramAudio",
        "//submodules/TelegramUI/Components/MediaEditor",
        "//submodules/TlkLiveUpload",
        "//submodules/Camera",
        "//submodules/Camera/CameraNeo",
        "//submodules/FastBlur",
        "//submodules/TlkLens",
        "//submodules/TlkLens:TlkLensCapture",
    ],
    visibility = [
        "//visibility:public",
    ],
)
